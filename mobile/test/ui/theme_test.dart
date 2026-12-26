import 'dart:math';

import 'package:disaster_mesh/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final (name, theme) in [('dark', AppTheme.dark()), ('light', AppTheme.light())]) {
    test('$name theme: text and icons are readable on their backgrounds', () {
      final s = theme.colorScheme;
      final pairs = {
        'selected navigation icon': (
          s.onSecondaryContainer,
          theme.navigationBarTheme.indicatorColor!,
        ),
        'selected segment': (s.onSecondaryContainer, s.secondaryContainer),
        'avatar': (s.onPrimaryContainer, s.surfaceContainerHighest),
        'primary container': (s.onPrimaryContainer, s.primaryContainer),
        'primary button': (s.onPrimary, s.primary),
        'emergency button': (s.onError, s.error),
        'body text': (s.onSurface, s.surface),
        'secondary text': (s.onSurfaceVariant, s.surface),
      };
      for (final MapEntry(:key, value: (fg, bg)) in pairs.entries) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: key);
      }
    });
  }
}
