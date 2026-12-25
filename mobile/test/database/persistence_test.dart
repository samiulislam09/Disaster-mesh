import 'dart:io';

import 'package:disaster_mesh/database/app_database.dart';
import 'package:disaster_mesh/mesh/models/delivery_state.dart';
import 'package:disaster_mesh/mesh/models/mesh_config.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/repositories/mesh_store.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_mesh.dart';

void main() {
  late Directory dir;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = Directory.systemTemp.createTempSync('dmesh_test');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AppDatabase open(String name) => AppDatabase(NativeDatabase(File('${dir.path}/$name.sqlite')));

  test('messages and relay store survive an application restart', () async {
    var mesh = TestMesh();
    await mesh.add('A', database: open('a'));
    await mesh.add('B', database: open('b'));
    await mesh.add('C');
    await mesh.introduce('A', 'C');
    mesh.link('A', 'B');
    await mesh.settle();
    final id = await mesh['A'].engine.sendDirectMessage(mesh['C'].id, 'survives restart');
    await mesh.settle();
    expect(await mesh['B'].holdsBody(id), isTrue);
    final idA = mesh['A'].id;
    final connectedBefore = await (mesh['B'].db.select(mesh['B'].db.peers)
          ..where((t) => t.connected.equals(true)))
        .get();
    expect(connectedBefore, hasLength(1));
    await mesh.dispose();

    // Everything is rebuilt from disk: same identity seeds, same files.
    mesh = TestMesh();
    addTearDown(mesh.dispose);
    await mesh.add('A', database: open('a'));
    await mesh.add('B', database: open('b'));
    await mesh.add('C');
    expect(mesh['A'].id, idA, reason: 'identity is stable');
    final sent = (await mesh['A'].message(id))!;
    expect(sent.body, 'survives restart');
    expect(sent.state, DeliveryState.forwarded.index);
    expect(await mesh['B'].holdsBody(id), isTrue);
    final stale = await (mesh['B'].db.select(mesh['B'].db.peers)
          ..where((t) => t.connected.equals(true)))
        .get();
    expect(stale, isEmpty, reason: 'no link is assumed to survive a restart');

    // The restarted relay completes the delivery.
    mesh.link('B', 'C');
    await mesh.settle();
    expect((await mesh['C'].messages()).single.body, 'survives restart');
    mesh.link('A', 'B');
    await mesh.settle();
    expect((await mesh['A'].message(id))!.state, DeliveryState.delivered.index);
    // Re-synchronising after the restart transferred nothing twice.
    expect(mesh['C'].engine.snapshot.stats.duplicates, 0);
  });

  test('the same message id cannot be stored twice', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = MeshStore(db);
    MessageInventoryCompanion row() => MessageInventoryCompanion.insert(
          id: 'aa' * 16,
          type: MessageType.publicBroadcast.code,
          priority: 1,
          senderId: 'bb' * 16,
          recipientId: '00' * 16,
          createdAt: 1000,
          expiresAt: 2000,
          localExpiry: 2000,
          purgeAt: 3000,
          receivedAt: 1000,
          ageAtReceipt: 0,
          hopCount: 0,
          maxHops: 10,
          isOwn: false,
          forMe: false,
          size: 0,
        );
    await store.insertInventory(row());
    await expectLater(store.insertInventory(row()), throwsA(isA<SqliteException>()));
    expect(await db.select(db.messageInventory).get(), hasLength(1));

    ChatMessagesCompanion chat() => ChatMessagesCompanion.insert(
          id: 'aa' * 16,
          conversationId: 'public',
          senderId: 'bb' * 16,
          outgoing: false,
          body: 'once',
          state: DeliveryState.delivered.index,
          createdAt: 1000,
          expiresAt: 2000,
          receivedAt: 1000,
        );
    await store.insertChatMessage(chat(), countUnread: true);
    await store.insertChatMessage(chat(), countUnread: true);
    expect(await db.select(db.chatMessages).get(), hasLength(1));
    expect((await db.select(db.conversations).getSingle()).unreadCount, 1);
  });

  test('a failed transaction leaves no partial message behind', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = MeshStore(db);
    await expectLater(
      store.transaction(() async {
        await store.logEvent('inside', 1);
        await db.into(db.appSettings).insert(AppSettingsCompanion.insert(key: 'k', value: 'v'));
        throw StateError('crash before commit');
      }),
      throwsStateError,
    );
    expect(await db.select(db.networkEvents).get(), isEmpty);
    expect(await db.select(db.appSettings).get(), isEmpty);
  });

  test('migration from schema version 1 keeps data and adds the new structures', () async {
    final file = File('${dir.path}/migrate.sqlite');
    // Build a genuine version-1 file: the current schema minus what
    // version 2 introduced.
    final v2 = AppDatabase(NativeDatabase(file));
    await v2.into(v2.contacts).insert(
          ContactsCompanion.insert(
            deviceId: 'cc' * 16,
            edPublic: Uint8List(32),
            xPublic: Uint8List(32),
            displayName: 'Karim',
            verified: const Value(true),
            addedAt: 42,
          ),
        );
    await v2.customStatement('DROP INDEX responses_emergency');
    await v2.customStatement('DROP TABLE emergency_responses');
    await v2.customStatement('ALTER TABLE contacts DROP COLUMN muted');
    await v2.customStatement('PRAGMA user_version = 1');
    await v2.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final contact = await db.select(db.contacts).getSingle();
    expect(contact.displayName, 'Karim');
    expect(contact.verified, isTrue);
    expect(contact.muted, isFalse, reason: 'new column takes its default');
    await db.into(db.emergencyResponses).insert(
          EmergencyResponsesCompanion.insert(
            id: 'r1',
            emergencyId: 'e1',
            responderId: 'p1',
            status: 2,
            note: '',
            at: 1,
          ),
        );
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, AppDatabase.currentSchemaVersion);
    final indexes = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .map((r) => r.read<String>('name'))
        .get();
    expect(indexes, contains('responses_emergency'));
    expect(indexes, containsAll(['inventory_relay', 'messages_conversation', 'forwarding_peer']));
  });

  test('expired data is cleaned up and retention stays bounded', () async {
    final mesh = TestMesh();
    addTearDown(mesh.dispose);
    final config = testConfig.copyWith(maxPerAuthor: 200);
    await mesh.add('A', config: config);
    await mesh.add('B', config: config);
    mesh.link('A', 'B');
    await mesh.settle();

    final shortLived = await mesh['A']
        .engine
        .sendPublicBroadcast('gone soon', ttl: const Duration(minutes: 1));
    final sos = await mesh['A']
        .engine
        .sendSos(category: SosCategory.shelterNeeded, ttl: const Duration(minutes: 30));
    await mesh['A']
        .engine
        .sendSafetyStatus(status: SafetyState.safe, ttl: const Duration(minutes: 30));
    await mesh.settle();
    expect(await mesh['B'].store.safetyStatus(mesh['A'].id), isNotNull);
    for (var i = 0; i < 40; i++) {
      await mesh['B'].store.logEvent('noise', mesh.now + i);
    }

    mesh.advance(const Duration(minutes: 2));
    final swept = await mesh['B'].store.sweep(
      mesh.now,
      const MeshConfig(maxNetworkEvents: 10),
    );
    expect(swept.bodies, greaterThanOrEqualTo(1));
    expect(await mesh['B'].holdsBody(shortLived), isFalse);
    expect(await mesh['B'].hasSeen(shortLived), isTrue);
    expect(await mesh['B'].db.select(mesh['B'].db.networkEvents).get(), hasLength(10));
    expect((await mesh['B'].store.emergency(sos))!.status, SosStatus.active.code);

    mesh.advance(const Duration(minutes: 40));
    await mesh['B'].store.sweep(mesh.now, mesh['B'].engine.config);
    expect((await mesh['B'].store.emergency(sos))!.status, SosStatus.expired.code);
    expect(await mesh['B'].store.safetyStatus(mesh['A'].id), isNull);

    mesh.advance(const Duration(hours: 13));
    final later = await mesh['B'].store.sweep(mesh.now, mesh['B'].engine.config);
    expect(later.tombstones, greaterThanOrEqualTo(3));
    expect(await mesh['B'].hasSeen(shortLived), isFalse);
    final orphans = await mesh['B'].db.customSelect(
      'SELECT COUNT(*) AS c FROM forwarding_history '
      'WHERE message_id NOT IN (SELECT id FROM message_inventory)',
    ).getSingle();
    expect(orphans.read<int>('c'), 0);
  });
}
