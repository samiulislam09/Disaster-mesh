import 'dart:math';
import 'dart:typed_data';

import 'package:disaster_mesh/mesh/models/delivery_state.dart';
import 'package:disaster_mesh/mesh/protocol/bytes.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/protocol/envelope.dart';
import 'package:disaster_mesh/mesh/protocol/frames.dart';
import 'package:disaster_mesh/mesh/protocol/payloads.dart';
import 'package:disaster_mesh/mesh/protocol/reject.dart';
import 'package:disaster_mesh/mesh/routing/mesh_state.dart';
import 'package:disaster_mesh/mesh/transport/mesh_transport.dart';
import 'package:disaster_mesh/security/identity.dart';
import 'package:disaster_mesh/security/sealed_box.dart';
import 'package:drift/drift.dart' show Value;
import 'package:disaster_mesh/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/forge.dart';
import '../support/test_mesh.dart';

void main() {
  late TestMesh mesh;

  setUp(() => mesh = TestMesh());
  tearDown(() => mesh.dispose());

  Future<void> pair() async {
    await mesh.add('A');
    await mesh.add('B');
    mesh.link('A', 'B');
    await mesh.settle();
  }

  int rejected(String node, Reject reason) =>
      mesh[node].engine.snapshot.stats.rejected[reason] ?? 0;

  Future<LocalIdentity> stranger(String label) => LocalIdentity.fromSeeds(
        mesh.crypto,
        edSeed: TestMesh.seed(label, 1),
        xSeed: TestMesh.seed(label, 2),
      );

  group('signatures', () {
    test('an envelope with an invalid signature is rejected and not recorded', () async {
      await pair();
      final env = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'genuine').encode(),
        createdAt: mesh.now,
      );
      final bytes = env.encode();
      bytes[bytes.length - 1] ^= 0x01;
      mesh['B'].transport.injectPayload('A', rawFrame(bytes));
      await mesh.settle();

      expect(rejected('B', Reject.invalidSignature), 1);
      expect(await mesh['B'].messages(), isEmpty);
      expect(await mesh['B'].hasSeen(env.idHex), isFalse);
    });

    test('a modified payload invalidates the signature', () async {
      await pair();
      final env = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'meet at the bridge').encode(),
        createdAt: mesh.now,
      );
      final bytes = env.encode();
      bytes[envelopeFixedLength + 8] ^= 0x20; // changes one letter of the text
      mesh['B'].transport.injectPayload('A', rawFrame(bytes));
      await mesh.settle();

      expect(rejected('B', Reject.invalidSignature), 1);
      expect(await mesh['B'].messages(), isEmpty);
    });

    test('someone else cannot re-sign a message under the author id', () async {
      await pair();
      final mallory = await stranger('mallory');
      final env = await forgeEnvelope(
        mesh.crypto,
        mallory,
        type: MessageType.publicBroadcast,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'fake').encode(),
        createdAt: mesh.now,
      );
      // Swap in A's public key while keeping Mallory's signature.
      final bytes = env.encode();
      bytes.setRange(20, 52, mesh['A'].identity.edPublic);
      mesh['B'].transport.injectPayload('A', rawFrame(bytes));
      await mesh.settle();
      expect(rejected('B', Reject.invalidSignature), 1);
      expect(await mesh['B'].messages(), isEmpty);
    });
  });

  group('encryption', () {
    test('a relay holds only ciphertext', () async {
      await mesh.add('A');
      await mesh.add('B');
      await mesh.add('C');
      mesh.link('A', 'B');
      mesh.link('B', 'C');
      await mesh.settle();
      const secret = 'the code is 4-7-1-9';
      // Capture what B actually transmits towards C.
      Uint8List? onWire;
      mesh.tap = (from, to, payload) {
        if (from != 'B' || payload[0] != FrameType.envelope.code) return;
        final frame = Frame.decode(payload) as EnvelopeFrame;
        if (Envelope.decode(mesh.crypto, frame.envelope).type == MessageType.directMessage) {
          onWire = frame.envelope;
        }
      };
      await mesh['A'].engine.sendDirectMessage(mesh['C'].id, secret);
      await mesh.settle();
      expect((await mesh['C'].messages()).single.body, secret);

      expect(onWire, isNotNull);
      expect(String.fromCharCodes(onWire!).contains(secret), isFalse);
      // B has no key that opens it.
      final env = Envelope.decode(mesh.crypto, onWire!);
      final opened = await SealedBox(mesh.crypto).open(
        payload: env.payload,
        recipientXSeed: mesh['B'].identity.xSeed,
        recipientXPublic: mesh['B'].identity.xPublic,
        header: env.header,
      );
      expect(opened, isNull);
    });

    test('a message sealed to the wrong key is not delivered or acknowledged', () async {
      await pair();
      final wrong = await stranger('carol');
      final header = Envelope.buildHeader(
        type: MessageType.directMessage,
        priority: Priority.normal,
        maxHops: 10,
        createdAt: mesh.now,
        expiresAt: mesh.now + 3600000,
        senderKey: mesh['A'].identity.edPublic,
        recipientId: mesh['B'].identity.deviceId,
        nonce: mesh.crypto.randomBytes(8),
      );
      final payload = await SealedBox(mesh.crypto).seal(
        plaintext: const TextBody('for carol really').encode(),
        recipientXPublic: wrong.xPublic,
        header: header,
      );
      final env = await Envelope.seal(
        crypto: mesh.crypto,
        author: mesh['A'].identity,
        header: header,
        payload: payload,
      );
      mesh['B'].transport.injectPayload('A', frameOf(env));
      await mesh.settle();

      expect(await mesh['B'].messages(), isEmpty);
      expect(await mesh['B'].hasSeen(env.idHex), isTrue);
      final events = await mesh['B'].db.select(mesh['B'].db.networkEvents).get();
      expect(events.map((e) => e.kind), contains('undecryptable_message'));
      final acks = await (mesh['B'].db.select(mesh['B'].db.messageInventory)
            ..where((t) => t.type.equals(MessageType.deliveryAck.code)))
          .get();
      expect(acks, isEmpty);
    });

    test('ciphertext copied into another sender\'s envelope does not open', () async {
      await pair();
      final id = await mesh['A'].engine.sendDirectMessage(mesh['B'].id, 'original');
      final original = Envelope.decode(mesh.crypto, (await mesh['A'].store.inventory(id))!.envelope!);
      final mallory = await stranger('mallory');
      final copy = await forgeEnvelope(
        mesh.crypto,
        mallory,
        type: MessageType.directMessage,
        payload: original.payload,
        recipientId: mesh['B'].identity.deviceId,
        createdAt: mesh.now,
      );
      mesh['B'].transport.injectPayload('A', frameOf(copy, hop: 1));
      await mesh.settle();
      final bodies = (await mesh['B'].messages()).map((m) => m.senderId).toSet();
      expect(bodies, {mesh['A'].id}, reason: 'only the genuine message is shown');
    });

    test('sealed box round trip and tamper detection', () async {
      final box = SealedBox(mesh.crypto);
      final bob = await stranger('bob');
      final header = Uint8List.fromList(List.generate(envelopeHeaderLength, (i) => i));
      final sealed = await box.seal(
        plaintext: [1, 2, 3, 4],
        recipientXPublic: bob.xPublic,
        header: header,
      );
      expect(sealed.length, 4 + SealedBox.overhead);
      Future<Uint8List?> open(List<int> payload, List<int> aad) => box.open(
            payload: payload,
            recipientXSeed: bob.xSeed,
            recipientXPublic: bob.xPublic,
            header: aad,
          );
      expect(await open(sealed, header), [1, 2, 3, 4]);
      final flipped = Uint8List.fromList(sealed)..[60] ^= 1;
      expect(await open(flipped, header), isNull);
      final otherHeader = Uint8List.fromList(header)..[5] ^= 1;
      expect(await open(sealed, otherHeader), isNull);
      expect(await open(sealed.sublist(0, 40), header), isNull);
      // Low-order point as ephemeral key gives an all-zero secret.
      final zeroKey = Uint8List.fromList(sealed)..fillRange(0, 32, 0);
      expect(await open(zeroKey, header), isNull);
    });
  });

  group('replay and duplicates', () {
    test('a replayed envelope is a duplicate while its tombstone exists', () async {
      await pair();
      final id = await mesh['A'].engine.sendPublicBroadcast('once');
      await mesh.settle();
      final bytes = (await mesh['A'].store.inventory(id))!.envelope!;
      for (var i = 0; i < 3; i++) {
        mesh['B'].transport.injectPayload('A', rawFrame(bytes));
      }
      await mesh.settle();
      expect(await mesh['B'].messages('public'), hasLength(1));
      expect(mesh['B'].engine.snapshot.stats.duplicates, 3);
    });

    test('after the tombstone is purged a replay is rejected as expired', () async {
      await pair();
      final id = await mesh['A']
          .engine
          .sendPublicBroadcast('old news', ttl: const Duration(minutes: 10));
      await mesh.settle();
      final bytes = (await mesh['A'].store.inventory(id))!.envelope!;

      mesh.advance(const Duration(hours: 13));
      await mesh.maintain();
      expect(await mesh['B'].hasSeen(id), isFalse, reason: 'tombstone purged');

      // The attacker also lies about the age.
      mesh['B'].transport.injectPayload('A', rawFrame(bytes, age: 0));
      await mesh.settle();
      expect(rejected('B', Reject.expired), 1);
      expect(await mesh['B'].hasSeen(id), isFalse);
    });

    test('a message from too far in the future is rejected', () async {
      await pair();
      final env = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'tomorrow').encode(),
        createdAt: mesh.now + const Duration(hours: 13).inMilliseconds,
      );
      mesh['B'].transport.injectPayload('A', frameOf(env));
      await mesh.settle();
      expect(rejected('B', Reject.fromFuture), 1);
    });
  });

  group('malformed and oversized input', () {
    test('truncated, padded and unknown frames are rejected', () async {
      await pair();
      final id = await mesh['A'].engine.sendPublicBroadcast('ok');
      await mesh.settle();
      final bytes = (await mesh['A'].store.inventory(id))!.envelope!;
      mesh['B'].transport
        ..injectPayload('A', rawFrame(bytes.sublist(0, bytes.length - 3)))
        ..injectPayload('A', rawFrame(Uint8List.fromList([...bytes, 0])))
        ..injectPayload('A', Uint8List.fromList([99, 1, 2, 3]))
        ..injectPayload('A', Uint8List(0));
      await mesh.settle();
      expect(rejected('B', Reject.malformed), 4);
      expect(mesh['B'].engine.snapshot.sessions, hasLength(1), reason: 'below the disconnect budget');
    });

    test('a link that keeps sending garbage is closed', () async {
      await pair();
      for (var i = 0; i < maxMalformedFramesPerLink; i++) {
        mesh['B'].transport.injectPayload('A', Uint8List.fromList([3, 0, 0]));
      }
      await mesh.settle();
      expect(mesh['B'].engine.snapshot.sessions, isEmpty);
    });

    test('random bytes never crash the engine', () async {
      await pair();
      final random = Random(7);
      for (var i = 0; i < 300; i++) {
        final n = random.nextInt(300);
        final junk = Uint8List.fromList(List.generate(n, (_) => random.nextInt(256)));
        // Make most of them look like envelope frames to reach the decoder.
        if (n > 0 && i.isEven) junk[0] = FrameType.envelope.code;
        mesh['B'].transport.injectPayload('A', junk);
        if (i % 4 == 0) {
          // Stay under the malformed budget by reconnecting.
          mesh.unlink('A', 'B');
          mesh.link('A', 'B');
          await Future<void>.delayed(const Duration(milliseconds: 1));
        }
      }
      await mesh.settle();
      expect(await mesh['B'].messages(), isEmpty);
      mesh.link('A', 'B');
      await mesh.settle();
      // Still fully functional afterwards.
      await mesh['A'].engine.sendPublicBroadcast('still alive');
      await mesh.settle();
      expect((await mesh['B'].messages('public')).single.body, 'still alive');
    });

    test('oversized frames and payload lengths are rejected', () async {
      await pair();
      mesh['B'].transport.injectPayload(
        'A',
        Uint8List(maxFrameLength + 1)..[0] = FrameType.envelope.code,
      );
      // Declared payload length above the limit.
      final header = Envelope.buildHeader(
        type: MessageType.publicBroadcast,
        priority: Priority.normal,
        maxHops: 10,
        createdAt: mesh.now,
        expiresAt: mesh.now + 60000,
        senderKey: mesh['A'].identity.edPublic,
        recipientId: Uint8List(idLength),
        nonce: Uint8List(8),
      );
      final big = concatBytes([
        header,
        [0x10, 0x01],
        Uint8List(4097),
        Uint8List(64),
      ]);
      expect(big.length, lessThanOrEqualTo(maxFrameLength - 6));
      mesh['B'].transport.injectPayload('A', rawFrame(big));
      await mesh.settle();
      expect(rejected('B', Reject.oversized), 2);
      expect(
        () => Envelope.seal(
          crypto: mesh.crypto,
          author: mesh['A'].identity,
          header: header,
          payload: Uint8List(4097),
        ),
        throwsA(isA<DmpReject>().having((e) => e.reason, 'reason', Reject.oversized)),
      );
    });

    test('unsupported version, unknown type and field rule violations', () async {
      await pair();
      Future<Uint8List> base() async => (await forgeEnvelope(
            mesh.crypto,
            mesh['A'].identity,
            type: MessageType.publicBroadcast,
            payload: const PublicBroadcastPayload(senderName: 'A', text: 'x').encode(),
            createdAt: mesh.now,
          ))
              .encode();

      final v2 = await base()
        ..[0] = 2;
      final unknownType = await base()
        ..[1] = 77;
      final emergencyChat = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        priority: Priority.emergency,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'look at me').encode(),
        createdAt: mesh.now,
      );
      final tooLong = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        ttl: const Duration(days: 30),
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'forever').encode(),
        createdAt: mesh.now,
      );
      final tooFar = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.peerAnnouncement,
        maxHops: 16,
        payload: (await mesh['A'].identity.card(mesh.crypto, 'A')).encode(),
        createdAt: mesh.now,
      );
      final addressedBroadcast = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.sosAlert,
        recipientId: mesh['B'].identity.deviceId,
        payload: const SosAlertPayload(
          category: SosCategory.fire,
          peopleCount: 1,
          senderName: 'A',
          description: '',
        ).encode(),
        createdAt: mesh.now,
      );
      final dmToNobody = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.directMessage,
        payload: Uint8List(80),
        createdAt: mesh.now,
      );
      mesh['B'].transport
        ..injectPayload('A', rawFrame(v2))
        ..injectPayload('A', rawFrame(unknownType))
        ..injectPayload('A', frameOf(emergencyChat))
        ..injectPayload('A', frameOf(tooLong))
        ..injectPayload('A', frameOf(tooFar))
        ..injectPayload('A', frameOf(addressedBroadcast))
        ..injectPayload('A', frameOf(dmToNobody));
      await mesh.settle();
      expect(rejected('B', Reject.unsupportedVersion), 1);
      expect(rejected('B', Reject.unsupportedType), 1);
      expect(rejected('B', Reject.invalidField), 3);
      expect(rejected('B', Reject.invalidRecipient), 2);
      expect(await mesh['B'].messages(), isEmpty);
      expect(await mesh['B'].db.select(mesh['B'].db.emergencyAlerts).get(), isEmpty);
    });

    test('a validly signed envelope with an undecodable payload is dropped', () async {
      await pair();
      final env = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.sosAlert,
        payload: [200, 0, 1, 0],
        createdAt: mesh.now,
      );
      mesh['B'].transport.injectPayload('A', frameOf(env));
      await mesh.settle();
      expect(rejected('B', Reject.malformed), 1);
      expect(await mesh['B'].hasSeen(env.idHex), isFalse);
    });
  });

  group('SOS authorisation', () {
    test('only the author can cancel or resolve; responses do not change status', () async {
      await mesh.add('A');
      await mesh.add('B');
      await mesh.add('C');
      mesh.link('A', 'B');
      mesh.link('B', 'C');
      await mesh.settle();
      final sos = await mesh['A'].engine.sendSos(
            category: SosCategory.floodRescue,
            description: 'roof of the clinic',
            peopleCount: 4,
          );
      await mesh.settle();
      expect((await mesh['C'].store.emergency(sos))!.status, SosStatus.active.code);

      // C forges a cancel and a "resolved" update for A's emergency.
      final cancel = await forgeEnvelope(
        mesh.crypto,
        mesh['C'].identity,
        type: MessageType.sosCancel,
        payload: SosCancelPayload(emergencyId: hexDecode(sos), reason: 'false alarm').encode(),
        createdAt: mesh.now + 1000,
      );
      final resolve = await forgeEnvelope(
        mesh.crypto,
        mesh['C'].identity,
        type: MessageType.sosUpdate,
        payload: SosUpdatePayload(
          emergencyId: hexDecode(sos),
          status: SosStatus.resolvedBySender,
          peopleCount: 0,
          note: 'all fine',
        ).encode(),
        createdAt: mesh.now + 1000,
      );
      mesh['B'].transport
        ..injectPayload('C', frameOf(cancel))
        ..injectPayload('C', frameOf(resolve));
      await mesh.settle();
      for (final n in ['A', 'B', 'C']) {
        expect((await mesh[n].store.emergency(sos))!.status, SosStatus.active.code, reason: n);
      }
      // The engine API refuses as well.
      expect(
        () => mesh['C'].engine.cancelSos(sos),
        throwsA(isA<MeshException>().having((e) => e.reason, 'reason', MeshFailure.notAuthor)),
      );
      expect(
        () => mesh['C'].engine.updateSos(sos, SosStatus.resolvedBySender),
        throwsA(isA<MeshException>().having((e) => e.reason, 'reason', MeshFailure.notAuthor)),
      );

      // A genuine offer of assistance is recorded as a response only.
      await mesh['C'].engine.updateSos(sos, SosStatus.assistanceOffered, note: 'boat, 20 min');
      await mesh.settle();
      final atA = (await mesh['A'].store.emergency(sos))!;
      expect(atA.status, SosStatus.active.code);
      final responses = await mesh['A'].db.select(mesh['A'].db.emergencyResponses).get();
      expect(responses.single.responderId, mesh['C'].id);
      expect(responses.single.status, SosStatus.assistanceOffered.code);

      // The author's own cancel is honoured everywhere and is final.
      mesh.advance(const Duration(seconds: 5));
      await mesh['A'].engine.cancelSos(sos, reason: 'safe now');
      await mesh.settle();
      for (final n in ['A', 'B', 'C']) {
        final e = (await mesh[n].store.emergency(sos))!;
        expect(e.status, SosStatus.cancelled.code, reason: n);
        expect(e.statusNote, 'safe now');
      }
      expect(
        () => mesh['A'].engine.updateSos(sos, SosStatus.active),
        returnsNormally,
      );
      await mesh.settle();
      expect((await mesh['C'].store.emergency(sos))!.status, SosStatus.cancelled.code);
    });

    test('a cancel that arrives before its alert is applied when the alert arrives', () async {
      await pair();
      mesh.unlink('A', 'B');
      await mesh.settle();
      final sos = await mesh['A'].engine.sendSos(category: SosCategory.fire);
      mesh.advance(const Duration(seconds: 2));
      final cancelId = await mesh['A'].engine.cancelSos(sos);
      final alert = (await mesh['A'].store.inventory(sos))!.envelope!;
      final cancel = (await mesh['A'].store.inventory(cancelId))!.envelope!;
      await mesh.add('X');
      mesh.link('B', 'X');
      await mesh.settle();
      mesh['B'].transport.injectPayload('X', rawFrame(cancel, hop: 1));
      await mesh.settle();
      expect(await mesh['B'].store.emergency(sos), isNull);
      mesh['B'].transport.injectPayload('X', rawFrame(alert, hop: 1));
      await mesh.settle();
      expect((await mesh['B'].store.emergency(sos))!.status, SosStatus.cancelled.code);
    });

    test('SOS flooding by one author is rate limited at the receiver', () async {
      await pair();
      final spammer = await stranger('spammer');
      for (var i = 0; i < 8; i++) {
        final env = await forgeEnvelope(
          mesh.crypto,
          spammer,
          type: MessageType.sosAlert,
          payload: SosAlertPayload(
            category: SosCategory.other,
            peopleCount: 1,
            senderName: 'spam',
            description: 'fake $i',
          ).encode(),
          createdAt: mesh.now + i,
        );
        mesh['B'].transport.injectPayload('A', frameOf(env, hop: 1));
      }
      await mesh.settle();
      expect(await mesh['B'].db.select(mesh['B'].db.emergencyAlerts).get(), hasLength(3));
      expect(rejected('B', Reject.rateLimited), 5);
    });
  });

  group('peer authentication', () {
    /// A raw endpoint with no engine, used to speak the handshake by hand.
    Future<(MeshTransport, List<Frame>)> rawPeer(String name) async {
      final t = mesh.medium.join(name);
      final frames = <Frame>[];
      t.payloads.listen((p) {
        try {
          frames.add(Frame.decode(p.bytes));
        } on DmpReject {
          // ignore
        }
      });
      return (t, frames);
    }

    test('a peer that cannot prove its identity key is disconnected', () async {
      await mesh.add('B');
      final (raw, frames) = await rawPeer('M');
      mesh.link('M', 'B');
      await mesh.settle();
      final hello = frames.whereType<HelloFrame>().single;

      // M presents A's genuine card but signs with its own key.
      final alice = await stranger('A');
      final mallory = await stranger('mallory');
      final nonce = mesh.crypto.randomBytes(32);
      await raw.send(
        'B',
        HelloFrame(
          version: 1,
          minVersion: 1,
          capabilities: 0,
          timeMs: mesh.now,
          nonce: nonce,
          card: await alice.card(mesh.crypto, 'A'),
        ).encode(),
      );
      await raw.send(
        'B',
        AuthFrame(
          await mesh.crypto.sign(
            mallory.edSeed,
            authTranscript(
              signerEdPublic: alice.edPublic,
              verifierEdPublic: hello.card.edPublic,
              signerNonce: nonce,
              verifierNonce: hello.nonce,
            ),
          ),
        ).encode(),
      );
      await mesh.settle();

      expect(mesh['B'].engine.snapshot.sessions, isEmpty);
      expect(mesh.medium.linked('M', 'B'), isFalse);
      expect(frames.whereType<ErrorFrame>().single.code, LinkError.authFailed.code);
      expect(await mesh['B'].store.peer(alice.deviceIdHex), isNull);
    });

    test('a reflected handshake is refused', () async {
      await mesh.add('B');
      final (raw, frames) = await rawPeer('M');
      mesh.link('M', 'B');
      await mesh.settle();
      await raw.send('B', frames.whereType<HelloFrame>().single.encode());
      await mesh.settle();
      expect(mesh['B'].engine.snapshot.sessions, isEmpty);
    });

    test('a signature over a stale nonce does not authenticate', () async {
      await mesh.add('B');
      final alice = await stranger('A');
      final (raw, frames) = await rawPeer('M');
      mesh.link('M', 'B');
      await mesh.settle();
      final hello = frames.whereType<HelloFrame>().single;
      final nonce = mesh.crypto.randomBytes(32);
      await raw.send(
        'B',
        HelloFrame(
          version: 1,
          minVersion: 1,
          capabilities: 0,
          timeMs: mesh.now,
          nonce: nonce,
          card: await alice.card(mesh.crypto, 'A'),
        ).encode(),
      );
      // A genuine signature by A, but for a different session nonce of B.
      await raw.send(
        'B',
        AuthFrame(
          await mesh.crypto.sign(
            alice.edSeed,
            authTranscript(
              signerEdPublic: alice.edPublic,
              verifierEdPublic: hello.card.edPublic,
              signerNonce: nonce,
              verifierNonce: mesh.crypto.randomBytes(32),
            ),
          ),
        ).encode(),
      );
      await mesh.settle();
      expect(mesh['B'].engine.snapshot.sessions, isEmpty);
    });

    test('envelopes before authentication are ignored', () async {
      await mesh.add('A', start: false);
      await mesh.add('B');
      final (raw, _) = await rawPeer('M');
      mesh.link('M', 'B');
      final env = await forgeEnvelope(
        mesh.crypto,
        mesh['A'].identity,
        type: MessageType.publicBroadcast,
        payload: const PublicBroadcastPayload(senderName: 'A', text: 'sneaky').encode(),
        createdAt: mesh.now,
      );
      await raw.send('B', frameOf(env));
      await mesh.settle();
      expect(await mesh['B'].messages(), isEmpty);
      expect(await mesh['B'].hasSeen(env.idHex), isFalse);
    });

    test('an unsupported protocol version is refused in the handshake', () async {
      await mesh.add('B');
      final alice = await stranger('A');
      final (raw, frames) = await rawPeer('M');
      mesh.link('M', 'B');
      await mesh.settle();
      await raw.send(
        'B',
        HelloFrame(
          version: 9,
          minVersion: 5,
          capabilities: 0,
          timeMs: mesh.now,
          nonce: mesh.crypto.randomBytes(32),
          card: await alice.card(mesh.crypto, 'A'),
        ).encode(),
      );
      await mesh.settle();
      expect(frames.whereType<ErrorFrame>().single.code, LinkError.unsupportedVersion.code);
      expect(mesh['B'].engine.snapshot.sessions, isEmpty);
    });

    test('a blocked identity cannot connect and its messages are dropped', () async {
      await mesh.add('A');
      await mesh.add('B');
      await mesh.add('C');
      await mesh['B'].db.into(mesh['B'].db.contacts).insert(
            ContactsCompanion.insert(
              deviceId: mesh['A'].id,
              edPublic: mesh['A'].identity.edPublic,
              xPublic: mesh['A'].identity.xPublic,
              displayName: 'A',
              blocked: const Value(true),
              addedAt: mesh.now,
            ),
          );
      mesh.link('A', 'B');
      await mesh.settle();
      expect(mesh['B'].engine.snapshot.sessions, isEmpty);

      // Through a relay the blocked author's message still gets dropped.
      mesh.link('A', 'C');
      mesh.link('C', 'B');
      await mesh.settle();
      await mesh['A'].engine.sendPublicBroadcast('from a blocked author');
      await mesh.settle();
      expect(await mesh['C'].messages('public'), hasLength(1));
      expect(await mesh['B'].messages('public'), isEmpty);
    });
  });

  group('identity', () {
    test('card verification, tampering and QR round trip', () async {
      final alice = await stranger('alice');
      final card = await alice.card(mesh.crypto, 'আলিস');
      expect(await card.verify(mesh.crypto), isTrue);

      final qr = card.toQr();
      expect(qr, startsWith('dmesh:1:'));
      final parsed = IdentityCard.fromQr(qr);
      expect(parsed.name, 'আলিস');
      expect(await parsed.verify(mesh.crypto), isTrue);
      expect(hexEncode(parsed.deviceId(mesh.crypto)), alice.deviceIdHex);

      final renamed = IdentityCard(
        edPublic: card.edPublic,
        xPublic: card.xPublic,
        name: 'Mallory',
        signature: card.signature,
      );
      expect(await renamed.verify(mesh.crypto), isFalse);
      final mallory = await stranger('mallory');
      final swappedKey = IdentityCard(
        edPublic: card.edPublic,
        xPublic: mallory.xPublic,
        name: card.name,
        signature: card.signature,
      );
      expect(await swappedKey.verify(mesh.crypto), isFalse);

      expect(() => IdentityCard.fromQr('https://example.org'), throwsA(isA<DmpReject>()));
      expect(() => IdentityCard.fromQr('dmesh:1:!!!!'), throwsA(isA<DmpReject>()));
      expect(() => IdentityCard.fromQr('dmesh:1:AAAA'), throwsA(isA<DmpReject>()));
    });

    test('device id and fingerprint are derived from the public keys', () async {
      final a = await stranger('alice');
      final b = await stranger('bob');
      expect(a.deviceId.length, 16);
      expect(a.deviceIdHex, isNot(b.deviceIdHex));
      expect(formatFingerprint(a.fingerprint).split(' '), hasLength(16));
      final again = await stranger('alice');
      expect(again.deviceIdHex, a.deviceIdHex);
      expect(a.toString().contains(hexEncode(a.edSeed)), isFalse);
    });

    test('an announcement cannot bind someone else\'s key', () async {
      await pair();
      final mallory = await stranger('mallory');
      final env = await forgeEnvelope(
        mesh.crypto,
        mallory,
        type: MessageType.peerAnnouncement,
        maxHops: 4,
        payload: (await mesh['A'].identity.card(mesh.crypto, 'A')).encode(),
        createdAt: mesh.now,
      );
      mesh['B'].transport.injectPayload('A', frameOf(env, hop: 1));
      await mesh.settle();
      expect(rejected('B', Reject.malformed), 1);
      expect(await mesh['B'].store.peer(mallory.deviceIdHex), isNull);
    });
  });

  test('delivery acknowledgement from a third party is ignored', () async {
    await mesh.add('A');
    await mesh.add('B');
    await mesh.add('C', start: false);
    await mesh.introduce('A', 'C');
    mesh.link('A', 'B');
    await mesh.settle();
    final id = await mesh['A'].engine.sendDirectMessage(mesh['C'].id, 'for C');
    await mesh.settle();

    // B (a relay) claims the message was delivered.
    final fake = await forgeEnvelope(
      mesh.crypto,
      mesh['B'].identity,
      type: MessageType.deliveryAck,
      recipientId: mesh['A'].identity.deviceId,
      payload: AckPayload([hexDecode(id)]).encode(),
      createdAt: mesh.now,
    );
    mesh['A'].transport.injectPayload('B', frameOf(fake));
    await mesh.settle();
    expect((await mesh['A'].message(id))!.state, DeliveryState.forwarded.index);
    expect(await mesh['A'].holdsBody(id), isTrue, reason: 'still being relayed');
  });
}
