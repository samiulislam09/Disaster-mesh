import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

enum TopologyLink {
  /// A link this device has right now.
  direct,

  /// Derived from an announcement relayed by a peer; may be out of date.
  inferred,
}

class TopologyNode {
  const TopologyNode({
    required this.id,
    required this.label,
    required this.link,
    this.parentId,
    this.hops,
  });

  final String id;
  final String label;
  final TopologyLink link;

  /// For inferred nodes: the directly connected peer that reported them.
  final String? parentId;
  final int? hops;
}

/// Logical diagram of the known network. Layout is schematic: distance from
/// the centre reflects relay count, never physical position.
class TopologyView extends StatelessWidget {
  const TopologyView({
    super.key,
    required this.selfLabel,
    required this.nodes,
    required this.onTap,
  });

  final String selfLabel;
  final List<TopologyNode> nodes;
  final void Function(TopologyNode node) onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: InteractiveViewer(
        minScale: 0.6,
        maxScale: 3,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final positions = _layout(size);
            const nodeSize = 44.0;
            Widget dot(
              Offset at,
              String label,
              Color color, {
              VoidCallback? onTap,
              bool filled = true,
            }) => Positioned(
              left: at.dx - 48,
              top: at.dy - nodeSize / 2,
              width: 96,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? color : scheme.surface,
                        border: Border.all(color: color, width: 2),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            );
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LinkPainter(
                      centre: size.center(Offset.zero),
                      nodes: nodes,
                      positions: positions,
                      direct: scheme.primary,
                      inferred: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                dot(size.center(Offset.zero), selfLabel, scheme.primary),
                for (final n in nodes)
                  dot(
                    positions[n.id]!,
                    n.label,
                    n.link == TopologyLink.direct ? scheme.primary : AppColors.warning,
                    filled: n.link == TopologyLink.direct,
                    onTap: () => onTap(n),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Map<String, Offset> _layout(Size size) {
    final centre = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 36;
    final direct = nodes.where((n) => n.link == TopologyLink.direct).toList();
    final inferred = nodes.where((n) => n.link == TopologyLink.inferred).toList();
    final out = <String, Offset>{};
    final angles = <String, double>{};
    for (var i = 0; i < direct.length; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / math.max(1, direct.length);
      angles[direct[i].id] = angle;
      out[direct[i].id] = centre + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.45);
    }
    // Inferred nodes fan out behind the peer that reported them.
    final byParent = <String?, List<TopologyNode>>{};
    for (final n in inferred) {
      byParent.putIfAbsent(angles.containsKey(n.parentId) ? n.parentId : null, () => []).add(n);
    }
    var orphanIndex = 0;
    final orphans = byParent[null]?.length ?? 0;
    byParent.forEach((parent, children) {
      for (var i = 0; i < children.length; i++) {
        final double angle;
        if (parent == null) {
          angle = math.pi / 2 + 2 * math.pi * orphanIndex++ / math.max(1, orphans) + 0.3;
        } else {
          final spread = math.min(0.9, 0.35 * children.length);
          final t = children.length == 1 ? 0.0 : i / (children.length - 1) - 0.5;
          angle = angles[parent]! + t * spread;
        }
        final hops = (children[i].hops ?? 2).clamp(1, 4);
        final r = radius * (0.62 + 0.38 * (hops - 1) / 3);
        out[children[i].id] = centre + Offset(math.cos(angle), math.sin(angle)) * r;
      }
    });
    return out;
  }
}

class _LinkPainter extends CustomPainter {
  _LinkPainter({
    required this.centre,
    required this.nodes,
    required this.positions,
    required this.direct,
    required this.inferred,
  });

  final Offset centre;
  final List<TopologyNode> nodes;
  final Map<String, Offset> positions;
  final Color direct;
  final Color inferred;

  @override
  void paint(Canvas canvas, Size size) {
    final solid = Paint()
      ..color = direct
      ..strokeWidth = 2;
    final dashed = Paint()
      ..color = inferred
      ..strokeWidth = 1.5;
    for (final n in nodes) {
      final to = positions[n.id];
      if (to == null) continue;
      if (n.link == TopologyLink.direct) {
        canvas.drawLine(centre, to, solid);
      } else {
        final from = positions[n.parentId] ?? centre;
        _dashedLine(canvas, from, to, dashed);
      }
    }
  }

  void _dashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 6.0;
    const gap = 5.0;
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    var d = 0.0;
    while (d < total) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_LinkPainter old) => old.nodes != nodes || old.positions != positions;
}
