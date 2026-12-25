import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    IdentityMeta,
    Contacts,
    Peers,
    Conversations,
    ChatMessages,
    MessageInventory,
    ForwardingHistory,
    DeliveryAcks,
    EmergencyAlerts,
    EmergencyResponses,
    SafetyStatuses,
    NetworkEvents,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const int currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: assistance responses and per-contact mute.
            await m.createTable(emergencyResponses);
            await m.createIndex(responsesEmergency);
            await m.addColumn(contacts, contacts.muted);
          }
        },
        beforeOpen: (details) async {
          // WAL keeps the database consistent if the process is killed while
          // the mesh service is writing.
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
