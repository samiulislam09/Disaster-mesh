import 'dart:collection';

import '../models/mesh_config.dart';
import '../protocol/constants.dart';

/// Token bucket for frames accepted on one link.
class TokenBucket {
  TokenBucket({required this.capacity, required this.refillPerSecond, required int nowMs})
      : _tokens = capacity.toDouble(),
        _last = nowMs;

  final int capacity;
  final int refillPerSecond;
  double _tokens;
  int _last;

  bool tryTake(int nowMs) {
    final elapsed = nowMs - _last;
    if (elapsed > 0) {
      _tokens = (_tokens + elapsed * refillPerSecond / 1000).clamp(0, capacity.toDouble());
      _last = nowMs;
    } else if (elapsed < 0) {
      // Clock moved backwards; restart the window instead of stalling.
      _last = nowMs;
    }
    if (_tokens < 1) return false;
    _tokens -= 1;
    return true;
  }
}

enum _AuthorClass { sosAlert, sosOther, ack, announcement, other }

/// Sliding-window limits per author identity (specification §9). This is what
/// bounds how much one identity can inject into the mesh through this node.
class AuthorRateLimiter {
  AuthorRateLimiter(this._config);

  final MeshConfig _config;
  final Map<String, Queue<int>> _windows = {};

  static _AuthorClass _classOf(MessageType type) => switch (type) {
        MessageType.sosAlert => _AuthorClass.sosAlert,
        MessageType.sosUpdate || MessageType.sosCancel => _AuthorClass.sosOther,
        MessageType.deliveryAck || MessageType.readAck => _AuthorClass.ack,
        MessageType.peerAnnouncement => _AuthorClass.announcement,
        _ => _AuthorClass.other,
      };

  (int limit, int windowMs) _limit(_AuthorClass c) => switch (c) {
        _AuthorClass.sosAlert => (_config.maxSosAlertsPerAuthor, _config.authorWindow.inMilliseconds),
        _AuthorClass.sosOther => (_config.maxSosUpdatesPerAuthor, _config.authorWindow.inMilliseconds),
        _AuthorClass.ack => (_config.maxAcksPerAuthor, _config.authorWindow.inMilliseconds),
        _AuthorClass.announcement => (
            _config.maxAnnouncementsPerAuthor,
            _config.announcementWindow.inMilliseconds,
          ),
        _AuthorClass.other => (_config.maxPerAuthor, _config.authorWindow.inMilliseconds),
      };

  /// True when the author may add one more message of this type now.
  bool wouldAllow(String authorId, MessageType type, int nowMs) {
    final c = _classOf(type);
    final (limit, windowMs) = _limit(c);
    final q = _windows['$authorId/${c.index}'];
    if (q == null) return limit > 0;
    while (q.isNotEmpty && (nowMs - q.first >= windowMs || q.first > nowMs)) {
      q.removeFirst();
    }
    return q.length < limit;
  }

  /// Records an accepted message. Call only after [wouldAllow] and after the
  /// signature was verified, so forged traffic cannot exhaust someone else's
  /// allowance.
  void record(String authorId, MessageType type, int nowMs) {
    final c = _classOf(type);
    (_windows['$authorId/${c.index}'] ??= Queue<int>()).addLast(nowMs);
  }

  /// Drops empty windows so the map stays bounded.
  void prune(int nowMs) {
    _windows.removeWhere((key, q) {
      final c = _AuthorClass.values[int.parse(key.substring(key.lastIndexOf('/') + 1))];
      final (_, windowMs) = _limit(c);
      while (q.isNotEmpty && nowMs - q.first >= windowMs) {
        q.removeFirst();
      }
      return q.isEmpty;
    });
  }
}
