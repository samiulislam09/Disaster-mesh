import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../mesh/protocol/bytes.dart';
import '../../security/identity.dart';
import 'providers.dart';

/// Local contact and conversation management. Nothing here goes on the mesh.
class ContactActions {
  ContactActions(this._ref);

  final Ref _ref;

  AppDatabase get _db => _ref.read(databaseProvider);

  /// Stores a contact from a card whose signature was already verified.
  Future<String> saveCard(IdentityCard card, {required bool verified}) async {
    final crypto = _ref.read(cryptoProvider);
    final deviceId = hexEncode(card.deviceId(crypto));
    final now = _ref.read(clockProvider)();
    final existing = await (_db.select(
      _db.contacts,
    )..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.contacts)
          .insert(
            ContactsCompanion.insert(
              deviceId: deviceId,
              edPublic: card.edPublic,
              xPublic: card.xPublic,
              displayName: card.name,
              verified: Value(verified),
              addedAt: now,
              verifiedAt: Value(verified ? now : null),
            ),
          );
    } else {
      await (_db.update(_db.contacts)..where((t) => t.deviceId.equals(deviceId))).write(
        ContactsCompanion(
          xPublic: Value(card.xPublic),
          displayName: Value(card.name),
          // Verification is never removed by re-adding a card.
          verified: Value(existing.verified || verified),
          verifiedAt: Value(existing.verifiedAt ?? (verified ? now : null)),
        ),
      );
    }
    return deviceId;
  }

  /// Saves an identity seen on the mesh as an unverified contact.
  Future<bool> saveFromPeer(String deviceId) async {
    final peer = await (_db.select(
      _db.peers,
    )..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();
    final xPublic = peer?.xPublic;
    if (peer == null || xPublic == null) return false;
    await _db
        .into(_db.contacts)
        .insert(
          ContactsCompanion.insert(
            deviceId: deviceId,
            edPublic: peer.edPublic,
            xPublic: xPublic,
            displayName: peer.displayName,
            addedAt: _ref.read(clockProvider)(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return true;
  }

  Future<void> _update(String deviceId, ContactsCompanion change) =>
      (_db.update(_db.contacts)..where((t) => t.deviceId.equals(deviceId))).write(change);

  Future<void> markVerified(String deviceId) => _update(
    deviceId,
    ContactsCompanion(verified: const Value(true), verifiedAt: Value(_ref.read(clockProvider)())),
  );

  /// Blocks an identity. Works for identities that are not contacts yet, as
  /// long as their key is known from the mesh.
  Future<void> setBlocked(String deviceId, bool blocked) async {
    if (blocked) await saveFromPeer(deviceId);
    await _update(deviceId, ContactsCompanion(blocked: Value(blocked)));
  }

  Future<void> setMuted(String deviceId, bool muted) async {
    if (muted) await saveFromPeer(deviceId);
    await _update(deviceId, ContactsCompanion(muted: Value(muted)));
  }

  Future<void> remove(String deviceId) =>
      (_db.delete(_db.contacts)..where((t) => t.deviceId.equals(deviceId))).go();

  /// Deletes a conversation from this device only.
  Future<void> deleteConversation(String conversationId) => _db.transaction(() async {
    await (_db.delete(
      _db.chatMessages,
    )..where((t) => t.conversationId.equals(conversationId))).go();
    await (_db.delete(_db.conversations)..where((t) => t.id.equals(conversationId))).go();
  });

  Future<void> deleteAllConversations() => _db.transaction(() async {
    await _db.delete(_db.chatMessages).go();
    await _db.delete(_db.conversations).go();
  });

  Future<void> deleteMessage(String id) =>
      (_db.delete(_db.chatMessages)..where((t) => t.id.equals(id))).go();
}

final contactActionsProvider = Provider<ContactActions>(ContactActions.new);
