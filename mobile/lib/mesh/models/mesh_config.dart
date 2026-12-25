/// Tunable limits of the mesh engine (specification §9). Values are clamped
/// to safe ranges where they come from user settings.
class MeshConfig {
  const MeshConfig({
    this.maxRelayMessages = 2000,
    this.maxRelayBytes = 8 * 1024 * 1024,
    this.maxInventoryIds = 20000,
    this.maxConnections = 6,
    this.linkBurst = 600,
    this.linkRefillPerSecond = 50,
    this.authorWindow = const Duration(minutes: 10),
    this.maxPerAuthor = 60,
    this.maxSosAlertsPerAuthor = 3,
    this.maxSosUpdatesPerAuthor = 12,
    this.maxAcksPerAuthor = 240,
    this.announcementWindow = const Duration(hours: 1),
    this.maxAnnouncementsPerAuthor = 4,
    this.offerDelay = const Duration(milliseconds: 150),
    this.syncResponseTimeout = const Duration(seconds: 15),
    this.maintenanceInterval = const Duration(seconds: 30),
    this.announceInterval = const Duration(minutes: 30),
    this.directMessageTtl = const Duration(hours: 24),
    this.broadcastTtl = const Duration(hours: 6),
    this.sosTtl = const Duration(hours: 6),
    this.safetyTtl = const Duration(hours: 12),
    this.announcementTtl = const Duration(hours: 1),
    this.maxHops = 10,
    this.sendReadReceipts = true,
    this.relayForOthers = true,
    this.maxNetworkEvents = 500,
    this.connectTieBreakDelay = const Duration(seconds: 6),
    this.reconnectBaseDelay = const Duration(seconds: 2),
    this.reconnectMaxDelay = const Duration(seconds: 60),
  });

  final int maxRelayMessages;
  final int maxRelayBytes;
  final int maxInventoryIds;
  final int maxConnections;
  final int linkBurst;
  final int linkRefillPerSecond;
  final Duration authorWindow;
  final int maxPerAuthor;
  final int maxSosAlertsPerAuthor;
  final int maxSosUpdatesPerAuthor;
  final int maxAcksPerAuthor;
  final Duration announcementWindow;
  final int maxAnnouncementsPerAuthor;

  /// Batching delay before newly available messages are offered to peers.
  final Duration offerDelay;
  final Duration syncResponseTimeout;
  final Duration maintenanceInterval;
  final Duration announceInterval;
  final Duration directMessageTtl;
  final Duration broadcastTtl;
  final Duration sosTtl;
  final Duration safetyTtl;
  final Duration announcementTtl;
  final int maxHops;
  final bool sendReadReceipts;

  /// When false this device stores and forwards only its own messages.
  final bool relayForOthers;
  final int maxNetworkEvents;
  final Duration connectTieBreakDelay;
  final Duration reconnectBaseDelay;
  final Duration reconnectMaxDelay;

  MeshConfig copyWith({
    int? maxRelayMessages,
    int? maxRelayBytes,
    int? maxConnections,
    int? maxHops,
    bool? sendReadReceipts,
    bool? relayForOthers,
    Duration? directMessageTtl,
    Duration? broadcastTtl,
    Duration? sosTtl,
    Duration? safetyTtl,
    Duration? offerDelay,
    Duration? syncResponseTimeout,
    int? linkBurst,
    int? linkRefillPerSecond,
    int? maxPerAuthor,
    int? maxSosAlertsPerAuthor,
  }) =>
      MeshConfig(
        maxRelayMessages: (maxRelayMessages ?? this.maxRelayMessages).clamp(10, 20000),
        maxRelayBytes: (maxRelayBytes ?? this.maxRelayBytes).clamp(64 * 1024, 64 * 1024 * 1024),
        maxInventoryIds: maxInventoryIds,
        maxConnections: (maxConnections ?? this.maxConnections).clamp(1, 16),
        linkBurst: linkBurst ?? this.linkBurst,
        linkRefillPerSecond: linkRefillPerSecond ?? this.linkRefillPerSecond,
        authorWindow: authorWindow,
        maxPerAuthor: maxPerAuthor ?? this.maxPerAuthor,
        maxSosAlertsPerAuthor: maxSosAlertsPerAuthor ?? this.maxSosAlertsPerAuthor,
        maxSosUpdatesPerAuthor: maxSosUpdatesPerAuthor,
        maxAcksPerAuthor: maxAcksPerAuthor,
        announcementWindow: announcementWindow,
        maxAnnouncementsPerAuthor: maxAnnouncementsPerAuthor,
        offerDelay: offerDelay ?? this.offerDelay,
        syncResponseTimeout: syncResponseTimeout ?? this.syncResponseTimeout,
        maintenanceInterval: maintenanceInterval,
        announceInterval: announceInterval,
        directMessageTtl: directMessageTtl ?? this.directMessageTtl,
        broadcastTtl: broadcastTtl ?? this.broadcastTtl,
        sosTtl: sosTtl ?? this.sosTtl,
        safetyTtl: safetyTtl ?? this.safetyTtl,
        announcementTtl: announcementTtl,
        maxHops: (maxHops ?? this.maxHops).clamp(1, 16),
        sendReadReceipts: sendReadReceipts ?? this.sendReadReceipts,
        relayForOthers: relayForOthers ?? this.relayForOthers,
        maxNetworkEvents: maxNetworkEvents,
        connectTieBreakDelay: connectTieBreakDelay,
        reconnectBaseDelay: reconnectBaseDelay,
        reconnectMaxDelay: reconnectMaxDelay,
      );
}
