import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;

import '../../database/app_database.dart';
import '../../security/crypto_suite.dart';
import '../../security/identity.dart';
import '../../security/sealed_box.dart';
import '../models/delivery_state.dart';
import '../models/mesh_config.dart';
import '../protocol/bytes.dart';
import '../protocol/constants.dart';
import '../protocol/envelope.dart';
import '../protocol/frames.dart';
import '../protocol/payloads.dart';
import '../protocol/reject.dart';
import '../repositories/mesh_store.dart';
import '../transport/mesh_transport.dart';
import 'discovery_scheduler.dart';
import 'mesh_state.dart';
import 'rate_limiter.dart';

const String _advertPrefix = 'DM1';

class _OfferPage {
  _OfferPage(this.ids);
  final List<String> ids;
  Timer? timeout;
}

class _Outbound {
  _Outbound(this.id, this.priority, this.createdAt);
  final String id;
  final int priority;
  final int createdAt;
}

class _Session {
  _Session({
    required this.endpointId,
    required this.incoming,
    required this.openedAt,
    required this.myNonce,
    required this.bucket,
  });

  final String endpointId;
  final bool incoming;
  final int openedAt;
  final Uint8List myNonce;
  final TokenBucket bucket;

  HelloFrame? hello;
  String? peerId;
  String peerName = '';
  Uint8List? sessionTag;
  bool authenticated = false;
  bool closed = false;
  int malformed = 0;
  int badSignatures = 0;
  int lastRateErrorAt = 0;

  Timer? handshakeTimer;
  Timer? offerTimer;
  bool offerPending = false;
  bool pumping = false;

  /// Ids offered in this session and not yet resolved.
  final Set<String> offered = {};
  final Queue<_OfferPage> pages = Queue();
  final List<_Outbound> sendQueue = [];

  /// Serialises frame handling so frames of one link are processed in order.
  Future<void> _chain = Future.value();

  void enqueue(Future<void> Function() job) {
    _chain = _chain
        .then((_) async {
          if (closed) return;
          await job();
        })
        .catchError((Object _) {});
  }
}

class _Discovered {
  _Discovered(this.name, this.token, this.foundAt);
  final String name;
  final String token;
  final int foundAt;
  int attempts = 0;
  Timer? timer;
}

/// What a received or locally created message does to local state.
class _Effects {
  /// Runs inside the same transaction as the inventory insert.
  Future<void> Function()? persist;

  /// DIRECT_MESSAGE or private LOCATION_SHARE accepted for this device.
  bool acknowledge = false;

  /// Addressed to this device but could not be opened. The id is recorded
  /// so it is not requested again; nothing is shown or acknowledged.
  bool undecryptable = false;
}

