import 'package:material_ui/material_ui.dart';

/// A point to draw on a map or grid.
class MapMarker {
  const MapMarker({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.primary = false,
  });

  final double latitude;
  final double longitude;
  final String label;
  final bool primary;
}

/// Extension point for offline maps. The first release ships only
/// [CoordinateGridProvider]; a future provider can render pre-installed
/// tile packages (for example MBTiles) behind the same interface without
/// changes to the screens that show positions.
abstract class OfflineMapProvider {
  /// Human-readable name of the map source.
  String get name;

  /// Whether real map imagery is available for the area around the markers.
  bool covers(List<MapMarker> markers);

  Widget build(BuildContext context, List<MapMarker> markers);
}

/// Draws markers on a plain latitude/longitude grid. No map data, no network.
class CoordinateGridProvider implements OfflineMapProvider {
  const CoordinateGridProvider();

  @override
  String get name => 'Coordinate grid';

  @override
  bool covers(List<MapMarker> markers) => false;

  @override
  Widget build(BuildContext context, List<MapMarker> markers) => AspectRatio(
    aspectRatio: 1.4,
    child: CustomPaint(
      painter: _GridPainter(
        markers: markers,
        line: Theme.of(context).colorScheme.outline,
        primary: Theme.of(context).colorScheme.primary,
        other: Theme.of(context).colorScheme.secondary,
        text: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.markers,
    required this.line,
    required this.primary,
    required this.other,
    required this.text,
  });

  final List<MapMarker> markers;
  final Color line;
  final Color primary;
  final Color other;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = line
      ..strokeWidth = 1;
    const divisions = 4;
    for (var i = 0; i <= divisions; i++) {
      final x = size.width * i / divisions;
      final y = size.height * i / divisions;
      canvas
        ..drawLine(Offset(x, 0), Offset(x, size.height), grid)
        ..drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (markers.isEmpty) return;

    var minLat = markers.first.latitude, maxLat = markers.first.latitude;
    var minLon = markers.first.longitude, maxLon = markers.first.longitude;
    for (final m in markers) {
      if (m.latitude < minLat) minLat = m.latitude;
      if (m.latitude > maxLat) maxLat = m.latitude;
      if (m.longitude < minLon) minLon = m.longitude;
      if (m.longitude > maxLon) maxLon = m.longitude;
    }
    // At least roughly 200 m across so a single point is centred.
    final latSpan = (maxLat - minLat).clamp(0.002, 360.0);
    final lonSpan = (maxLon - minLon).clamp(0.002, 360.0);
    final midLat = (minLat + maxLat) / 2;
    final midLon = (minLon + maxLon) / 2;
    const pad = 0.2;

    void label(String s, Offset at, Color color) {
      final painter = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(color: color, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width / 2);
      painter.paint(canvas, at);
    }

    for (final m in markers) {
      final dx = (m.longitude - midLon) / (lonSpan * (1 + pad * 2)) + 0.5;
      final dy = 0.5 - (m.latitude - midLat) / (latSpan * (1 + pad * 2));
      final p = Offset(dx * size.width, dy * size.height);
      final color = m.primary ? primary : other;
      canvas.drawCircle(p, m.primary ? 7 : 5, Paint()..color = color);
      label(m.label, p + const Offset(9, -7), text);
    }
    label('N ↑', const Offset(6, 4), text);
    label(
      '${minLat.toStringAsFixed(4)}, ${minLon.toStringAsFixed(4)}',
      Offset(6, size.height - 16),
      text,
    );
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.markers != markers;
}
