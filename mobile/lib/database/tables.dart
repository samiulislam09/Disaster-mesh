import 'package:drift/drift.dart';

/// Public metadata of the local identity. Private keys are never stored in
/// SQLite; they live in the platform secure store.
@DataClassName('IdentityMetaRow')
class IdentityMeta extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get deviceId => text()();
  TextColumn get displayName => text()();
  BlobColumn get edPublic => blob()();
  BlobColumn get xPublic => blob()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Contacts extends Table {
  TextColumn get deviceId => text()();
  BlobColumn get edPublic => blob()();
  BlobColumn get xPublic => blob()();
  TextColumn get displayName => text()();
  BoolColumn get verified => boolean().withDefault(const Constant(false))();
  BoolColumn get blocked => boolean().withDefault(const Constant(false))();
  // Added in schema version 2.
  BoolColumn get muted => boolean().withDefault(const Constant(false))();
  IntColumn get addedAt => integer()();
  IntColumn get verifiedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}

/// Every identity this device has heard from, directly or through relays.
@TableIndex(name: 'peers_last_seen', columns: {#lastSeen})
class Peers extends Table {
  TextColumn get deviceId => text()();
  BlobColumn get edPublic => blob()();
  BlobColumn get xPublic => blob().nullable()();
  TextColumn get displayName => text()();
  TextColumn get endpointId => text().nullable()();
  BoolColumn get connected => boolean().withDefault(const Constant(false))();
  BoolColumn get authenticated => boolean().withDefault(const Constant(false))();
  IntColumn get firstSeen => integer()();
  IntColumn get lastSeen => integer()();
  IntColumn get lastSyncAt => integer().nullable()();
  IntColumn get protocolVersion => integer().nullable()();
  IntColumn get capabilities => integer().nullable()();

  /// 0 when this device completed a handshake with the peer; otherwise the
  /// number of relays its newest announcement travelled through. Null when
  /// only a message from the identity was seen.
  IntColumn get hopDistance => integer().nullable()();

  /// Directly connected peer that delivered the newest announcement.
  TextColumn get reportedBy => text().nullable()();
  IntColumn get clockOffsetMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}

class Conversations extends Table {
  /// Peer device id, or `public` for the nearby broadcast channel.
  TextColumn get id => text()();
  BoolColumn get isPublic => boolean().withDefault(const Constant(false))();
  IntColumn get lastMessageAt => integer()();
  TextColumn get lastPreview => text().withDefault(const Constant(''))();
  IntColumn get unreadCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// User-visible messages. Bodies are stored as plaintext in the application
/// database (see docs/security.md, "plaintext at rest").
@TableIndex(name: 'messages_conversation', columns: {#conversationId, #createdAt})
@TableIndex(name: 'messages_state', columns: {#state})
class ChatMessages extends Table {
  @override
  String get tableName => 'messages';

  TextColumn get id => text()();
  TextColumn get conversationId => text()();
  TextColumn get senderId => text()();
  TextColumn get senderName => text().withDefault(const Constant(''))();
  BoolColumn get outgoing => boolean()();

  /// 0 text, 1 location.
  IntColumn get kind => integer().withDefault(const Constant(0))();
  TextColumn get body => text()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracyMeters => real().nullable()();
  IntColumn get locationCapturedAt => integer().nullable()();
  IntColumn get locationSource => integer().nullable()();

  /// Index into `DeliveryState`.
  IntColumn get state => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get expiresAt => integer()();
  IntColumn get receivedAt => integer()();
  IntColumn get hopCount => integer().nullable()();
  IntColumn get deliveredAt => integer().nullable()();
  IntColumn get readAt => integer().nullable()();
  BoolColumn get readLocally => boolean().withDefault(const Constant(false))();
  BoolColumn get readAckSent => boolean().withDefault(const Constant(false))();
  TextColumn get failureReason => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Every message id this device accepted. `envelope` is null once the body
/// was dropped; the row then acts as a tombstone for duplicate and replay
/// rejection until `purgeAt`.
@TableIndex(name: 'inventory_relay', columns: {#priority, #createdAt})
@TableIndex(name: 'inventory_purge', columns: {#purgeAt})
@TableIndex(name: 'inventory_local_expiry', columns: {#localExpiry})
@DataClassName('InventoryRow')
class MessageInventory extends Table {
  TextColumn get id => text()();
  IntColumn get type => integer()();
  IntColumn get priority => integer()();
  TextColumn get senderId => text()();
  TextColumn get recipientId => text()();
  IntColumn get createdAt => integer()();
  IntColumn get expiresAt => integer()();

  /// When this device stops relaying the message (specification §8.2).
  IntColumn get localExpiry => integer()();

  /// When the tombstone itself may be removed.
  IntColumn get purgeAt => integer()();
  IntColumn get receivedAt => integer()();
  IntColumn get ageAtReceipt => integer()();
  IntColumn get hopCount => integer()();
  IntColumn get maxHops => integer()();
  BoolColumn get isOwn => boolean()();
  BoolColumn get forMe => boolean()();
  BlobColumn get envelope => blob().nullable()();
  IntColumn get size => integer()();
  BoolColumn get acked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Which peer is known to hold which message. direction: 0 received from the
/// peer, 1 transfer to the peer confirmed by the transport, 2 the peer
/// reported holding it during synchronisation.
@TableIndex(name: 'forwarding_peer', columns: {#peerId})
@DataClassName('ForwardingRow')
class ForwardingHistory extends Table {
  TextColumn get messageId => text()();
  TextColumn get peerId => text()();
  IntColumn get direction => integer()();
  IntColumn get at => integer()();

  @override
  Set<Column<Object>> get primaryKey => {messageId, peerId, direction};
}

class DeliveryAcks extends Table {
  TextColumn get messageId => text()();

  /// 0 delivery, 1 read.
  IntColumn get kind => integer()();
  TextColumn get fromId => text()();
  TextColumn get ackMessageId => text()();
  IntColumn get at => integer()();

  @override
  Set<Column<Object>> get primaryKey => {messageId, kind};
}

@TableIndex(name: 'emergency_status', columns: {#status, #createdAt})
class EmergencyAlerts extends Table {
  TextColumn get id => text()();
  TextColumn get senderId => text()();
  TextColumn get senderName => text()();
  IntColumn get category => integer()();
  TextColumn get description => text()();
  IntColumn get peopleCount => integer()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracyMeters => real().nullable()();
  IntColumn get locationCapturedAt => integer().nullable()();
  IntColumn get locationSource => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get expiresAt => integer()();
  IntColumn get localExpiry => integer()();

  /// `SosStatus.code`.
  IntColumn get status => integer()();
  IntColumn get statusUpdatedAt => integer()();
  TextColumn get statusNote => text().withDefault(const Constant(''))();
  BoolColumn get isOwn => boolean()();
  IntColumn get hopCount => integer()();
  IntColumn get receivedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Assistance offers and reports from identities other than the SOS author.
/// Added in schema version 2.
@TableIndex(name: 'responses_emergency', columns: {#emergencyId})
class EmergencyResponses extends Table {
  TextColumn get id => text()();
  TextColumn get emergencyId => text()();
  TextColumn get responderId => text()();
  IntColumn get status => integer()();
  TextColumn get note => text()();
  IntColumn get at => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SafetyStatusRow')
class SafetyStatuses extends Table {
  TextColumn get senderId => text()();
  TextColumn get messageId => text()();
  TextColumn get senderName => text()();
  IntColumn get status => integer()();
  TextColumn get note => text()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracyMeters => real().nullable()();
  IntColumn get locationCapturedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get expiresAt => integer()();
  IntColumn get localExpiry => integer()();
  IntColumn get receivedAt => integer()();
  BoolColumn get isOwn => boolean()();
  IntColumn get hopCount => integer()();

  @override
  Set<Column<Object>> get primaryKey => {senderId};
}

/// Diagnostic events. Never contains message content.
@TableIndex(name: 'network_events_at', columns: {#at})
class NetworkEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get at => integer()();
  TextColumn get kind => text()();
  TextColumn get peerId => text().nullable()();
  TextColumn get detail => text().withDefault(const Constant(''))();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
