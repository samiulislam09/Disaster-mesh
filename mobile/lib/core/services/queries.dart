import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../mesh/models/delivery_state.dart';
import '../../mesh/protocol/constants.dart';
import 'providers.dart';

/// Reactive read models for the UI. Every value comes from the local
/// database; nothing here is sample data.

final conversationsProvider = StreamProvider.autoDispose<List<Conversation>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.conversations,
  )..orderBy([(t) => OrderingTerm.desc(t.lastMessageAt)])).watch();
});

final chatMessagesProvider = StreamProvider.autoDispose.family<List<ChatMessage>, String>((
  ref,
  conversationId,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.chatMessages)
        ..where((t) => t.conversationId.equals(conversationId))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt), (t) => OrderingTerm.desc(t.receivedAt)])
        ..limit(500))
      .watch();
});

final contactsProvider = StreamProvider.autoDispose<List<Contact>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.contacts)..orderBy([(t) => OrderingTerm.asc(t.displayName)])).watch();
});

final peersProvider = StreamProvider.autoDispose<List<Peer>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.peers)..orderBy([(t) => OrderingTerm.desc(t.lastSeen)])).watch();
});

/// Names and trust for every identity this device knows.
class PeerDirectory {
  const PeerDirectory(this.contacts, this.peers);

  final Map<String, Contact> contacts;
  final Map<String, Peer> peers;

  /// Contact names win over names a device reports about itself.
  String? nameOf(String deviceId) {
    final c = contacts[deviceId]?.displayName;
    if (c != null && c.isNotEmpty) return c;
    final p = peers[deviceId]?.displayName;
    return p != null && p.isNotEmpty ? p : null;
  }

  bool isVerified(String deviceId) => contacts[deviceId]?.verified ?? false;
  bool isBlocked(String deviceId) => contacts[deviceId]?.blocked ?? false;
  bool isMuted(String deviceId) => contacts[deviceId]?.muted ?? false;
  bool canEncryptTo(String deviceId) =>
      contacts.containsKey(deviceId) || peers[deviceId]?.xPublic != null;
}

final directoryProvider = Provider.autoDispose<PeerDirectory>((ref) {
  final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
  final peers = ref.watch(peersProvider).value ?? const <Peer>[];
  return PeerDirectory(
    {for (final c in contacts) c.deviceId: c},
    {for (final p in peers) p.deviceId: p},
  );
});

final emergenciesProvider = StreamProvider.autoDispose<List<EmergencyAlert>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.emergencyAlerts)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
});

bool isActiveEmergency(EmergencyAlert alert) => !SosStatus.fromCode(alert.status)!.isTerminal;

final emergencyProvider = StreamProvider.autoDispose.family<EmergencyAlert?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.emergencyAlerts)..where((t) => t.id.equals(id))).watchSingleOrNull();
});

final emergencyResponsesProvider = StreamProvider.autoDispose
    .family<List<EmergencyResponse>, String>((ref, id) {
      final db = ref.watch(databaseProvider);
      return (db.select(db.emergencyResponses)
            ..where((t) => t.emergencyId.equals(id))
            ..orderBy([(t) => OrderingTerm.desc(t.at)]))
          .watch();
    });

final safetyStatusesProvider = StreamProvider.autoDispose<List<SafetyStatusRow>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.safetyStatuses)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
});

final networkEventsProvider = StreamProvider.autoDispose<List<NetworkEvent>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.networkEvents)
        ..orderBy([(t) => OrderingTerm.desc(t.id)])
        ..limit(200))
      .watch();
});

class NetworkCounts {
  const NetworkCounts({
    required this.queued,
    required this.forwardedOwn,
    required this.delivered,
    required this.expired,
    required this.forwardOperations,
    required this.relayMessages,
    required this.relayBytes,
    required this.inventoryIds,
  });

  /// Own private messages not yet handed to any peer.
  final int queued;

  /// Own private messages handed to a peer but not acknowledged.
  final int forwardedOwn;
  final int delivered;
  final int expired;

  /// Transfers to peers confirmed by the transport, all messages.
  final int forwardOperations;
  final int relayMessages;
  final int relayBytes;
  final int inventoryIds;

  int get pending => queued + forwardedOwn;
}

final networkCountsProvider = StreamProvider.autoDispose<NetworkCounts>((ref) {
  final db = ref.watch(databaseProvider);
  int s(DeliveryState state) => state.index;
  return db
      .customSelect(
        'SELECT '
        "(SELECT COUNT(*) FROM messages WHERE outgoing = 1 AND conversation_id != 'public' "
        'AND state IN (${s(DeliveryState.created)}, ${s(DeliveryState.queued)})) AS queued, '
        "(SELECT COUNT(*) FROM messages WHERE outgoing = 1 AND conversation_id != 'public' "
        'AND state = ${s(DeliveryState.forwarded)}) AS forwarded_own, '
        '(SELECT COUNT(*) FROM messages WHERE outgoing = 1 '
        'AND state IN (${s(DeliveryState.delivered)}, ${s(DeliveryState.read)})) AS delivered, '
        '(SELECT COUNT(*) FROM messages WHERE outgoing = 1 '
        'AND state = ${s(DeliveryState.expired)}) AS expired, '
        '(SELECT COUNT(*) FROM forwarding_history WHERE direction = '
        '${ForwardDirection.sentTo}) AS forward_ops, '
        '(SELECT COUNT(*) FROM message_inventory WHERE envelope IS NOT NULL) AS relay_messages, '
        '(SELECT COALESCE(SUM(size), 0) FROM message_inventory WHERE envelope IS NOT NULL) '
        'AS relay_bytes, '
        '(SELECT COUNT(*) FROM message_inventory) AS inventory_ids',
        readsFrom: {db.chatMessages, db.forwardingHistory, db.messageInventory},
      )
      .watchSingle()
      .map(
        (row) => NetworkCounts(
          queued: row.read<int>('queued'),
          forwardedOwn: row.read<int>('forwarded_own'),
          delivered: row.read<int>('delivered'),
          expired: row.read<int>('expired'),
          forwardOperations: row.read<int>('forward_ops'),
          relayMessages: row.read<int>('relay_messages'),
          relayBytes: row.read<int>('relay_bytes'),
          inventoryIds: row.read<int>('inventory_ids'),
        ),
      );
});
