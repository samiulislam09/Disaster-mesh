import 'package:disaster_mesh/mesh/models/delivery_state.dart';
import 'package:disaster_mesh/mesh/models/mesh_config.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/protocol/frames.dart';
import 'package:disaster_mesh/mesh/protocol/envelope.dart';
import 'package:disaster_mesh/mesh/routing/mesh_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_mesh.dart';

void main() {
  late TestMesh mesh;

  setUp(() => mesh = TestMesh());
  tearDown(() => mesh.dispose());

  Future<void> chain(List<String> names, {MeshConfig config = testConfig}) async {
    for (final n in names) {
      await mesh.add(n, config: config);
    }
    for (var i = 0; i + 1 < names.length; i++) {
      mesh.link(names[i], names[i + 1]);
    }
    await mesh.settle();
  }

  test('direct delivery with authenticated acknowledgement', () async {
    await chain(['A', 'B']);
    final id = await mesh['A'].engine.sendDirectMessage(mesh['B'].id, 'hello B');
    expect((await mesh['A'].message(id))!.state, DeliveryState.queued.index);
    await mesh.settle();

    expect((await mesh['B'].messages(mesh['A'].id)).single.body, 'hello B');
    final sent = (await mesh['A'].message(id))!;
    expect(sent.state, DeliveryState.delivered.index);
    final ack = await mesh['A'].db.select(mesh['A'].db.deliveryAcks).getSingle();
    expect(ack.messageId, id);
    expect(ack.fromId, mesh['B'].id);
  });

  test('multi-hop: A reaches D through B and C without a direct link', () async {
    await chain(['A', 'B', 'C', 'D']);
    expect(mesh.medium.linked('A', 'D'), isFalse);
    // D's identity card reached A through relayed announcements.
    final known = await mesh['A'].store.peer(mesh['D'].id);
    expect(known, isNotNull);
    expect(known!.hopDistance, 3);
    expect(known.connected, isFalse);

    final id = await mesh['A'].engine.sendDirectMessage(mesh['D'].id, 'over three hops');
    await mesh.settle();

    final atD = (await mesh['D'].messages(mesh['A'].id)).single;
    expect(atD.body, 'over three hops');
    expect(atD.hopCount, 2, reason: 'two relays forwarded before D received it');
    expect((await mesh['A'].message(id))!.state, DeliveryState.delivered.index);
    // Relays saw the message but have no readable copy of it.
    for (final relay in ['B', 'C']) {
      expect(await mesh[relay].hasSeen(id), isTrue);
      expect(await mesh[relay].messages(), isEmpty);
    }
  });

  test('transport confirmation alone is FORWARDED, never DELIVERED', () async {
    await chain(['A', 'B']);
    await mesh.add('C', start: false);
    await mesh.introduce('A', 'C');
    final id = await mesh['A'].engine.sendDirectMessage(mesh['C'].id, 'are you there');
    await mesh.settle();
    expect(await mesh['B'].holdsBody(id), isTrue);
    expect((await mesh['A'].message(id))!.state, DeliveryState.forwarded.index);
  });

  test('ring topology: every node processes a broadcast exactly once', () async {
    final names = [for (var i = 0; i < 6; i++) 'N$i'];
    for (final n in names) {
      await mesh.add(n);
    }
    for (var i = 0; i < names.length; i++) {
      mesh.link(names[i], names[(i + 1) % names.length]);
    }
    await mesh.settle();

    var envelopeFrames = 0;
    mesh.medium.onPayload = (from, to, payload) {
      if (payload.isNotEmpty && payload[0] == FrameType.envelope.code) {
        final frame = Frame.decode(payload) as EnvelopeFrame;
        final env = Envelope.decode(mesh.crypto, frame.envelope);
        if (env.type == MessageType.publicBroadcast) envelopeFrames++;
      }
    };
    await mesh['N0'].engine.sendPublicBroadcast('water at the school');
    await Future<void>.delayed(const Duration(milliseconds: 600));

    for (final n in names.skip(1)) {
      final got = await mesh[n].messages('public');
      expect(got.map((m) => m.body), ['water at the school'], reason: n);
    }
    // Inventory exchange means a message crosses each link at most once in
    // each direction, and usually exactly once per receiving node.
    expect(envelopeFrames, lessThanOrEqualTo(names.length * 2));
    expect(envelopeFrames, greaterThanOrEqualTo(names.length - 1));
  });

  test('hop limit stops propagation', () async {
    await chain(['A', 'B', 'C', 'D', 'E']);
    await mesh['A'].engine.sendPublicBroadcast('two relays only', maxHops: 2);
    await mesh.settle();

    expect(await mesh['B'].messages('public'), hasLength(1));
    expect(await mesh['C'].messages('public'), hasLength(1));
    expect(await mesh['D'].messages('public'), hasLength(1));
    expect(await mesh['E'].messages('public'), isEmpty, reason: 'would need a third relay');
  });

  test('a frame claiming more hops than allowed is rejected', () async {
    await chain(['A', 'B']);
    final id = await mesh['A'].engine.sendPublicBroadcast('limited', maxHops: 1);
    await mesh.settle();
    final row = (await mesh['A'].store.inventory(id))!;

    await mesh.add('C');
    mesh.link('B', 'C');
    await mesh.settle();
    expect(await mesh['C'].messages('public'), hasLength(1));

    await mesh.add('D');
    mesh.link('C', 'D');
    await mesh.settle();
    expect(await mesh['D'].messages('public'), isEmpty);

    // Forged routing metadata beyond the signed limit is refused.
    mesh.link('D', 'C');
    mesh['D'].transport.injectPayload(
      'C',
      EnvelopeFrame(hopCount: 2, ageSeconds: 0, envelope: row.envelope!).encode(),
    );
    await mesh.settle();
    expect(await mesh['D'].messages('public'), isEmpty);
    expect(mesh['D'].engine.snapshot.stats.rejected.keys.map((r) => r.name), contains('hopLimit'));
  });

  test('message expires while the recipient is unreachable', () async {
    await chain(['A', 'B']);
    await mesh.add('C');
    await mesh.introduce('A', 'C');
    final id = await mesh['A']
        .engine
        .sendDirectMessage(mesh['C'].id, 'short lived', ttl: const Duration(minutes: 5));
    await mesh.settle();
    expect(await mesh['B'].holdsBody(id), isTrue);

    mesh.advance(const Duration(minutes: 6));
    await mesh.maintain();
    expect(await mesh['B'].holdsBody(id), isFalse, reason: 'relay dropped the expired body');
    expect(await mesh['B'].hasSeen(id), isTrue, reason: 'tombstone remains');
    expect((await mesh['A'].message(id))!.state, DeliveryState.expired.index);

    mesh.link('B', 'C');
    await mesh.settle();
    expect(await mesh['C'].messages(), isEmpty);
  });

  test('relative age expires a message even when clocks disagree', () async {
    await mesh.add('A');
    // B's clock is two hours behind; by absolute time the message would
    // still look fresh to it after the lifetime has passed.
    await mesh.add('B', clockOffsetMs: -const Duration(hours: 2).inMilliseconds);
    await mesh.add('C', clockOffsetMs: -const Duration(hours: 2).inMilliseconds);
    final id = await mesh['A']
        .engine
        .sendPublicBroadcast('ten minutes', ttl: const Duration(minutes: 10));
    mesh.advance(const Duration(minutes: 4));
    mesh.link('A', 'B');
    await mesh.settle();
    expect(await mesh['B'].messages('public'), hasLength(1));
    expect((await mesh['B'].store.inventory(id))!.ageAtReceipt, 240);

    mesh.advance(const Duration(minutes: 7));
    mesh.link('B', 'C');
    await mesh.settle();
    expect(await mesh['C'].messages('public'), isEmpty);
    final events = await mesh['B'].db.select(mesh['B'].db.networkEvents).get();
    expect(events.map((e) => e.kind), contains('clock_mismatch'));
  });

  test('skewed clocks within tolerance still communicate', () async {
    await mesh.add('A', clockOffsetMs: const Duration(hours: 3).inMilliseconds);
    await mesh.add('B', clockOffsetMs: -const Duration(hours: 3).inMilliseconds);
    mesh.link('A', 'B');
    await mesh.settle();
    final id = await mesh['A'].engine.sendDirectMessage(mesh['B'].id, 'my clock is wrong');
    await mesh.settle();
    expect(await mesh['B'].messages(), hasLength(1));
    expect((await mesh['A'].message(id))!.state, DeliveryState.delivered.index);
  });

  test('disconnected recipient receives after reconnection', () async {
    await chain(['A', 'B']);
    mesh.unlink('A', 'B');
    await mesh.settle();
    final id = await mesh['A'].engine.sendDirectMessage(mesh['B'].id, 'when you are back');
    await mesh.settle();
    expect((await mesh['A'].message(id))!.state, DeliveryState.queued.index);
    expect(await mesh['B'].messages(), isEmpty);

    mesh.link('A', 'B');
    await mesh.settle();
    expect((await mesh['B'].messages()).single.body, 'when you are back');
    expect((await mesh['A'].message(id))!.state, DeliveryState.delivered.index);
  });

  test('store-and-forward: relay carries the message after the sender left', () async {
    await mesh.add('A');
    await mesh.add('B');
    await mesh.add('C');
    await mesh.introduce('A', 'C');
    mesh.link('A', 'B');
    await mesh.settle();
    final id = await mesh['A'].engine.sendDirectMessage(mesh['C'].id, 'carried by B');
    await mesh.settle();

    mesh['A'].transport.fail();
    await mesh.settle();
    expect(await mesh['B'].holdsBody(id), isTrue);

    mesh.advance(const Duration(minutes: 30));
    mesh.link('B', 'C');
    await mesh.settle();
    expect((await mesh['C'].messages(mesh['A'].id)).single.body, 'carried by B');
    // The acknowledgement travels back the same way once A returns.
    expect(await mesh['B'].holdsBody(id), isFalse, reason: 'ack purged the relay copy');
    mesh['A'].transport.recover();
    mesh.unlink('B', 'C');
    mesh.link('A', 'B');
    await mesh.settle();
    expect((await mesh['A'].message(id))!.state, DeliveryState.delivered.index);
  });

  test('partition recovery merges both sides', () async {
    await chain(['A', 'B']);
    await mesh.add('C');
    await mesh.add('D');
    mesh.link('C', 'D');
    await mesh.settle();

    await mesh['A'].engine.sendPublicBroadcast('from the west');
    await mesh['D'].engine.sendPublicBroadcast('from the east');
    await mesh.settle();
    expect(await mesh['B'].messages('public'), hasLength(1));
    expect(await mesh['C'].messages('public'), hasLength(1));

    mesh.link('B', 'C');
    await mesh.settle();
    for (final n in ['A', 'B', 'C', 'D']) {
      final bodies = (await mesh[n].messages('public')).map((m) => m.body).toSet();
      expect(bodies, {'from the west', 'from the east'}, reason: n);
    }
  });

  test('emergency messages are transferred before queued normal traffic', () async {
    await mesh.add('A');
    await mesh.add('B');
    for (var i = 0; i < 12; i++) {
      await mesh['A'].engine.sendPublicBroadcast('routine $i');
    }
    final sos = await mesh['A'].engine.sendSos(category: SosCategory.medical, description: 'help');

    final order = <String>[];
    mesh.medium.onPayload = (from, to, payload) {
      if (from == 'A' && payload[0] == FrameType.envelope.code) {
        final frame = Frame.decode(payload) as EnvelopeFrame;
        final env = Envelope.decode(mesh.crypto, frame.envelope);
        if (!env.type.isLinkScoped) order.add(env.type == MessageType.sosAlert ? 'SOS' : 'other');
      }
    };
    mesh.link('A', 'B');
    await Future<void>.delayed(const Duration(milliseconds: 800));

    expect(order.first, 'SOS', reason: 'created last, sent first');
    expect(order.where((o) => o == 'other').length, greaterThanOrEqualTo(12));
    expect((await mesh['B'].store.emergency(sos))!.status, SosStatus.active.code);
  });

  test('bounded relay store evicts low priority first and keeps emergencies', () async {
    final small = testConfig.copyWith(maxRelayMessages: 10);
    await mesh.add('A', config: testConfig.copyWith(maxPerAuthor: 100));
    await mesh.add('B', config: small.copyWith(maxPerAuthor: 100));
    mesh.link('A', 'B');
    await mesh.settle();

    final sos = await mesh['A'].engine.sendSos(category: SosCategory.fire);
    await mesh.settle();
    final ids = <String>[];
    for (var i = 0; i < 20; i++) {
      ids.add(await mesh['A'].engine.sendPublicBroadcast('bulk $i'));
      mesh.advance(const Duration(seconds: 1));
    }
    await mesh.settle();

    final (count, _) = await mesh['B'].store.relayUsage();
    expect(count, lessThanOrEqualTo(10));
    expect(await mesh['B'].holdsBody(sos), isTrue, reason: 'emergency survives eviction');
    expect(await mesh['B'].holdsBody(ids.first), isFalse, reason: 'oldest normal message evicted');
    expect(await mesh['B'].holdsBody(ids.last), isTrue);
    // Evicted messages were still delivered locally and stay deduplicated.
    expect(await mesh['B'].messages('public'), hasLength(20));
    expect(await mesh['B'].hasSeen(ids.first), isTrue);
  });

  test('interrupted synchronisation is retried without duplicates', () async {
    await mesh.add('A', config: testConfig.copyWith(maxPerAuthor: 100));
    await mesh.add('B');
    for (var i = 0; i < 30; i++) {
      await mesh['A'].engine.sendPublicBroadcast('item $i');
    }
    var transferred = 0;
    mesh.medium.onPayload = (from, to, payload) {
      if (from == 'A' && payload[0] == FrameType.envelope.code) {
        final frame = Frame.decode(payload) as EnvelopeFrame;
        if (!Envelope.decode(mesh.crypto, frame.envelope).type.isLinkScoped) {
          transferred++;
          if (transferred == 10) mesh.unlink('A', 'B');
        }
      }
    };
    mesh.link('A', 'B');
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final partial = (await mesh['B'].messages('public')).length;
    expect(partial, lessThan(30));
    expect(partial, greaterThan(0));

    mesh.medium.onPayload = null;
    mesh.link('A', 'B');
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final all = await mesh['B'].messages('public');
    expect(all, hasLength(30));
    expect(all.map((m) => m.id).toSet(), hasLength(30));
    expect(mesh['B'].engine.snapshot.stats.duplicates, 0, reason: 'nothing was sent twice');
  });

  test('lost payloads are offered again on the next round', () async {
    await chain(['A', 'B']);
    var dropped = false;
    mesh.medium.dropPayload = (from, to, payload) {
      if (dropped || from != 'A' || payload[0] != FrameType.envelope.code) return false;
      final frame = Frame.decode(payload) as EnvelopeFrame;
      if (Envelope.decode(mesh.crypto, frame.envelope).type != MessageType.publicBroadcast) {
        return false;
      }
      dropped = true;
      return true;
    };
    await mesh['A'].engine.sendPublicBroadcast('second try');
    await mesh.settle();
    expect(dropped, isTrue);
    await mesh.maintain();
    expect(await mesh['B'].messages('public'), hasLength(1));
  });

  test('read acknowledgement moves the message to READ', () async {
    await chain(['A', 'B']);
    final id = await mesh['A'].engine.sendDirectMessage(mesh['B'].id, 'seen?');
    await mesh.settle();
    await mesh['B'].engine.markConversationRead(mesh['A'].id);
    await mesh.settle();
    final m = (await mesh['A'].message(id))!;
    expect(m.state, DeliveryState.read.index);
    expect(m.readAt, isNotNull);
  });

  test('sender-side SOS rate limit', () async {
    await mesh.add('A');
    for (var i = 0; i < 3; i++) {
      await mesh['A'].engine.sendSos(category: SosCategory.other);
    }
    expect(
      () => mesh['A'].engine.sendSos(category: SosCategory.other),
      throwsA(isA<MeshException>().having((e) => e.reason, 'reason', MeshFailure.rateLimited)),
    );
    mesh.advance(const Duration(minutes: 11));
    await mesh['A'].engine.sendSos(category: SosCategory.other);
  });

  test('unknown recipient key fails instead of sending plaintext', () async {
    await mesh.add('A');
    expect(
      () => mesh['A'].engine.sendDirectMessage('00' * 16, 'nobody'),
      throwsA(isA<MeshException>().having((e) => e.reason, 'reason', MeshFailure.unknownRecipientKey)),
    );
  });
}
