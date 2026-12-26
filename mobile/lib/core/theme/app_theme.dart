import 'package:material_ui/material_ui.dart';

/// Palette from the product specification. Emergency red is reserved for
/// emergency actions and critical warnings.
abstract final class AppColors {
  static const background = Color(0xFF0B1412);
  static const surface = Color(0xFF16231F);
  static const surfaceHigh = Color(0xFF1E2F2A);
  static const primary = Color(0xFF22C55E);
  static const emergency = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);
  static const text = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const outline = Color(0xFF2B3F39);
}

abstract final class AppTheme {
  static ThemeData dark() => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: Color(0xFF04210F),
      // Container roles must be set: left out, they fall back to the solid
      // roles and make selected icons unreadable on tinted backgrounds.
      primaryContainer: Color(0xFF14432A),
      onPrimaryContainer: Color(0xFFBBF7D0),
      secondary: AppColors.warning,
      onSecondary: Color(0xFF2A1A00),
      secondaryContainer: Color(0xFF14432A),
      onSecondaryContainer: Color(0xFFBBF7D0),
      error: AppColors.emergency,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.outline,
      outlineVariant: AppColors.outline,
      surfaceContainerHighest: AppColors.surfaceHigh,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainer: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
    ),
    scaffold: AppColors.background,
  );

  static ThemeData light() => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF15803D),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD1EBDA),
      onPrimaryContainer: Color(0xFF14532D),
      secondary: Color(0xFFB45309),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD1EBDA),
      onSecondaryContainer: Color(0xFF14532D),
      error: Color(0xFFB91C1C),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF475569),
      outline: Color(0xFFCBD5E1),
      outlineVariant: Color(0xFFE2E8F0),
      surfaceContainerHighest: Color(0xFFE9EFEC),
      surfaceContainerHigh: Color(0xFFEFF4F1),
      surfaceContainer: Colors.white,
      surfaceContainerLow: Colors.white,
    ),
    scaffold: const Color(0xFFF4F7F5),
  );

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
    );
    const minButton = Size(64, 52);
    return base.copyWith(
      // Few and short animations: less distraction, less battery.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
      splashFactory: NoSplash.splashFactory,
      textTheme: base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButton,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButton,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      listTileTheme: ListTileThemeData(iconColor: scheme.onSurfaceVariant, minVerticalPadding: 12),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
