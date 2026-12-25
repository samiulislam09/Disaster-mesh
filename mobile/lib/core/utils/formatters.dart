import 'dart:math' as math;

import '../../localization/generated/app_localizations.dart';

String formatDuration(AppLocalizations l, int ms) {
  final minutes = ms ~/ 60000;
  if (minutes < 1) return l.timeJustNow;
  if (minutes < 60) return l.timeMinutes(minutes);
  final hours = minutes ~/ 60;
  if (hours < 48) return l.timeHours(hours);
  return l.timeDays(hours ~/ 24);
}

/// "5 min ago", or "just now".
String formatAgo(AppLocalizations l, int thenMs, int nowMs) {
  final diff = nowMs - thenMs;
  if (diff < 60000) return l.timeJustNow;
  return l.timeAgo(formatDuration(l, diff));
}

String formatClock(int ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}

String formatDateTime(int ms) {
  final t = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Decimal degrees with hemisphere letters, e.g. `23.81030° N, 90.41250° E`.
String formatCoordinates(double latitude, double longitude) {
  final ns = latitude >= 0 ? 'N' : 'S';
  final ew = longitude >= 0 ? 'E' : 'W';
  return '${latitude.abs().toStringAsFixed(5)}° $ns, ${longitude.abs().toStringAsFixed(5)}° $ew';
}

/// Plain `lat,lon` for copying into other tools.
String plainCoordinates(double latitude, double longitude) =>
    '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}';

String formatDistance(double meters) =>
    meters < 1000 ? '${meters.round()} m' : '${(meters / 1000).toStringAsFixed(1)} km';

String shortId(String deviceId) => deviceId.length <= 8
    ? deviceId
    : '${deviceId.substring(0, 4)}…${deviceId.substring(deviceId.length - 4)}';

double _rad(double deg) => deg * math.pi / 180;

/// Great-circle distance in metres (haversine).
double distanceMeters(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0;
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

/// Initial bearing in degrees, 0 = north, clockwise.
double bearingDegrees(double lat1, double lon1, double lat2, double lon2) {
  final y = math.sin(_rad(lon2 - lon1)) * math.cos(_rad(lat2));
  final x =
      math.cos(_rad(lat1)) * math.sin(_rad(lat2)) -
      math.sin(_rad(lat1)) * math.cos(_rad(lat2)) * math.cos(_rad(lon2 - lon1));
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

const Duration staleLocationAge = Duration(minutes: 5);
const double lowAccuracyMeters = 100;