/// The transport-independent mesh node: link handshakes, synchronisation,
/// validation, store-and-forward and delivery tracking.
///
/// Nothing here depends on Android or on Nearby Connections; everything
/// reaches the radio through [MeshTransport].
class MeshEngine {
  MeshEngine({
    required this.crypto,
    required this.identity,
    required this.transport,
    required this.store,
    required this.displayName,
    MeshConfig config = const MeshConfig(),
    int Function()? clock,
    DiscoveryScheduler? discoveryScheduler,
  }) : _config = config,
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch),
       _discovery = discoveryScheduler ?? DiscoveryScheduler(),
       _authorLimiter = AuthorRateLimiter(config),
       _sealed = SealedBox(crypto),
       myId = identity.deviceIdHex;

  final CryptoSuite crypto;
  final LocalIdentity identity;
  final MeshTransport transport;
  final MeshStore store;
  final String myId;

  /// Current display name; read each time so a rename takes effect.
  final String Function() displayName;
  final int Function() _clock;
  final DiscoveryScheduler _discovery;
  final SealedBox _sealed;
  MeshConfig _config;
  AuthorRateLimiter _authorLimiter;

  final Map<String, _Session> _sessions = {};
  final Map<String, _Discovered> _discovered = {};
  final Set<String> _inFlight = {};
  final List<StreamSubscription<Object?>> _subs = [];
  final MeshStats _stats = MeshStats();
  final _snapshots = StreamController<MeshSnapshot>.broadcast();

  Timer? _maintenanceTimer;
  Timer? _discoveryTimer;
  bool _running = false;
  bool _neighbourhoodChanged = false;
  int _lastAnnounceAt = 0;
  TransportError? _lastError;
  bool _discoveryFailed = false;

  bool get running => _running;
  MeshConfig get config => _config;
  Stream<MeshSnapshot> get snapshots => _snapshots.stream;

  MeshSnapshot get snapshot => MeshSnapshot(
    running: _running,
    transport: transport.status,
    capabilities: transport.capabilities,
    sessions: [
      for (final s in _sessions.values)
        SessionInfo(
          endpointId: s.endpointId,
          peerId: s.peerId,
          peerName: s.peerName,
          authenticated: s.authenticated,
          incoming: s.incoming,
          openedAt: s.openedAt,
        ),
    ],
    discovered: [
      for (final e in _discovered.entries)
        DiscoveredEndpoint(
          endpointId: e.key,
          advertisedName: e.value.name,
          foundAt: e.value.foundAt,
        ),
    ],
    stats: _stats.copy(),
    lastError: _lastError,
    discoveryFailed: _discoveryFailed,
  );

  void _emit() {
    if (!_snapshots.isClosed) _snapshots.add(snapshot);
  }

  void updateConfig(MeshConfig config) {
    _config = config;
    _authorLimiter = AuthorRateLimiter(config);
  }

  // ------------------------------------------------------------------ lifecycle

  String get _token => myId.substring(0, 8);

  String _advertisedName() => '$_advertPrefix.$_token.${clampUtf8(displayName(), 40)}';

  static ({String token, String name})? _parseAdvert(String advert) {
    final parts = advert.split('.');
    if (parts.length < 3 || parts[0] != _advertPrefix || parts[1].length != 8) return null;
    return (token: parts[1], name: parts.sublist(2).join('.'));
  }

  Future<void> start() async {
    if (_running) return;
    _running = true;
    await store.resetConnections();
    _subs
      ..add(transport.connectionEvents.listen(_onConnection))
      ..add(transport.discoveryEvents.listen(_onDiscovery))
      ..add(transport.payloads.listen(_onPayload))
      ..add(transport.errors.listen(_onTransportError))
      ..add(
        transport.statusChanges.listen((status) {
          if (status.discovering) _discoveryFailed = false;
          _emit();
        }),
      );
    await store.logEvent('mesh_started', _clock());
    try {
      await transport.startAdvertising(_advertisedName());
      await transport.startDiscovery();
    } on Object catch (e) {
      _onTransportError(TransportError(TransportErrorKind.unknown, e.toString()));
    }
    _maintenanceTimer = Timer.periodic(_config.maintenanceInterval, (_) => runMaintenance());
    _discoveryTimer = Timer(_discovery.scanWindow, _endScanWindow);
    await runMaintenance();
    _emit();
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _maintenanceTimer?.cancel();
    _discoveryTimer?.cancel();
    for (final d in _discovered.values) {
      d.timer?.cancel();
    }
    _discovered.clear();
    for (final s in _sessions.values.toList()) {
      await _sendFrame(s, const ByeFrame());
      await _close(s, disconnectTransport: true, reason: 'stopped');
    }
    for (final sub in _subs) {
      // Not awaited: these are broadcast subscriptions, cancellation takes
      // effect immediately.
      unawaited(sub.cancel());
    }
    _subs.clear();
    try {
      await transport.stopDiscovery();
      await transport.stopAdvertising();
    } on Object catch (_) {}
    await store.resetConnections();
    await store.logEvent('mesh_stopped', _clock());
    _emit();
  }

  Future<void> dispose() async {
    await stop();
    await _snapshots.close();
  }

  /// Starts advertising and discovery again after the radios or permissions
  /// came back while mesh mode stayed on.
  Future<void> resumeTransport() async {
    if (!_running) return;
    try {
      await transport.startAdvertising(_advertisedName());
      await transport.startDiscovery();
    } on Object catch (e) {
      _onTransportError(TransportError(TransportErrorKind.unknown, e.toString()));
    }
    _emit();
  }

  /// Ends the current pause and scans immediately (user action).
  Future<void> scanNow() async {
    if (!_running) return;
    _discovery.reset();
    _discoveryTimer?.cancel();
    try {
      await transport.startDiscovery();
    } on Object catch (e) {
      _onTransportError(TransportError(TransportErrorKind.discoveryFailed, e.toString()));
    }
    _discoveryTimer = Timer(_discovery.scanWindow, _endScanWindow);
  }

  Future<void> _endScanWindow() async {
    if (!_running) return;
    final pause = _discovery.nextPause(
      connectedPeers: snapshot.connectedPeers,
      changed: _neighbourhoodChanged,
    );
    _neighbourhoodChanged = false;
    try {
      await transport.stopDiscovery();
    } on Object catch (_) {}
    _discoveryTimer = Timer(pause, () async {
      if (!_running) return;
      try {
        await transport.startDiscovery();
      } on Object catch (e) {
        _onTransportError(TransportError(TransportErrorKind.discoveryFailed, e.toString()));
      }
      _discoveryTimer = Timer(_discovery.scanWindow, _endScanWindow);
    });
  }

  void _onTransportError(TransportError error) {
    _lastError = error;
    if (error.kind == TransportErrorKind.discoveryFailed) _discoveryFailed = true;
    unawaited(
      store.logEvent('transport_error', _clock(), detail: '${error.kind.name}: ${error.message}'),
    );
    _emit();
  }

  // ------------------------------------------------------------------ discovery

  void _onDiscovery(DiscoveryEvent event) {
    if (!_running) return;
    switch (event) {
      case EndpointFound():
        final parsed = _parseAdvert(event.advertisedName);
        if (parsed == null || parsed.token == _token) return;
        _discovered[event.endpointId]?.timer?.cancel();
        _discovered[event.endpointId] = _Discovered(parsed.name, parsed.token, _clock());
        _neighbourhoodChanged = true;
        _considerConnect(event.endpointId);
      case EndpointLost():
        _discovered.remove(event.endpointId)?.timer?.cancel();
    }
    _emit();
  }

  void _considerConnect(String endpointId) {
    final d = _discovered[endpointId];
    if (!_running || d == null || _sessions.containsKey(endpointId)) return;
    if (_sessions.length >= _config.maxConnections) return;
    // Both sides see each other at about the same time. Letting only the
    // lower token dial avoids the simultaneous-request failure; the other
    // side dials after a delay in case the first attempt never arrives.
    final delay = d.attempts == 0
        ? (_token.compareTo(d.token) < 0 ? Duration.zero : _config.connectTieBreakDelay)
        : _backoff(d.attempts);
    d.timer?.cancel();
    d.timer = Timer(delay, () async {
      if (!_running || _sessions.containsKey(endpointId) || !_discovered.containsKey(endpointId)) {
        return;
      }
      if (_sessions.length >= _config.maxConnections) return;
      d.attempts++;
      try {
        await transport.connect(endpointId);
      } on Object catch (e) {
        _onTransportError(
          TransportError(TransportErrorKind.connectionFailed, e.toString(), endpointId: endpointId),
        );
        _considerConnect(endpointId);
      }
    });
  }

  Duration _backoff(int attempts) {
    final ms = _config.reconnectBaseDelay.inMilliseconds * (1 << (attempts - 1).clamp(0, 10));
    final max = _config.reconnectMaxDelay.inMilliseconds;
    return Duration(milliseconds: ms > max ? max : ms);
  }

  // ----------------------------------------------------------------- connection

  void _onConnection(ConnectionEvent event) {
    if (!_running) return;
    switch (event) {
      case EndpointConnected():
        if (_sessions.containsKey(event.endpointId)) return;
        final now = _clock();
        final s = _Session(
          endpointId: event.endpointId,
          incoming: event.incoming,
          openedAt: now,
          myNonce: crypto.randomBytes(32),
          bucket: TokenBucket(
            capacity: _config.linkBurst,
            refillPerSecond: _config.linkRefillPerSecond,
            nowMs: now,
          ),
        );
        _sessions[event.endpointId] = s;
        _discovered[event.endpointId]?.timer?.cancel();
        _neighbourhoodChanged = true;
        s.handshakeTimer = Timer(handshakeTimeout, () {
          if (!s.authenticated) {
            unawaited(_close(s, disconnectTransport: true, reason: 'handshake timeout'));
          }
        });
        s.enqueue(() => _sendHello(s));
      case EndpointDisconnected():
        final s = _sessions[event.endpointId];
        if (s != null) {
          unawaited(_close(s, disconnectTransport: false, reason: 'disconnected'));
        }
        _considerConnect(event.endpointId);
      case EndpointConnectionFailed():
        unawaited(store.logEvent('connection_failed', _clock(), detail: event.reason));
        _considerConnect(event.endpointId);
    }
    _emit();
  }

  Future<void> _close(
    _Session s, {
    required bool disconnectTransport,
    required String reason,
  }) async {
    if (s.closed) return;
    s.closed = true;
    s.handshakeTimer?.cancel();
    s.offerTimer?.cancel();
    for (final p in s.pages) {
      p.timeout?.cancel();
    }
    s.pages.clear();
    s.sendQueue.clear();
    _sessions.remove(s.endpointId);
    _neighbourhoodChanged = true;
    final now = _clock();
    final peerId = s.peerId;
    if (peerId != null && s.authenticated) {
      final stillConnected = _sessions.values.any((o) => o.authenticated && o.peerId == peerId);
      if (!stillConnected) await store.markPeerDisconnected(peerId, now);
    }
    await store.logEvent('link_closed', now, peerId: peerId, detail: reason);
    if (disconnectTransport) {
      try {
        await transport.disconnect(s.endpointId);
      } on Object catch (_) {}
    }
    _emit();
  }

  Future<bool> _sendFrame(_Session s, Frame frame) async {
    if (s.closed) return false;
    final bytes = frame.encode();
    bool ok;
    try {
      ok = await transport.send(s.endpointId, bytes);
    } on Object catch (_) {
      ok = false;
    }
    if (ok) {
      _stats.framesOut++;
      _stats.bytesOut += bytes.length;
    }
    return ok;
  }

  Future<void> _fail(_Session s, LinkError error, String reason) async {
    await _sendFrame(s, ErrorFrame(error.code));
    await _close(s, disconnectTransport: true, reason: reason);
  }

  // ------------------------------------------------------------------ handshake

  Future<void> _sendHello(_Session s) async {
    final card = await identity.card(crypto, clampUtf8(displayName(), 64));
    await _sendFrame(
      s,
      HelloFrame(
        version: dmpVersion,
        minVersion: dmpMinVersion,
        capabilities: (_config.relayForOthers ? capabilityRelay : 0) | capabilityLocation,
        timeMs: _clock(),
        nonce: s.myNonce,
        card: card,
      ),
    );
  }

  void _onPayload(IncomingPayload payload) {
    final s = _sessions[payload.endpointId];
    if (s == null || !_running) return;
    _stats.framesIn++;
    _stats.bytesIn += payload.bytes.length;
    s.enqueue(() => _handleFrame(s, payload.bytes));
  }

  Future<void> _handleFrame(_Session s, Uint8List bytes) async {
    final Frame frame;
    try {
      frame = Frame.decode(bytes);
    } on DmpReject catch (e) {
      await _reject(s, e.reason);
      return;
    }
    switch (frame) {
      case HelloFrame():
        await _onHello(s, frame);
      case AuthFrame():
        await _onAuth(s, frame);
      case EnvelopeFrame():
        if (!s.authenticated) {
          await _reject(s, Reject.malformed);
          return;
        }
        await _onEnvelopeFrame(s, frame);
      case ErrorFrame():
        final code = LinkError.fromCode(frame.code);
        if (code == LinkError.rateLimited) return;
        await _close(
          s,
          disconnectTransport: true,
          reason: 'peer error ${code?.name ?? frame.code}',
        );
      case ByeFrame():
        await _close(s, disconnectTransport: true, reason: 'peer left');
    }
  }

  Future<void> _onHello(_Session s, HelloFrame hello) async {
    if (s.hello != null) {
      await _reject(s, Reject.malformed);
      return;
    }
    final version = hello.version < dmpVersion ? hello.version : dmpVersion;
    if (version < hello.minVersion || version < dmpMinVersion) {
      await _fail(s, LinkError.unsupportedVersion, 'unsupported version');
      return;
    }
    if (bytesEqual(hello.card.edPublic, identity.edPublic) || bytesEqual(hello.nonce, s.myNonce)) {
      await _fail(s, LinkError.authFailed, 'reflected handshake');
      return;
    }
    if (!await hello.card.verify(crypto)) {
      await _fail(s, LinkError.authFailed, 'invalid identity card');
      return;
    }
    final peerId = hexEncode(hello.card.deviceId(crypto));
    if (await store.isBlocked(peerId)) {
      await _fail(s, LinkError.blocked, 'blocked identity');
      return;
    }
    s
      ..hello = hello
      ..peerId = peerId
      ..peerName = hello.card.name;
    final signature = await crypto.sign(
      identity.edSeed,
      authTranscript(
        signerEdPublic: identity.edPublic,
        verifierEdPublic: hello.card.edPublic,
        signerNonce: s.myNonce,
        verifierNonce: hello.nonce,
      ),
    );
    await _sendFrame(s, AuthFrame(signature));
  }

  Future<void> _onAuth(_Session s, AuthFrame auth) async {
    final hello = s.hello;
    if (hello == null || s.authenticated) {
      await _reject(s, Reject.malformed);
      return;
    }
    final ok = await crypto.verify(
      hello.card.edPublic,
      authTranscript(
        signerEdPublic: hello.card.edPublic,
        verifierEdPublic: identity.edPublic,
        signerNonce: hello.nonce,
        verifierNonce: s.myNonce,
      ),
      auth.signature,
    );
    if (!ok) {
      _count(Reject.invalidSignature);
      await _fail(s, LinkError.authFailed, 'peer authentication failed');
      return;
    }
    final now = _clock();
    final peerId = s.peerId!;
    s
      ..authenticated = true
      ..sessionTag = sessionTagFor(crypto, s.myNonce, hello.nonce);
    s.handshakeTimer?.cancel();

    // One link per identity: a second connection to the same peer replaces
    // the older one.
    for (final other in _sessions.values.toList()) {
      if (!identical(other, s) && other.peerId == peerId && other.authenticated) {
        await _close(other, disconnectTransport: true, reason: 'replaced by newer link');
      }
    }

    final offset = hello.timeMs - now;
    await store.upsertDirectPeer(
      deviceId: peerId,
      edPublic: hello.card.edPublic,
      xPublic: hello.card.xPublic,
      displayName: hello.card.name,
      endpointId: s.endpointId,
      protocolVersion: hello.version < dmpVersion ? hello.version : dmpVersion,
      capabilities: hello.capabilities,
      clockOffsetMs: offset,
      nowMs: now,
    );
    await store.logEvent('peer_authenticated', now, peerId: peerId);
    if (offset.abs() > clockWarningThreshold.inMilliseconds) {
      await store.logEvent(
        'clock_mismatch',
        now,
        peerId: peerId,
        detail: 'offset ${offset ~/ 1000}s',
      );
    }
    _discovered[s.endpointId]?.attempts = 0;
    _emit();
    _scheduleOffer(s, immediate: true);
  }

  // ----------------------------------------------------------------- validation

  void _count(Reject reason) {
    _stats.rejected[reason] = (_stats.rejected[reason] ?? 0) + 1;
  }

  Future<void> _reject(_Session s, Reject reason) async {
    _count(reason);
    if (reason == Reject.malformed || reason == Reject.oversized) {
      s.malformed++;
      if (s.malformed >= maxMalformedFramesPerLink) {
        await _fail(s, LinkError.malformed, 'too many malformed frames');
      }
    } else if (reason == Reject.invalidSignature) {
      s.badSignatures++;
      if (s.badSignatures >= maxMalformedFramesPerLink) {
        await _fail(s, LinkError.malformed, 'too many invalid signatures');
      }
    } else if (reason == Reject.rateLimited) {
      final now = _clock();
      if (now - s.lastRateErrorAt > 1000) {
        s.lastRateErrorAt = now;
        await _sendFrame(s, ErrorFrame(LinkError.rateLimited.code));
      }
    }
  }

  Future<void> _onEnvelopeFrame(_Session s, EnvelopeFrame frame) async {
    final now = _clock();
    if (!s.bucket.tryTake(now)) {
      await _reject(s, Reject.rateLimited);
      return;
    }
    final Envelope env;
    try {
      env = Envelope.decode(crypto, frame.envelope);
      env.checkFieldRules();
      if (frame.hopCount > env.maxHops) throw const DmpReject(Reject.hopLimit);
      env.checkTime(nowMs: now, ageSeconds: frame.ageSeconds);
    } on DmpReject catch (e) {
      await _reject(s, e.reason);
      return;
    }
    if (env.type.isLinkScoped) {
      await _onSync(s, env);
      return;
    }
    final id = env.idHex;
    final peerId = s.peerId!;
    if (_inFlight.contains(id) || await store.hasSeen(id)) {
      _stats.duplicates++;
      _count(Reject.duplicate);
      await store.recordPeerHolds(peerId, [id], ForwardDirection.receivedFrom, now);
      return;
    }
    _inFlight.add(id);
    try {
      final senderId = env.senderIdHex;
      if (senderId == myId) {
        // A message carrying this device's key that is not in the inventory:
        // either local data was wiped or the key is used elsewhere. Record
        // the id and do not process it as incoming.
        await _recordTombstone(env, frame, now);
        return;
      }
      if (await store.isBlocked(senderId)) {
        await _recordTombstone(env, frame, now);
        _count(Reject.blocked);
        return;
      }
      if (!_authorLimiter.wouldAllow(senderId, env.type, now)) {
        await _reject(s, Reject.rateLimited);
        return;
      }
      if (!await env.verifySignature(crypto)) {
        await _reject(s, Reject.invalidSignature);
        return;
      }
      final _Effects effects;
      try {
        effects = await _interpret(
          env,
          hop: frame.hopCount,
          ageSeconds: frame.ageSeconds,
          now: now,
          via: peerId,
        );
      } on DmpReject catch (e) {
        await _reject(s, e.reason);
        return;
      }
      _authorLimiter.record(senderId, env.type, now);
      await _commit(
        env,
        effects,
        hop: frame.hopCount,
        ageSeconds: frame.ageSeconds,
        now: now,
        fromPeer: peerId,
      );
      if (effects.undecryptable) {
        _count(Reject.malformed);
      } else {
        _stats.accepted++;
      }
      if (effects.acknowledge) {
        await _acknowledge(env, MessageType.deliveryAck, [env.messageId]);
      }
      _offerToAll(except: peerId, urgent: env.priority == Priority.emergency);
      _emit();
    } finally {
      _inFlight.remove(id);
    }
  }

  ({int localExpiry, int purgeAt}) _lifetimes(Envelope env, int ageSeconds, int now) {
    final remaining = env.lifetimeMs - ageSeconds * 1000;
    final hardLimit = env.expiresAt + maxClockSkew.inMilliseconds;
    final byAge = now + (remaining < 0 ? 0 : remaining);
    final localExpiry = byAge < hardLimit ? byAge : hardLimit;
    return (localExpiry: localExpiry, purgeAt: hardLimit > localExpiry ? hardLimit : localExpiry);
  }

  Future<void> _recordTombstone(Envelope env, EnvelopeFrame frame, int now) async {
    final t = _lifetimes(env, frame.ageSeconds, now);
    await store.insertInventory(
      MessageInventoryCompanion.insert(
        id: env.idHex,
        type: env.type.code,
        priority: env.priority.code,
        senderId: env.senderIdHex,
        recipientId: env.recipientIdHex,
        createdAt: env.createdAt,
        expiresAt: env.expiresAt,
        localExpiry: t.localExpiry,
        purgeAt: t.purgeAt,
        receivedAt: now,
        ageAtReceipt: frame.ageSeconds,
        hopCount: frame.hopCount,
        maxHops: env.maxHops,
        isOwn: false,
        forMe: false,
        size: 0,
      ),
    );
  }

  /// Persists an accepted message and its effects atomically.
  Future<void> _commit(
    Envelope env,
    _Effects effects, {
    required int hop,
    required int ageSeconds,
    required int now,
    String? fromPeer,
  }) async {
    final own = fromPeer == null;
    final forMe = !env.isBroadcast && env.recipientIdHex == myId;
    final t = _lifetimes(env, ageSeconds, now);
    final encoded = env.encode();
    var keepBody = own || (!forMe && hop < env.maxHops && _config.relayForOthers);
    await store.transaction(() async {
      if (keepBody && !own) {
        keepBody = await store.makeRoom(
          config: _config,
          incomingPriority: env.priority.code,
          incomingSize: encoded.length,
          nowMs: now,
        );
      }
      await store.insertInventory(
        MessageInventoryCompanion.insert(
          id: env.idHex,
          type: env.type.code,
          priority: env.priority.code,
          senderId: env.senderIdHex,
          recipientId: env.recipientIdHex,
          createdAt: env.createdAt,
          expiresAt: env.expiresAt,
          localExpiry: t.localExpiry,
          purgeAt: t.purgeAt,
          receivedAt: now,
          ageAtReceipt: ageSeconds,
          hopCount: hop,
          maxHops: env.maxHops,
          isOwn: own,
          forMe: forMe,
          envelope: Value(keepBody ? encoded : null),
          size: keepBody ? encoded.length : 0,
        ),
      );
      if (fromPeer != null) {
        await store.recordPeerHolds(fromPeer, [env.idHex], ForwardDirection.receivedFrom, now);
      }
      await effects.persist?.call();
    });
  }

  // ------------------------------------------------------------- interpretation

  /// Decodes the payload and prepares the local effects of a verified
  /// envelope. Throws [DmpReject] when the payload is invalid.
  Future<_Effects> _interpret(
    Envelope env, {
    required int hop,
    required int ageSeconds,
    required int now,
    required String via,
  }) async {
    final effects = _Effects();
    final senderId = env.senderIdHex;
    final forMe = !env.isBroadcast && env.recipientIdHex == myId;
    final muted = await store.isMuted(senderId);
    final expiry = _lifetimes(env, ageSeconds, now);

    ChatMessagesCompanion chat({
      required String conversationId,
      required String senderName,
      required String body,
      GeoPoint? location,
    }) => ChatMessagesCompanion.insert(
      id: env.idHex,
      conversationId: conversationId,
      senderId: senderId,
      senderName: Value(senderName),
      outgoing: false,
      kind: Value(location == null ? ChatKind.text : ChatKind.location),
      body: body,
      latitude: Value(location?.latitude),
      longitude: Value(location?.longitude),
      accuracyMeters: Value(location?.accuracyMeters),
      locationCapturedAt: Value(location?.capturedAt),
      locationSource: Value(location?.source.code),
      state: DeliveryState.delivered.index,
      createdAt: env.createdAt,
      expiresAt: env.expiresAt,
      receivedAt: now,
      hopCount: Value(hop),
    );

    switch (env.type) {
      case MessageType.directMessage:
        // The only check a relay can make on a sealed payload.
        if (env.payload.length < SealedBox.overhead) {
          throw const DmpReject(Reject.malformed, 'sealed payload too short');
        }
        if (!forMe) break;
        final clear = await _sealed.open(
          payload: env.payload,
          recipientXSeed: identity.xSeed,
          recipientXPublic: identity.xPublic,
          header: env.header,
        );
        if (clear == null) {
          effects
            ..undecryptable = true
            ..persist = () => store.logEvent('undecryptable_message', now, peerId: senderId);
          break;
        }
        final body = TextBody.decode(clear);
        final name = await store.nameFor(senderId);
        effects
          ..acknowledge = true
          ..persist = () => store.insertChatMessage(
            chat(conversationId: senderId, senderName: name, body: body.text),
            countUnread: !muted,
          );

      case MessageType.publicBroadcast:
        final p = PublicBroadcastPayload.decode(env.payload);
        effects.persist = () => store.insertChatMessage(
          chat(conversationId: publicConversationId, senderName: p.senderName, body: p.text),
          countUnread: !muted,
        );

      case MessageType.locationShare:
        if (env.isBroadcast) {
          final p = PublicLocationPayload.decode(env.payload);
          effects.persist = () => store.insertChatMessage(
            chat(
              conversationId: publicConversationId,
              senderName: p.senderName,
              body: p.note,
              location: p.location,
            ),
            countUnread: !muted,
          );
        } else if (env.payload.length < SealedBox.overhead) {
          throw const DmpReject(Reject.malformed, 'sealed payload too short');
        } else if (forMe) {
          final clear = await _sealed.open(
            payload: env.payload,
            recipientXSeed: identity.xSeed,
            recipientXPublic: identity.xPublic,
            header: env.header,
          );
          if (clear == null) {
            effects
              ..undecryptable = true
              ..persist = () => store.logEvent('undecryptable_message', now, peerId: senderId);
            break;
          }
          final p = PrivateLocationBody.decode(clear);
          final name = await store.nameFor(senderId);
          effects
            ..acknowledge = true
            ..persist = () => store.insertChatMessage(
              chat(conversationId: senderId, senderName: name, body: p.note, location: p.location),
              countUnread: !muted,
            );
        }

      case MessageType.sosAlert:
        final p = SosAlertPayload.decode(env.payload);
        effects.persist = () async {
          await store.insertEmergency(
            EmergencyAlertsCompanion.insert(
              id: env.idHex,
              senderId: senderId,
              senderName: p.senderName,
              category: p.category.code,
              description: p.description,
              peopleCount: p.peopleCount,
              latitude: Value(p.location?.latitude),
              longitude: Value(p.location?.longitude),
              accuracyMeters: Value(p.location?.accuracyMeters),
              locationCapturedAt: Value(p.location?.capturedAt),
              locationSource: Value(p.location?.source.code),
              createdAt: env.createdAt,
              expiresAt: env.expiresAt,
              localExpiry: expiry.localExpiry,
              status: SosStatus.active.code,
              statusUpdatedAt: env.createdAt,
              isOwn: false,
              hopCount: hop,
              receivedAt: now,
            ),
          );
          await _applyHeldSosUpdates(env.idHex, senderId);
        };

      case MessageType.sosUpdate:
        final p = SosUpdatePayload.decode(env.payload);
        effects.persist = () => _applySosUpdate(env, p);

      case MessageType.sosCancel:
        final p = SosCancelPayload.decode(env.payload);
        effects.persist = () => _applySosCancel(env, p);

      case MessageType.deliveryAck:
      case MessageType.readAck:
        final p = AckPayload.decode(env.payload);
        final ids = p.ids.map(hexEncode).toList();
        final read = env.type == MessageType.readAck;
        effects.persist = () async {
          if (forMe) {
            for (final id in ids) {
              final message = await store.chatMessage(id);
              // Only the intended recipient can acknowledge a message.
              if (message == null || !message.outgoing || message.conversationId != senderId) {
                continue;
              }
              await store.advanceState(
                id,
                read ? DeliveryState.read : DeliveryState.delivered,
                at: now,
              );
              await store.recordAck(
                messageId: id,
                kind: read ? 1 : 0,
                fromId: senderId,
                ackMessageId: env.idHex,
                nowMs: now,
              );
              await store.markAcked(id);
            }
          } else {
            // Relay: the recipient confirmed receipt, the stored copy is no
            // longer needed.
            for (final held in await store.heldDirectMessages(ids, senderId)) {
              await store.markAcked(held.id);
            }
          }
        };

      case MessageType.peerAnnouncement:
        final card = IdentityCard.decode(env.payload);
        if (!bytesEqual(card.edPublic, env.senderKey)) {
          throw const DmpReject(Reject.malformed, 'card key mismatch');
        }
        if (!await card.verify(crypto)) {
          throw const DmpReject(Reject.malformed, 'card signature');
        }
        effects.persist = () => store.upsertAnnouncedPeer(
          deviceId: senderId,
          edPublic: card.edPublic,
          xPublic: card.xPublic,
          displayName: card.name,
          relayCount: hop,
          reportedBy: via,
          nowMs: now,
        );

      case MessageType.safetyStatus:
        final p = SafetyStatusPayload.decode(env.payload);
        effects.persist = () async {
          final existing = await store.safetyStatus(senderId);
          if (existing != null && existing.createdAt >= env.createdAt) return;
          await store.putSafetyStatus(
            SafetyStatusesCompanion.insert(
              senderId: senderId,
              messageId: env.idHex,
              senderName: p.senderName,
              status: p.status.code,
              note: p.note,
              latitude: Value(p.location?.latitude),
              longitude: Value(p.location?.longitude),
              accuracyMeters: Value(p.location?.accuracyMeters),
              locationCapturedAt: Value(p.location?.capturedAt),
              createdAt: env.createdAt,
              expiresAt: env.expiresAt,
              localExpiry: expiry.localExpiry,
              receivedAt: now,
              isOwn: false,
              hopCount: hop,
            ),
          );
        };

      case MessageType.syncRequest:
      case MessageType.syncResponse:
        break;
    }
    return effects;
  }

  Future<void> _applySosUpdate(Envelope env, SosUpdatePayload p) async {
    final emergencyId = hexEncode(p.emergencyId);
    final alert = await store.emergency(emergencyId);
    if (alert == null) return;
    final senderId = env.senderIdHex;
    if (senderId != alert.senderId) {
      // Responses from other identities never change the status.
      if (p.status == SosStatus.assistanceOffered || p.status == SosStatus.assistanceReported) {
        await store.insertResponse(
          EmergencyResponsesCompanion.insert(
            id: env.idHex,
            emergencyId: emergencyId,
            responderId: senderId,
            status: p.status.code,
            note: p.note,
            at: env.createdAt,
          ),
        );
      }
      return;
    }
    final current = SosStatus.fromCode(alert.status)!;
    if (current.isTerminal || env.createdAt < alert.statusUpdatedAt) return;
    await store.updateEmergency(
      emergencyId,
      EmergencyAlertsCompanion(
        status: Value(p.status.code),
        statusUpdatedAt: Value(env.createdAt),
        statusNote: Value(p.note),
        peopleCount: Value(p.peopleCount),
        latitude: p.location == null ? const Value.absent() : Value(p.location!.latitude),
        longitude: p.location == null ? const Value.absent() : Value(p.location!.longitude),
        accuracyMeters: p.location == null
            ? const Value.absent()
            : Value(p.location!.accuracyMeters),
        locationCapturedAt: p.location == null
            ? const Value.absent()
            : Value(p.location!.capturedAt),
        locationSource: p.location == null ? const Value.absent() : Value(p.location!.source.code),
      ),
    );
  }

  Future<void> _applySosCancel(Envelope env, SosCancelPayload p) async {
    final emergencyId = hexEncode(p.emergencyId);
    final alert = await store.emergency(emergencyId);
    // Only the author of the SOS can cancel it.
    if (alert == null || alert.senderId != env.senderIdHex) return;
    if (SosStatus.fromCode(alert.status)!.isTerminal) return;
    await store.updateEmergency(
      emergencyId,
      EmergencyAlertsCompanion(
        status: Value(SosStatus.cancelled.code),
        statusUpdatedAt: Value(env.createdAt),
        statusNote: Value(p.reason),
      ),
    );
  }

  /// Applies updates and cancels that arrived before their SOS_ALERT.
  Future<void> _applyHeldSosUpdates(String emergencyId, String senderId) async {
    for (final row in await store.heldSosUpdates(senderId)) {
      try {
        final env = Envelope.decode(crypto, row.envelope!);
        if (env.type == MessageType.sosUpdate) {
          final p = SosUpdatePayload.decode(env.payload);
          if (hexEncode(p.emergencyId) == emergencyId) await _applySosUpdate(env, p);
        } else {
          final p = SosCancelPayload.decode(env.payload);
          if (hexEncode(p.emergencyId) == emergencyId) await _applySosCancel(env, p);
        }
      } on DmpReject {
        continue;
      }
    }
  }

  // ------------------------------------------------------------ synchronisation

  void _offerToAll({String? except, bool urgent = false}) {
    for (final s in _sessions.values) {
      if (s.authenticated && s.peerId != except) _scheduleOffer(s, immediate: urgent);
    }
  }

  void _scheduleOffer(_Session s, {bool immediate = false}) {
    if (s.closed || !s.authenticated) return;
    if (s.offerTimer?.isActive ?? false) {
      if (!immediate) return;
      s.offerTimer!.cancel();
    }
    s.offerTimer = Timer(
      immediate ? Duration.zero : _config.offerDelay,
      () => s.enqueue(() => _sendOffer(s, force: immediate)),
    );
  }

  Future<void> _sendOffer(_Session s, {bool force = false}) async {
    if (s.closed || !s.authenticated) return;
    // Back-pressure: do not pile up pages while earlier ones are in flight,
    // except for urgent offers, which must not wait behind bulk transfer.
    if (!force && (s.pages.length >= 2 || s.sendQueue.length > 64)) {
      s.offerPending = true;
      return;
    }
    final now = _clock();
    final peerId = s.peerId!;
    final rows = await store.offerCandidates(
      peerId: peerId,
      nowMs: now,
      limit: syncPageSize + s.offered.length + 1,
    );
    final fresh = [
      for (final r in rows)
        if (!s.offered.contains(r.id)) r,
    ];
    if (fresh.isEmpty) {
      s.offerPending = false;
      if (s.pages.isEmpty && s.sendQueue.isEmpty) await store.markPeerSynced(peerId, now);
      return;
    }
    final more = fresh.length > syncPageSize;
    final page = _OfferPage([for (final r in fresh.take(syncPageSize)) r.id]);
    final request = await _buildEnvelope(
      MessageType.syncRequest,
      recipientId: s.hello!.card.deviceId(crypto),
      ttl: const Duration(minutes: 1),
      maxHops: 0,
      payload: (_) async => SyncRequestPayload(
        sessionTag: s.sessionTag!,
        more: more,
        ids: [for (final id in page.ids) hexDecode(id)],
      ).encode(),
    );
    if (s.closed) return;
    s.offered.addAll(page.ids);
    s.pages.add(page);
    s.offerPending = more;
    // A peer that never answers an offer is treated as a broken link; the
    // next connection starts from a clean state.
    page.timeout = Timer(_config.syncResponseTimeout, () {
      unawaited(_close(s, disconnectTransport: true, reason: 'sync timeout'));
    });
    final ok = await _sendFrame(
      s,
      EnvelopeFrame(hopCount: 0, ageSeconds: 0, envelope: request.encode()),
    );
    if (!ok) {
      page.timeout?.cancel();
      s.pages.remove(page);
      s.offered.removeAll(page.ids);
    }
  }

  Future<void> _onSync(_Session s, Envelope env) async {
    final peerId = s.peerId!;
    if (env.senderIdHex != peerId || env.recipientIdHex != myId) {
      await _reject(s, Reject.invalidRecipient);
      return;
    }
    if (!await env.verifySignature(crypto)) {
      await _reject(s, Reject.invalidSignature);
      return;
    }
    final now = _clock();
    try {
      if (env.type == MessageType.syncRequest) {
        final p = SyncRequestPayload.decode(env.payload);
        if (!bytesEqual(p.sessionTag, s.sessionTag!)) {
          await _reject(s, Reject.malformed);
          return;
        }
        final ids = p.ids.map(hexEncode).toList();
        await store.recordPeerHolds(peerId, ids, ForwardDirection.peerReported, now);
        s.sendQueue.removeWhere((o) => ids.contains(o.id));
        final wanted = [
          for (final id in await store.unseen(ids))
            if (!_inFlight.contains(id)) id,
        ];
        final response = await _buildEnvelope(
          MessageType.syncResponse,
          recipientId: s.hello!.card.deviceId(crypto),
          ttl: const Duration(minutes: 1),
          maxHops: 0,
          payload: (_) async => SyncResponsePayload(
            sessionTag: s.sessionTag!,
            ids: [for (final id in wanted) hexDecode(id)],
          ).encode(),
        );
        await _sendFrame(s, EnvelopeFrame(hopCount: 0, ageSeconds: 0, envelope: response.encode()));
      } else {
        final p = SyncResponsePayload.decode(env.payload);
        if (!bytesEqual(p.sessionTag, s.sessionTag!) || s.pages.isEmpty) return;
        final page = s.pages.removeFirst();
        page.timeout?.cancel();
        final offered = page.ids.toSet();
        final wanted = <String>{
          for (final raw in p.ids)
            if (offered.contains(hexEncode(raw))) hexEncode(raw),
        };
        final declined = offered.difference(wanted);
        await store.recordPeerHolds(peerId, declined, ForwardDirection.peerReported, now);
        s.offered.removeAll(declined);
        for (final row in await store.inventoryByIds(wanted.toList())) {
          s.sendQueue.add(_Outbound(row.id, row.priority, row.createdAt));
        }
        s.sendQueue.sort((a, b) {
          final p = b.priority.compareTo(a.priority);
          return p != 0 ? p : a.createdAt.compareTo(b.createdAt);
        });
        unawaited(_pump(s));
      }
    } on DmpReject catch (e) {
      await _reject(s, e.reason);
    }
  }

  /// Transfers the wanted messages of a session in priority order.
  Future<void> _pump(_Session s) async {
    if (s.pumping) return;
    s.pumping = true;
    final peerId = s.peerId!;
    try {
      while (s.sendQueue.isNotEmpty && !s.closed) {
        final next = s.sendQueue.removeAt(0);
        final now = _clock();
        final row = await store.inventory(next.id);
        final body = row?.envelope;
        if (row == null || body == null || row.localExpiry <= now) {
          s.offered.remove(next.id);
          continue;
        }
        final elapsed = now - row.receivedAt;
        final ok = await _sendFrame(
          s,
          EnvelopeFrame(
            hopCount: row.isOwn ? 0 : row.hopCount + 1,
            ageSeconds: row.ageAtReceipt + (elapsed < 0 ? 0 : elapsed ~/ 1000),
            envelope: body,
          ),
        );
        s.offered.remove(next.id);
        if (!ok) {
          // Not recorded: the message is offered again later.
          s.offerPending = true;
          continue;
        }
        _stats.forwarded++;
        await store.recordPeerHolds(peerId, [next.id], ForwardDirection.sentTo, now);
        if (row.isOwn) await store.advanceState(next.id, DeliveryState.forwarded);
      }
      if (!s.closed) {
        await store.markPeerSynced(peerId, _clock());
        if (s.offerPending) _scheduleOffer(s);
      }
    } finally {
      s.pumping = false;
      _emit();
    }
  }

  // --------------------------------------------------------------- maintenance

  /// Expiry, bounded-storage cleanup, retry of pending offers and periodic
  /// self-announcement. Runs on a timer while the mesh is active; also safe
  /// to call directly.
  Future<void> runMaintenance() async {
    final now = _clock();
    await store.sweep(now, _config);
    _authorLimiter.prune(now);
    if (!_running) return;
    if (now - _lastAnnounceAt >= _config.announceInterval.inMilliseconds || now < _lastAnnounceAt) {
      _lastAnnounceAt = now;
      try {
        await announce();
      } on MeshException {
        // Rate limited; the next interval tries again.
      }
    }
    _offerToAll();
    _emit();
  }

  // --------------------------------------------------------------------- sending

  Future<Envelope> _buildEnvelope(
    MessageType type, {
    Uint8List? recipientId,
    required Duration ttl,
    int? maxHops,
    required Future<Uint8List> Function(Uint8List header) payload,
  }) async {
    final now = _clock();
    final lifetime = ttl > type.maxLifetime ? type.maxLifetime : ttl;
    final hops = (maxHops ?? _config.maxHops).clamp(0, type.maxHops);
    final header = Envelope.buildHeader(
      type: type,
      priority: type.maxPriority,
      maxHops: hops,
      createdAt: now,
      expiresAt: now + lifetime.inMilliseconds,
      senderKey: identity.edPublic,
      recipientId: recipientId ?? Uint8List(idLength),
      nonce: crypto.randomBytes(8),
    );
    return Envelope.seal(
      crypto: crypto,
      author: identity,
      header: header,
      payload: await payload(header),
    );
  }

  void _checkSendRate(MessageType type) {
    final now = _clock();
    if (!_authorLimiter.wouldAllow(myId, type, now)) {
      throw const MeshException(MeshFailure.rateLimited);
    }
    _authorLimiter.record(myId, type, now);
  }

  Future<void> _publish(Envelope env, _Effects effects) async {
    await _commit(env, effects, hop: 0, ageSeconds: 0, now: _clock());
    _stats.created++;
    _offerToAll(urgent: env.priority == Priority.emergency);
    _emit();
  }

  Future<void> _acknowledge(Envelope original, MessageType type, List<Uint8List> ids) async {
    final now = _clock();
    if (!_authorLimiter.wouldAllow(myId, type, now)) return;
    _authorLimiter.record(myId, type, now);
    final ack = await _buildEnvelope(
      type,
      recipientId: original.senderId,
      ttl: type.maxLifetime,
      payload: (_) async => AckPayload(ids).encode(),
    );
    await _publish(ack, _Effects());
  }

  ChatMessagesCompanion _outgoingChat(
    Envelope env, {
    required String conversationId,
    required String body,
    GeoPoint? location,
  }) => ChatMessagesCompanion.insert(
    id: env.idHex,
    conversationId: conversationId,
    senderId: myId,
    senderName: Value(displayName()),
    outgoing: true,
    kind: Value(location == null ? ChatKind.text : ChatKind.location),
    body: body,
    latitude: Value(location?.latitude),
    longitude: Value(location?.longitude),
    accuracyMeters: Value(location?.accuracyMeters),
    locationCapturedAt: Value(location?.capturedAt),
    locationSource: Value(location?.source.code),
    state: DeliveryState.queued.index,
    createdAt: env.createdAt,
    expiresAt: env.expiresAt,
    receivedAt: env.createdAt,
    readLocally: const Value(true),
    readAckSent: const Value(true),
  );

  Future<Uint8List> _recipientKey(String recipientIdHex) async {
    if (recipientIdHex == myId) throw const MeshException(MeshFailure.invalid);
    if (await store.isBlocked(recipientIdHex)) throw const MeshException(MeshFailure.blocked);
    final key = await store.xPublicFor(recipientIdHex);
    if (key == null) throw const MeshException(MeshFailure.unknownRecipientKey);
    return key;
  }

  /// Sends an end-to-end encrypted private message. Returns the message id.
  Future<String> sendDirectMessage(
    String recipientIdHex,
    String text, {
    Duration? ttl,
    int? maxHops,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) throw const MeshException(MeshFailure.empty);
    final plaintext = TextBody(trimmed).encode();
    if (TextBody.decode(plaintext).text != trimmed) throw const MeshException(MeshFailure.tooLong);
    final xPublic = await _recipientKey(recipientIdHex);
    _checkSendRate(MessageType.directMessage);
    final env = await _buildEnvelope(
      MessageType.directMessage,
      recipientId: hexDecode(recipientIdHex),
      ttl: ttl ?? _config.directMessageTtl,
      maxHops: maxHops,
      payload: (header) =>
          _sealed.seal(plaintext: plaintext, recipientXPublic: xPublic, header: header),
    );
    await _publish(
      env,
      _Effects()
        ..persist = () => store.insertChatMessage(
          _outgoingChat(env, conversationId: recipientIdHex, body: trimmed),
          countUnread: false,
        ),
    );
    return env.idHex;
  }

  /// Sends a signed, publicly readable broadcast.
  Future<String> sendPublicBroadcast(String text, {Duration? ttl, int? maxHops}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) throw const MeshException(MeshFailure.empty);
    final payload = PublicBroadcastPayload(senderName: displayName(), text: trimmed).encode();
    if (PublicBroadcastPayload.decode(payload).text != trimmed) {
      throw const MeshException(MeshFailure.tooLong);
    }
    _checkSendRate(MessageType.publicBroadcast);
    final env = await _buildEnvelope(
      MessageType.publicBroadcast,
      ttl: ttl ?? _config.broadcastTtl,
      maxHops: maxHops,
      payload: (_) async => payload,
    );
    await _publish(
      env,
      _Effects()
        ..persist = () => store.insertChatMessage(
          _outgoingChat(env, conversationId: publicConversationId, body: trimmed),
          countUnread: false,
        ),
    );
    return env.idHex;
  }

  /// Shares a position with one contact (encrypted) or publicly when
  /// [recipientIdHex] is null.
  Future<String> sendLocation({
    String? recipientIdHex,
    required GeoPoint location,
    String note = '',
    Duration? ttl,
  }) async {
    final Uint8List? xPublic = recipientIdHex == null ? null : await _recipientKey(recipientIdHex);
    _checkSendRate(MessageType.locationShare);
    final env = await _buildEnvelope(
      MessageType.locationShare,
      recipientId: recipientIdHex == null ? null : hexDecode(recipientIdHex),
      ttl: ttl ?? _config.broadcastTtl,
      payload: (header) async => xPublic == null
          ? PublicLocationPayload(
              senderName: displayName(),
              location: location,
              note: note,
            ).encode()
          : await _sealed.seal(
              plaintext: PrivateLocationBody(location: location, note: note).encode(),
              recipientXPublic: xPublic,
              header: header,
            ),
    );
    await _publish(
      env,
      _Effects()
        ..persist = () => store.insertChatMessage(
          _outgoingChat(
            env,
            conversationId: recipientIdHex ?? publicConversationId,
            body: clampUtf8(note, 200),
            location: location,
          ),
          countUnread: false,
        ),
    );
    return env.idHex;
  }

  /// Broadcasts an SOS. Returns the emergency id.
  Future<String> sendSos({
    required SosCategory category,
    String description = '',
    int peopleCount = 1,
    GeoPoint? location,
    Duration? ttl,
    int? maxHops,
  }) async {
    _checkSendRate(MessageType.sosAlert);
    final payload = SosAlertPayload(
      category: category,
      peopleCount: peopleCount,
      senderName: displayName(),
      description: description.trim(),
      location: location,
    );
    final env = await _buildEnvelope(
      MessageType.sosAlert,
      ttl: ttl ?? _config.sosTtl,
      maxHops: maxHops,
      payload: (_) async => payload.encode(),
    );
    await _publish(
      env,
      _Effects()
        ..persist = () => store.insertEmergency(
          EmergencyAlertsCompanion.insert(
            id: env.idHex,
            senderId: myId,
            senderName: displayName(),
            category: category.code,
            description: clampUtf8(description.trim(), 500),
            peopleCount: peopleCount.clamp(0, 0xffff),
            latitude: Value(location?.latitude),
            longitude: Value(location?.longitude),
            accuracyMeters: Value(location?.accuracyMeters),
            locationCapturedAt: Value(location?.capturedAt),
            locationSource: Value(location?.source.code),
            createdAt: env.createdAt,
            expiresAt: env.expiresAt,
            localExpiry: env.expiresAt,
            status: SosStatus.active.code,
            statusUpdatedAt: env.createdAt,
            isOwn: true,
            hopCount: 0,
            receivedAt: env.createdAt,
          ),
        ),
    );
    return env.idHex;
  }

  Duration _remaining(EmergencyAlert alert) {
    final ms = alert.expiresAt - _clock();
    return Duration(milliseconds: ms < 60000 ? 60000 : ms);
  }

  /// Author update of an own SOS, or an assistance response to someone
  /// else's.
  Future<String> updateSos(
    String emergencyIdHex,
    SosStatus status, {
    String note = '',
    int? peopleCount,
    GeoPoint? location,
  }) async {
    final alert = await store.emergency(emergencyIdHex);
    if (alert == null) throw const MeshException(MeshFailure.unknownEmergency);
    if (status.code > SosStatus.resolvedBySender.code) {
      throw const MeshException(MeshFailure.invalid);
    }
    if (!alert.isOwn && status.ownerOnly) throw const MeshException(MeshFailure.notAuthor);
    _checkSendRate(MessageType.sosUpdate);
    final payload = SosUpdatePayload(
      emergencyId: hexDecode(emergencyIdHex),
      status: status,
      peopleCount: peopleCount ?? alert.peopleCount,
      note: note.trim(),
      location: location,
    );
    final env = await _buildEnvelope(
      MessageType.sosUpdate,
      ttl: _remaining(alert),
      payload: (_) async => payload.encode(),
    );
    await _publish(env, _Effects()..persist = () => _applySosUpdate(env, payload));
    return env.idHex;
  }

  /// Cancels an own SOS with an authenticated SOS_CANCEL.
  Future<String> cancelSos(String emergencyIdHex, {String reason = ''}) async {
    final alert = await store.emergency(emergencyIdHex);
    if (alert == null) throw const MeshException(MeshFailure.unknownEmergency);
    if (!alert.isOwn) throw const MeshException(MeshFailure.notAuthor);
    _checkSendRate(MessageType.sosCancel);
    final payload = SosCancelPayload(emergencyId: hexDecode(emergencyIdHex), reason: reason.trim());
    final env = await _buildEnvelope(
      MessageType.sosCancel,
      ttl: _remaining(alert),
      payload: (_) async => payload.encode(),
    );
    await _publish(env, _Effects()..persist = () => _applySosCancel(env, payload));
    return env.idHex;
  }

  Future<String> sendSafetyStatus({
    required SafetyState status,
    String note = '',
    GeoPoint? location,
    Duration? ttl,
  }) async {
    _checkSendRate(MessageType.safetyStatus);
    final payload = SafetyStatusPayload(
      status: status,
      senderName: displayName(),
      note: note.trim(),
      location: location,
    );
    final env = await _buildEnvelope(
      MessageType.safetyStatus,
      ttl: ttl ?? _config.safetyTtl,
      payload: (_) async => payload.encode(),
    );
    await _publish(
      env,
      _Effects()
        ..persist = () => store.putSafetyStatus(
          SafetyStatusesCompanion.insert(
            senderId: myId,
            messageId: env.idHex,
            senderName: displayName(),
            status: status.code,
            note: clampUtf8(note.trim(), 200),
            latitude: Value(location?.latitude),
            longitude: Value(location?.longitude),
            accuracyMeters: Value(location?.accuracyMeters),
            locationCapturedAt: Value(location?.capturedAt),
            createdAt: env.createdAt,
            expiresAt: env.expiresAt,
            localExpiry: env.expiresAt,
            receivedAt: env.createdAt,
            isOwn: true,
            hopCount: 0,
          ),
        ),
    );
    return env.idHex;
  }

  /// Floods this device's identity card a few hops so that others can
  /// address encrypted messages to it.
  Future<String> announce() async {
    _checkSendRate(MessageType.peerAnnouncement);
    final card = await identity.card(crypto, clampUtf8(displayName(), 64));
    final env = await _buildEnvelope(
      MessageType.peerAnnouncement,
      ttl: _config.announcementTtl,
      payload: (_) async => card.encode(),
    );
    await _publish(env, _Effects());
    return env.idHex;
  }

  /// Marks incoming messages of a conversation as read and, when enabled,
  /// tells the sender with READ_ACKs.
  Future<void> markConversationRead(String conversationId) async {
    final pending = await store.unreadAckPending(conversationId);
    var ackSent = false;
    if (conversationId != publicConversationId &&
        _config.sendReadReceipts &&
        pending.isNotEmpty &&
        !await store.isBlocked(conversationId)) {
      final ids = [for (final m in pending) hexDecode(m.id)];
      for (var i = 0; i < ids.length; i += maxAckIds) {
        final chunk = ids.sublist(i, i + maxAckIds > ids.length ? ids.length : i + maxAckIds);
        final now = _clock();
        if (!_authorLimiter.wouldAllow(myId, MessageType.readAck, now)) break;
        _authorLimiter.record(myId, MessageType.readAck, now);
        final ack = await _buildEnvelope(
          MessageType.readAck,
          recipientId: hexDecode(conversationId),
          ttl: MessageType.readAck.maxLifetime,
          payload: (_) async => AckPayload(chunk).encode(),
        );
        await _publish(ack, _Effects());
      }
      ackSent = true;
    }
    await store.markConversationRead(conversationId, ackSent: ackSent);
  }

  /// Offers every pending message to every connected peer again.
  void retryPending() => _offerToAll(urgent: true);
}
