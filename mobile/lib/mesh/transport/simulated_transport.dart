import 'dart:async';
import 'dart:typed_data';

import 'mesh_transport.dart';

/// In-memory radio environment for tests. Nodes are joined with [link] and
/// separated with [unlink]; payloads are delivered asynchronously and in
/// order.
///
/// This exists so routing can be tested without devices. It is never
/// constructed by the production application: `main.dart` wires
/// `NearbyTransport` only.
class SimulatedMedium {
  final Map<String, SimulatedTransport> _nodes = {};
  final Set<String> _links = {};

  /// When set, decides per payload whether it is lost in transit.
  bool Function(String from, String to, Uint8List payload)? dropPayload;

  /// Called for every payload handed to the medium (delivered or not).
  void Function(String from, String to, Uint8List payload)? onPayload;

  static String _key(String a, String b) => a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';

  SimulatedTransport join(String endpointId) {
    final t = SimulatedTransport._(this, endpointId);
    _nodes[endpointId] = t;
    return t;
  }

  bool linked(String a, String b) => _links.contains(_key(a, b));

  /// Brings two nodes into range and connects them, as a real transport
  /// would after discovery.
  void link(String a, String b) {
    if (a == b || linked(a, b)) return;
    final na = _nodes[a];
    final nb = _nodes[b];
    if (na == null || nb == null || !na._active || !nb._active) return;
    _links.add(_key(a, b));
    na._connections.add(EndpointConnected(b, incoming: false));
    nb._connections.add(EndpointConnected(a, incoming: true));
  }

  void unlink(String a, String b) {
    if (!_links.remove(_key(a, b))) return;
    _nodes[a]?._connections.add(EndpointDisconnected(b));
    _nodes[b]?._connections.add(EndpointDisconnected(a));
  }

  void unlinkAll(String a) {
    for (final other in _nodes.keys.toList()) {
      unlink(a, other);
    }
  }

  Future<bool> _send(String from, String to, Uint8List payload) async {
    onPayload?.call(from, to, payload);
    if (!linked(from, to)) return false;
    if (dropPayload?.call(from, to, payload) ?? false) return false;
    final target = _nodes[to];
    if (target == null) return false;
    // Deliver on a later microtask turn, as a radio would.
    await Future<void>.delayed(Duration.zero);
    if (!linked(from, to)) return false;
    target._payloads.add(IncomingPayload(from, Uint8List.fromList(payload)));
    return true;
  }
}

class SimulatedTransport implements MeshTransport {
  SimulatedTransport._(this._medium, this.endpointId);

  final SimulatedMedium _medium;
  final String endpointId;
  bool _active = true;

  final _discovery = StreamController<DiscoveryEvent>.broadcast();
  final _connections = StreamController<ConnectionEvent>.broadcast();
  final _payloads = StreamController<IncomingPayload>.broadcast();
  final _errors = StreamController<TransportError>.broadcast();
  final _statusChanges = StreamController<TransportStatus>.broadcast();
  TransportStatus _status = const TransportStatus();

  @override
  TransportCapabilities get capabilities => const TransportCapabilities(
    name: 'Simulated (in-memory)',
    maxPayloadBytes: 32768,
    providesSignalStrength: false,
    providesDistance: false,
    encryptsLink: false,
    isSimulated: true,
  );

  @override
  Stream<DiscoveryEvent> get discoveryEvents => _discovery.stream;
  @override
  Stream<ConnectionEvent> get connectionEvents => _connections.stream;
  @override
  Stream<IncomingPayload> get payloads => _payloads.stream;
  @override
  Stream<TransportError> get errors => _errors.stream;
  @override
  Stream<TransportStatus> get statusChanges => _statusChanges.stream;
  @override
  TransportStatus get status => _status;

  /// Test hook: refuse to scan, as Android does when a permission is missing.
  bool refuseDiscovery = false;

  void _set(TransportStatus s) {
    _status = s;
    _statusChanges.add(s);
  }

  @override
  Future<void> startAdvertising(String localName) async =>
      _set(_status.copyWith(advertising: true));
  @override
  Future<void> stopAdvertising() async => _set(_status.copyWith(advertising: false));
  @override
  Future<void> startDiscovery() async {
    if (refuseDiscovery) {
      _errors.add(const TransportError(TransportErrorKind.discoveryFailed, 'refused by test'));
      return;
    }
    _set(_status.copyWith(discovering: true));
  }

  @override
  Future<void> stopDiscovery() async => _set(_status.copyWith(discovering: false));

  @override
  Future<void> connect(String endpointId) async => _medium.link(this.endpointId, endpointId);

  @override
  Future<void> disconnect(String endpointId) async => _medium.unlink(this.endpointId, endpointId);

  @override
  Future<bool> send(String endpointId, Uint8List payload) =>
      _active ? _medium._send(this.endpointId, endpointId, payload) : Future.value(false);

  /// Simulates the device going away (crash, radio off).
  void fail() {
    _active = false;
    _medium.unlinkAll(endpointId);
  }

  void recover() => _active = true;

  /// Test hook: inject raw bytes as if they arrived from [from].
  void injectPayload(String from, Uint8List bytes) => _payloads.add(IncomingPayload(from, bytes));

  @override
  Future<void> dispose() async {
    _medium.unlinkAll(endpointId);
    await _discovery.close();
    await _connections.close();
    await _payloads.close();
    await _errors.close();
    await _statusChanges.close();
  }
}
