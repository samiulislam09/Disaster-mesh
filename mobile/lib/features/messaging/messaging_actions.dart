import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/providers.dart';
import '../../database/app_database.dart';
import '../../mesh/models/delivery_state.dart';
import '../../mesh/protocol/bytes.dart';
import '../../mesh/routing/mesh_state.dart';

/// Sending from the chat screens. A private message that cannot be created
/// (for example because the recipient's key is unknown) is recorded locally
/// as FAILED so the user sees it and can retry; nothing leaves the device.
class MessagingActions {
  MessagingActions(this._ref);

  final Ref _ref;

  /// Returns null on success or the reason the message was not created.
  Future<MeshFailure?> sendText(String conversationId, String text) async {
    final engine = _ref.read(meshControllerProvider.notifier).engine;
    if (engine == null) return MeshFailure.notReady;
    try {
      if (conversationId == publicConversationId) {
        await engine.sendPublicBroadcast(text);
      } else {
        await engine.sendDirectMessage(conversationId, text);
      }
      return null;
    } on MeshException catch (e) {
      if (conversationId != publicConversationId &&
          e.reason != MeshFailure.empty &&
          e.reason != MeshFailure.tooLong) {
        await _recordFailed(conversationId, text, e.reason);
      }
      return e.reason;
    }
  }

  Future<void> _recordFailed(String conversationId, String text, MeshFailure reason) async {
    final now = _ref.read(clockProvider)();
    final profile = _ref.read(identityProvider);
    final id = 'local-${hexEncode(_ref.read(cryptoProvider).randomBytes(12))}';
    await _ref
        .read(meshStoreProvider)
        .insertChatMessage(
          ChatMessagesCompanion.insert(
            id: id,
            conversationId: conversationId,
            senderId: profile?.deviceId ?? '',
            outgoing: true,
            body: text.trim(),
            state: DeliveryState.failed.index,
            createdAt: now,
            expiresAt: now,
            receivedAt: now,
            readLocally: const Value(true),
            readAckSent: const Value(true),
            failureReason: Value(reason.name),
          ),
          countUnread: false,
        );
  }

  /// Retries a message. Failed and expired messages are sent again as new
  /// messages; pending ones are offered to all connected peers again.
  Future<MeshFailure?> retry(ChatMessage message) async {
    final state = DeliveryState.values[message.state];
    final engine = _ref.read(meshControllerProvider.notifier).engine;
    if (engine == null) return MeshFailure.notReady;
    if (state == DeliveryState.failed || state == DeliveryState.expired) {
      final db = _ref.read(databaseProvider);
      await (db.delete(db.chatMessages)..where((t) => t.id.equals(message.id))).go();
      return sendText(message.conversationId, message.body);
    }
    engine.retryPending();
    return null;
  }
}

final messagingActionsProvider = Provider<MessagingActions>(MessagingActions.new);
