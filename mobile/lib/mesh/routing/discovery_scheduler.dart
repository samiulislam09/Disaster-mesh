/// Decides how long discovery stays off between scan windows.
///
/// Scanning is the most expensive radio activity, and on Nearby Connections
/// it also degrades established links. The pause therefore grows while the
/// neighbourhood is stable and snaps back when something changes.
class DiscoveryScheduler {
  DiscoveryScheduler({
    this.scanWindow = const Duration(seconds: 30),
    this.minPause = const Duration(seconds: 15),
    this.maxPause = const Duration(minutes: 5),
    this.isolatedMaxPause = const Duration(seconds: 45),
  }) : _pause = minPause;

  final Duration scanWindow;
  final Duration minPause;
  final Duration maxPause;

  /// Upper bound while no peer is connected: an isolated device should find
  /// a passing neighbour reasonably quickly.
  final Duration isolatedMaxPause;

  Duration _pause;

  Duration get currentPause => _pause;

  /// Call when a scan window ends. [changed] is true when an endpoint
  /// appeared or a peer connected or disconnected since the previous window.
  Duration nextPause({required int connectedPeers, required bool changed}) {
    if (changed) {
      _pause = minPause;
    } else {
      final doubled = _pause * 2;
      final cap = connectedPeers == 0 ? isolatedMaxPause : maxPause;
      _pause = doubled > cap ? cap : doubled;
    }
    return _pause;
  }

  /// Call on user request or connectivity loss to scan again promptly.
  void reset() => _pause = minPause;
}
