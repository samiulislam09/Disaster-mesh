import 'package:material_ui/material_ui.dart';

/// A button that fires only after being held for [duration]. Releasing early
/// cancels. Used to make accidental SOS broadcasts unlikely.
///
/// Holding is not possible for everyone (switch access, screen readers,
/// tremor), so callers also offer an explicit confirmation dialog.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({
    super.key,
    required this.label,
    required this.hint,
    required this.onConfirmed,
    this.enabled = true,
    this.duration = const Duration(seconds: 2),
  });

  final String label;
  final String hint;
  final VoidCallback onConfirmed;
  final bool enabled;
  final Duration duration;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: widget.duration)..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _progress.reset();
          widget.onConfirmed();
        }
      });

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _start() {
    if (widget.enabled) _progress.forward(from: 0);
  }

  void _cancel() {
    if (_progress.isAnimating) _progress.reset();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = widget.enabled ? scheme.error : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      hint: widget.hint,
      child: GestureDetector(
        onTapDown: (_) => _start(),
        onTapUp: (_) => _cancel(),
        onTapCancel: _cancel,
        // The label and hint are announced by the Semantics above.
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _progress,
            builder: (context, _) => Container(
              height: 88,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color, width: 2),
              ),
              child: Stack(
                children: [
                  FractionallySizedBox(
                    widthFactor: _progress.value,
                    heightFactor: 1,
                    child: ColoredBox(color: color),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(widget.hint, style: TextStyle(color: scheme.onSurface)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
