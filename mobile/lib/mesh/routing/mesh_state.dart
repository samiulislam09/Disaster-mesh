import '../protocol/reject.dart';
import '../transport/mesh_transport.dart';

/// A live, authenticated or still-handshaking link.
class SessionInfo {
  const SessionInfo({
    required this.endpointId,
    required this.peerId,
    required this.peerName,
    required this.authenticated,
    required this.incoming,
    required this.openedAt,
  });

  final String endpointId;
  final String? peerId;
  final String peerName;
  final bool authenticated;
  final bool incoming;
  final int openedAt;
}

class DiscoveredEndpoint {
  const DiscoveredEndpoint({
    required this.endpointId,
    required this.advertisedName,
    required this.foundAt,
  });

  final String endpointId;

  /// Self-reported and unauthenticated.
  final String advertisedName;
  final int foundAt;
}

/// Counters since the engine was started. Persistent totals come from the
/// database.
class MeshStats {
  int framesIn = 0;
  int framesOut = 0;
  int bytesIn = 0;
  int bytesOut = 0;
  int accepted = 0;
  int forwarded = 0;
  int duplicates = 0;
  int created = 0;
  final Map<Reject, int> rejected = {};

  int get rejectedTotal => rejected.values.fold(0, (a, b) => a + b);

  MeshStats copy() => MeshStats()
    ..framesIn = framesIn
    ..framesOut = framesOut
    ..bytesIn = bytesIn
    ..bytesOut = bytesOut
    ..accepted = accepted
    ..forwarded = forwarded
    ..duplicates = duplicates
    ..created = created
    ..rejected.addAll(rejected);
}

class MeshSnapshot {
  const MeshSnapshot({
    required this.running,
    required this.transport,
    required this.capabilities,
    required this.sessions,
    required this.discovered,
    required this.stats,
    this.lastError,
    this.discoveryFailed = false,
  });

  final bool running;
  final TransportStatus transport;
  final TransportCapabilities capabilities;
  final List<SessionInfo> sessions;
  final List<DiscoveredEndpoint> discovered;
  final MeshStats stats;
  final TransportError? lastError;

  /// The most recent attempt to scan was refused. Distinguishes a broken scan
  /// from the normal pause between scan windows.
  final bool discoveryFailed;

  int get connectedPeers => sessions.where((s) => s.authenticated).length;
}

enum MeshFailure {
  notReady,
  unknownRecipientKey,
  rateLimited,
  tooLong,
  empty,
  notAuthor,
  unknownEmergency,
  blocked,
  invalid,
}

class MeshException implements Exception {
  const MeshException(this.reason);
  final MeshFailure reason;

  @override
  String toString() => 'MeshException(${reason.name})';
}
