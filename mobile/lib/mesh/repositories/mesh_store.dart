import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../models/delivery_state.dart';
import '../models/mesh_config.dart';
import '../protocol/constants.dart';

/// Persistence used by the mesh engine. All multi-row changes run in
/// transactions so a process kill never leaves a message half recorded.
class MeshStore {
  MeshStore(this.db);

  final AppDatabase db;

  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);

  // ---------------------------------------------------------------- inventory

  Future<bool> hasSeen(String id) async {
    final row =
        await (db.selectOnly(db.messageInventory)
              ..addColumns([db.messageInventory.id])
              ..where(db.messageInventory.id.equals(id)))
            .getSingleOrNull();
    return row != null;
  }

  /// The subset of [ids] that is not in the inventory.
  Future<List<String>> unseen(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final known = <String>{};
    for (var i = 0; i < ids.length; i += 200) {
      final chunk = ids.sublist(i, i + 200 > ids.length ? ids.length : i + 200);
      final rows =
          await (db.selectOnly(db.messageInventory)
                ..addColumns([db.messageInventory.id])
                ..where(db.messageInventory.id.isIn(chunk)))
              .get();
      known.addAll(rows.map((r) => r.read(db.messageInventory.id)!));
    }
    return [
      for (final id in ids)
        if (!known.contains(id)) id,
    ];
  }

  Future<void> insertInventory(MessageInventoryCompanion row) =>
      db.into(db.messageInventory).insert(row);

  Future<InventoryRow?> inventory(String id) =>
      (db.select(db.messageInventory)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<InventoryRow>> inventoryByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final out = <InventoryRow>[];
    for (var i = 0; i < ids.length; i += 200) {
      final chunk = ids.sublist(i, i + 200 > ids.length ? ids.length : i + 200);
      out.addAll(await (db.select(db.messageInventory)..where((t) => t.id.isIn(chunk))).get());
    }
    return out;
  }

  /// Messages worth offering to [peerId]: body present, not expired, hop
  /// budget left, not authored by the peer and not known to be held by it.
  Future<List<InventoryRow>> offerCandidates({
    required String peerId,
    required int nowMs,
    required int limit,
  }) {
    return db
        .customSelect(
          'SELECT i.* FROM message_inventory i '
          'WHERE i.envelope IS NOT NULL AND i.local_expiry > ?1 '
          'AND (i.is_own = 1 OR i.hop_count < i.max_hops) '
          'AND i.sender_id != ?2 '
          'AND NOT EXISTS (SELECT 1 FROM forwarding_history f '
          'WHERE f.message_id = i.id AND f.peer_id = ?2) '
          'ORDER BY i.priority DESC, i.created_at ASC, i.id ASC LIMIT ?3',
          variables: [
            Variable.withInt(nowMs),
            Variable.withString(peerId),
            Variable.withInt(limit),
          ],
          readsFrom: {db.messageInventory, db.forwardingHistory},
        )
        .map((row) => db.messageInventory.map(row.data))
        .get();
  }

  Future<void> recordPeerHolds(
    String peerId,
    Iterable<String> ids,
    int direction,
    int nowMs,
  ) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await db.batch((b) {
      b.insertAll(db.forwardingHistory, [
        for (final id in list)
          ForwardingHistoryCompanion.insert(
            messageId: id,
            peerId: peerId,
            direction: direction,
            at: nowMs,
          ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  Future<int> forwardedCount() async {
    final c = db.forwardingHistory.messageId.count();
    final row =
        await (db.selectOnly(db.forwardingHistory)
              ..addColumns([c])
              ..where(db.forwardingHistory.direction.equals(ForwardDirection.sentTo)))
            .getSingle();
    return row.read(c) ?? 0;
  }

  /// Removes the body but keeps the id for duplicate rejection.
  Future<void> dropBody(String id) =>
      (db.update(db.messageInventory)..where((t) => t.id.equals(id))).write(
        const MessageInventoryCompanion(envelope: Value(null), size: Value(0)),
      );

  Future<void> markAcked(String id) =>
      (db.update(db.messageInventory)..where((t) => t.id.equals(id))).write(
        const MessageInventoryCompanion(acked: Value(true), envelope: Value(null), size: Value(0)),
      );

  Future<(int count, int bytes)> relayUsage() async {
    final count = db.messageInventory.id.count();
    final bytes = db.messageInventory.size.sum();
    final row =
        await (db.selectOnly(db.messageInventory)
              ..addColumns([count, bytes])
              ..where(db.messageInventory.envelope.isNotNull()))
            .getSingle();
    return (row.read(count) ?? 0, row.read(bytes) ?? 0);
  }

  /// Frees room for a message of [incomingPriority] and [incomingSize]
  /// (specification §9). Returns false when nothing of equal or lower
  /// priority can be evicted, in which case the caller keeps only the id.
  Future<bool> makeRoom({
    required MeshConfig config,
    required int incomingPriority,
    required int incomingSize,
    required int nowMs,
  }) async {
    var (count, bytes) = await relayUsage();
    bool fits() => count < config.maxRelayMessages && bytes + incomingSize <= config.maxRelayBytes;
    if (fits()) return true;

    // 1. Expired bodies.
    final expired =
        await (db.update(db.messageInventory)
              ..where((t) => t.envelope.isNotNull() & t.localExpiry.isSmallerOrEqualValue(nowMs)))
            .write(const MessageInventoryCompanion(envelope: Value(null), size: Value(0)));
    if (expired > 0) {
      (count, bytes) = await relayUsage();
      if (fits()) return true;
    }

    // 2. Lowest priority first, oldest first; never this device's own
    //    messages, never anything of higher priority than the newcomer.
    while (!fits()) {
      final victims =
          await (db.select(db.messageInventory)
                ..where(
                  (t) =>
                      t.envelope.isNotNull() &
                      t.isOwn.equals(false) &
                      t.priority.isSmallerOrEqualValue(incomingPriority),
                )
                ..orderBy([
                  (t) => OrderingTerm.asc(t.priority),
                  (t) => OrderingTerm.asc(t.createdAt),
                ])
                ..limit(32))
              .get();
      if (victims.isEmpty) return false;
      for (final v in victims) {
        await dropBody(v.id);
        count -= 1;
        bytes -= v.size;
        if (fits()) return true;
      }
    }
    return true;
  }

  /// Held SOS_UPDATE / SOS_CANCEL envelopes from [senderId], used to apply
  /// updates that arrived before their SOS_ALERT.
  Future<List<InventoryRow>> heldSosUpdates(String senderId) =>
      (db.select(db.messageInventory)
            ..where(
              (t) =>
                  t.senderId.equals(senderId) &
                  t.envelope.isNotNull() &
                  t.type.isIn([MessageType.sosUpdate.code, MessageType.sosCancel.code]),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  /// Held DIRECT_MESSAGE bodies among [ids] addressed to [recipientId].
  Future<List<InventoryRow>> heldDirectMessages(List<String> ids, String recipientId) =>
      (db.select(db.messageInventory)..where(
            (t) =>
                t.id.isIn(ids) &
                t.recipientId.equals(recipientId) &
                t.type.equals(MessageType.directMessage.code),
          ))
          .get();

  // -------------------------------------------------------------- maintenance

  /// Expiry sweep. Returns the number of rows changed, by category.
  Future<({int bodies, int tombstones, int messages, int emergencies, int statuses})> sweep(
    int nowMs,
    MeshConfig config,
  ) {
    return db.transaction(() async {
      final bodies =
          await (db.update(db.messageInventory)
                ..where((t) => t.envelope.isNotNull() & t.localExpiry.isSmallerOrEqualValue(nowMs)))
              .write(const MessageInventoryCompanion(envelope: Value(null), size: Value(0)));

      final tombstones = await (db.delete(
        db.messageInventory,
      )..where((t) => t.purgeAt.isSmallerOrEqualValue(nowMs))).go();

      await db.customStatement(
        'DELETE FROM forwarding_history WHERE message_id NOT IN '
        '(SELECT id FROM message_inventory)',
      );

      // Undelivered outgoing private messages whose lifetime ended.
      final messages =
          await (db.update(db.chatMessages)..where(
                (t) =>
                    t.outgoing.equals(true) &
                    t.conversationId.isNotValue(publicConversationId) &
                    t.expiresAt.isSmallerOrEqualValue(nowMs) &
                    t.state.isIn([
                      DeliveryState.created.index,
                      DeliveryState.queued.index,
                      DeliveryState.forwarded.index,
                    ]),
              ))
              .write(ChatMessagesCompanion(state: Value(DeliveryState.expired.index)));

      final emergencies =
          await (db.update(db.emergencyAlerts)..where(
                (t) =>
                    t.localExpiry.isSmallerOrEqualValue(nowMs) &
                    t.status.isIn([
                      SosStatus.active.code,
                      SosStatus.assistanceOffered.code,
                      SosStatus.assistanceReported.code,
                    ]),
              ))
              .write(
                EmergencyAlertsCompanion(
                  status: Value(SosStatus.expired.code),
                  statusUpdatedAt: Value(nowMs),
                ),
              );

      final statuses = await (db.delete(
        db.safetyStatuses,
      )..where((t) => t.localExpiry.isSmallerOrEqualValue(nowMs))).go();

      // Bounded inventory: oldest tombstones go first.
      final idCount = db.messageInventory.id.count();
      final total =
          (await (db.selectOnly(
            db.messageInventory,
          )..addColumns([idCount])).getSingle()).read(idCount) ??
          0;
      if (total > config.maxInventoryIds) {
        await db.customStatement(
          'DELETE FROM message_inventory WHERE id IN (SELECT id FROM message_inventory '
          'WHERE envelope IS NULL ORDER BY received_at ASC LIMIT ?)',
          [total - config.maxInventoryIds],
        );
      }

      // Bounded diagnostics.
      await db.customStatement(
        'DELETE FROM network_events WHERE id <= '
        '(SELECT COALESCE(MAX(id), 0) FROM network_events) - ?',
        [config.maxNetworkEvents],
      );

      return (
        bodies: bodies,
        tombstones: tombstones,
        messages: messages,
        emergencies: emergencies,
        statuses: statuses,
      );
    });
  }

  // ------------------------------------------------------------------- events

  Future<void> logEvent(String kind, int nowMs, {String? peerId, String detail = ''}) => db
      .into(db.networkEvents)
      .insert(
        NetworkEventsCompanion.insert(
          at: nowMs,
          kind: kind,
          peerId: Value(peerId),
          detail: Value(detail),
        ),
      );

  // -------------------------------------------------------------------- peers

  Future<Peer?> peer(String deviceId) =>
      (db.select(db.peers)..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();

  Future<Contact?> contact(String deviceId) =>
      (db.select(db.contacts)..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();

  Future<bool> isBlocked(String deviceId) async => (await contact(deviceId))?.blocked ?? false;

  Future<bool> isMuted(String deviceId) async => (await contact(deviceId))?.muted ?? false;

  /// Key-agreement key for [deviceId] from contacts (preferred) or peers.
  Future<Uint8List?> xPublicFor(String deviceId) async {
    final c = await contact(deviceId);
    if (c != null) return c.xPublic;
    return (await peer(deviceId))?.xPublic;
  }

  /// Best known display name; contacts win over self-reported names.
  Future<String> nameFor(String deviceId, {String fallback = ''}) async {
    final c = await contact(deviceId);
    if (c != null && c.displayName.isNotEmpty) return c.displayName;
    final p = await peer(deviceId);
    if (p != null && p.displayName.isNotEmpty) return p.displayName;
    return fallback;
  }

  Future<void> upsertDirectPeer({
    required String deviceId,
    required Uint8List edPublic,
    required Uint8List xPublic,
    required String displayName,
    required String endpointId,
    required int protocolVersion,
    required int capabilities,
    required int clockOffsetMs,
    required int nowMs,
  }) => db
      .into(db.peers)
      .insert(
        PeersCompanion.insert(
          deviceId: deviceId,
          edPublic: edPublic,
          xPublic: Value(xPublic),
          displayName: displayName,
          endpointId: Value(endpointId),
          connected: const Value(true),
          authenticated: const Value(true),
          firstSeen: nowMs,
          lastSeen: nowMs,
          protocolVersion: Value(protocolVersion),
          capabilities: Value(capabilities),
          hopDistance: const Value(0),
          reportedBy: const Value(null),
          clockOffsetMs: Value(clockOffsetMs),
        ),
        onConflict: DoUpdate(
          (old) => PeersCompanion(
            edPublic: Value(edPublic),
            xPublic: Value(xPublic),
            displayName: Value(displayName),
            endpointId: Value(endpointId),
            connected: const Value(true),
            authenticated: const Value(true),
            lastSeen: Value(nowMs),
            protocolVersion: Value(protocolVersion),
            capabilities: Value(capabilities),
            hopDistance: const Value(0),
            reportedBy: const Value(null),
            clockOffsetMs: Value(clockOffsetMs),
          ),
        ),
      );

  /// Records an identity learned from a relayed PEER_ANNOUNCEMENT. Never
  /// downgrades a currently connected peer.
  Future<void> upsertAnnouncedPeer({
    required String deviceId,
    required Uint8List edPublic,
    required Uint8List xPublic,
    required String displayName,
    required int relayCount,
    required String reportedBy,
    required int nowMs,
  }) async {
    final existing = await peer(deviceId);
    if (existing == null) {
      await db
          .into(db.peers)
          .insert(
            PeersCompanion.insert(
              deviceId: deviceId,
              edPublic: edPublic,
              xPublic: Value(xPublic),
              displayName: displayName,
              firstSeen: nowMs,
              lastSeen: nowMs,
              hopDistance: Value(relayCount + 1),
              reportedBy: Value(reportedBy),
            ),
          );
      return;
    }
    await (db.update(db.peers)..where((t) => t.deviceId.equals(deviceId))).write(
      PeersCompanion(
        xPublic: Value(xPublic),
        displayName: Value(displayName),
        lastSeen: Value(nowMs),
        hopDistance: existing.connected ? const Value.absent() : Value(relayCount + 1),
        reportedBy: existing.connected ? const Value.absent() : Value(reportedBy),
      ),
    );
  }

  Future<void> markPeerDisconnected(String deviceId, int nowMs) =>
      (db.update(db.peers)..where((t) => t.deviceId.equals(deviceId))).write(
        PeersCompanion(
          connected: const Value(false),
          authenticated: const Value(false),
          endpointId: const Value(null),
          lastSeen: Value(nowMs),
        ),
      );

  /// Called at start-up: no connection survives a process restart.
  Future<void> resetConnections() => db
      .update(db.peers)
      .write(
        const PeersCompanion(
          connected: Value(false),
          authenticated: Value(false),
          endpointId: Value(null),
        ),
      );

  Future<void> markPeerSynced(String deviceId, int nowMs) =>
      (db.update(db.peers)..where((t) => t.deviceId.equals(deviceId))).write(
        PeersCompanion(lastSyncAt: Value(nowMs), lastSeen: Value(nowMs)),
      );

  // --------------------------------------------------------------------- chat

  Future<void> insertChatMessage(ChatMessagesCompanion message, {required bool countUnread}) async {
    if (await chatMessage(message.id.value) != null) return;
    await db.into(db.chatMessages).insert(message);
    final conversationId = message.conversationId.value;
    final at = message.createdAt.value;
    final isLocation = message.kind.present && message.kind.value == ChatKind.location;
    final preview = isLocation ? '📍' : _preview(message.body.value);
    final existing = await (db.select(
      db.conversations,
    )..where((t) => t.id.equals(conversationId))).getSingleOrNull();
    if (existing == null) {
      await db
          .into(db.conversations)
          .insert(
            ConversationsCompanion.insert(
              id: conversationId,
              isPublic: Value(conversationId == publicConversationId),
              lastMessageAt: at,
              lastPreview: Value(preview),
              unreadCount: Value(countUnread ? 1 : 0),
            ),
          );
    } else {
      final newer = at >= existing.lastMessageAt;
      await (db.update(db.conversations)..where((t) => t.id.equals(conversationId))).write(
        ConversationsCompanion(
          lastMessageAt: newer ? Value(at) : const Value.absent(),
          lastPreview: newer ? Value(preview) : const Value.absent(),
          unreadCount: Value(existing.unreadCount + (countUnread ? 1 : 0)),
        ),
      );
    }
  }

  static String _preview(String body) {
    final oneLine = body.replaceAll('\n', ' ');
    return oneLine.length <= 80 ? oneLine : '${oneLine.substring(0, 80)}…';
  }

  Future<ChatMessage?> chatMessage(String id) =>
      (db.select(db.chatMessages)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Moves a message forward in the delivery state machine; never backwards.
  Future<bool> advanceState(String id, DeliveryState state, {int? at}) async {
    final current = await chatMessage(id);
    if (current == null || !current.outgoing) return false;
    final now = DeliveryState.values[current.state];
    final allowed = switch (state) {
      DeliveryState.queued => now == DeliveryState.created,
      DeliveryState.forwarded => now == DeliveryState.created || now == DeliveryState.queued,
      // An authenticated acknowledgement also rescues a message this device
      // had already given up on.
      DeliveryState.delivered => now != DeliveryState.delivered && now != DeliveryState.read,
      DeliveryState.read => now != DeliveryState.read,
      DeliveryState.expired => !now.isFinal,
      DeliveryState.failed => !now.isFinal,
      DeliveryState.created => false,
    };
    if (!allowed) return false;
    await (db.update(db.chatMessages)..where((t) => t.id.equals(id))).write(
      ChatMessagesCompanion(
        state: Value(state.index),
        deliveredAt:
            state == DeliveryState.delivered ||
                (state == DeliveryState.read && current.deliveredAt == null)
            ? Value(at)
            : const Value.absent(),
        readAt: state == DeliveryState.read ? Value(at) : const Value.absent(),
      ),
    );
    return true;
  }

  Future<void> failMessage(String id, String reason) =>
      (db.update(db.chatMessages)..where((t) => t.id.equals(id))).write(
        ChatMessagesCompanion(
          state: Value(DeliveryState.failed.index),
          failureReason: Value(reason),
        ),
      );

  Future<void> recordAck({
    required String messageId,
    required int kind,
    required String fromId,
    required String ackMessageId,
    required int nowMs,
  }) => db
      .into(db.deliveryAcks)
      .insert(
        DeliveryAcksCompanion.insert(
          messageId: messageId,
          kind: kind,
          fromId: fromId,
          ackMessageId: ackMessageId,
          at: nowMs,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Incoming private messages in [conversationId] not yet acknowledged as
  /// read to their sender.
  Future<List<ChatMessage>> unreadAckPending(String conversationId) =>
      (db.select(db.chatMessages)
            ..where(
              (t) =>
                  t.conversationId.equals(conversationId) &
                  t.outgoing.equals(false) &
                  t.readAckSent.equals(false),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<void> markConversationRead(String conversationId, {required bool ackSent}) async {
    await (db.update(
      db.chatMessages,
    )..where((t) => t.conversationId.equals(conversationId) & t.outgoing.equals(false))).write(
      ChatMessagesCompanion(
        readLocally: const Value(true),
        readAckSent: ackSent ? const Value(true) : const Value.absent(),
      ),
    );
    await (db.update(db.conversations)..where((t) => t.id.equals(conversationId))).write(
      const ConversationsCompanion(unreadCount: Value(0)),
    );
  }

  // ---------------------------------------------------------------- emergency

  Future<EmergencyAlert?> emergency(String id) =>
      (db.select(db.emergencyAlerts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertEmergency(EmergencyAlertsCompanion alert) =>
      db.into(db.emergencyAlerts).insert(alert, mode: InsertMode.insertOrIgnore);

  Future<void> updateEmergency(String id, EmergencyAlertsCompanion change) =>
      (db.update(db.emergencyAlerts)..where((t) => t.id.equals(id))).write(change);

  Future<void> insertResponse(EmergencyResponsesCompanion response) =>
      db.into(db.emergencyResponses).insert(response, mode: InsertMode.insertOrIgnore);

  // ------------------------------------------------------------------- safety

  Future<SafetyStatusRow?> safetyStatus(String senderId) =>
      (db.select(db.safetyStatuses)..where((t) => t.senderId.equals(senderId))).getSingleOrNull();

  Future<void> putSafetyStatus(SafetyStatusesCompanion status) =>
      db.into(db.safetyStatuses).insertOnConflictUpdate(status);
}
