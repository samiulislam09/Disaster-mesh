import 'package:disaster_mesh/database/app_database.dart';
import 'package:disaster_mesh/mesh/models/mesh_config.dart';
import 'package:disaster_mesh/mesh/repositories/mesh_store.dart';
import 'package:disaster_mesh/mesh/routing/mesh_engine.dart';
import 'package:disaster_mesh/mesh/transport/simulated_transport.dart';
import 'package:disaster_mesh/security/crypto_suite.dart';
import 'package:disaster_mesh/security/identity.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Fast timings for tests; protocol limits stay at their defaults unless a
/// test overrides them.
const MeshConfig testConfig = MeshConfig(
  offerDelay: Duration(milliseconds: 5),
  syncResponseTimeout: Duration(seconds: 5),
  maintenanceInterval: Duration(hours: 1),
);

class TestNode {
  TestNode(this.name, this.identity, this.db, this.transport, this.engine);

  final String name;
  final LocalIdentity identity;
  final AppDatabase db;
  final SimulatedTransport transport;
  MeshEngine engine;

  MeshStore get store => engine.store;
  String get id => identity.deviceIdHex;

  Future<List<ChatMessage>> messages([String? conversationId]) {
    final q = db.select(db.chatMessages);
    if (conversationId != null) q.where((t) => t.conversationId.equals(conversationId));
    q.orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return q.get();
  }

  Future<ChatMessage?> message(String id) => store.chatMessage(id);

  Future<bool> holdsBody(String id) async => (await store.inventory(id))?.envelope != null;

  Future<bool> hasSeen(String id) => store.hasSeen(id);
}

/// A small in-memory mesh: real engines, real crypto, real SQLite (in
/// memory), connected by [SimulatedMedium] instead of radios.
class TestMesh {
  final SimulatedMedium medium = SimulatedMedium();
  final CryptoSuite crypto = CryptoSuite();
  final Map<String, TestNode> nodes = {};
  int now = 1750000000000;
  int _activity = 0;

  /// Observes every payload handed to the medium.
  void Function(String from, String to, Uint8List payload)? tap;

  TestMesh() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    medium.onPayload = (from, to, payload) {
      _activity++;
      tap?.call(from, to, payload);
    };
  }

  static Uint8List seed(String label, int salt) {
    final out = Uint8List(32);
    final bytes = label.codeUnits;
    for (var i = 0; i < 32; i++) {
      out[i] = (bytes[i % bytes.length] * 31 + i * 7 + salt * 13) & 0xff;
    }
    return out;
  }

  Future<TestNode> add(
    String name, {
    MeshConfig config = testConfig,
    int clockOffsetMs = 0,
    bool start = true,
    AppDatabase? database,
    Uint8List? edSeed,
    Uint8List? xSeed,
  }) async {
    final identity = await LocalIdentity.fromSeeds(
      crypto,
      edSeed: edSeed ?? seed(name, 1),
      xSeed: xSeed ?? seed(name, 2),
    );
    final db = database ?? AppDatabase(NativeDatabase.memory());
    final transport = medium.join(name);
    final engine = MeshEngine(
      crypto: crypto,
      identity: identity,
      transport: transport,
      store: MeshStore(db),
      displayName: () => name,
      config: config,
      clock: () => now + clockOffsetMs,
    );
    final node = TestNode(name, identity, db, transport, engine);
    nodes[name] = node;
    if (start) await engine.start();
    return node;
  }

  TestNode operator [](String name) => nodes[name]!;

  void link(String a, String b) => medium.link(a, b);
  void unlink(String a, String b) => medium.unlink(a, b);

  /// As scanning each other's contact QR codes would.
  Future<void> introduce(String a, String b) async {
    for (final (from, to) in [(a, b), (b, a)]) {
      final other = nodes[to]!;
      await nodes[from]!.db
          .into(nodes[from]!.db.contacts)
          .insert(
            ContactsCompanion.insert(
              deviceId: other.id,
              edPublic: other.identity.edPublic,
              xPublic: other.identity.xPublic,
              displayName: other.name,
              verified: const Value(true),
              addedAt: now,
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }

  /// Waits until no payload has moved for a few consecutive intervals.
  Future<void> settle({int quietRounds = 4}) async {
    var quiet = 0;
    var last = -1;
    while (quiet < quietRounds) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      if (_activity == last) {
        quiet++;
      } else {
        quiet = 0;
        last = _activity;
      }
    }
  }

  void advance(Duration d) => now += d.inMilliseconds;

  Future<void> maintain() async {
    for (final n in nodes.values) {
      await n.engine.runMaintenance();
    }
    await settle();
  }

  Future<void> dispose() async {
    for (final n in nodes.values) {
      await n.engine.dispose();
      await n.transport.dispose();
      await n.db.close();
    }
  }
}
