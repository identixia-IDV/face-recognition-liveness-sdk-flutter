import 'package:flutter/material.dart';

/// Design tokens and Material 3 themes for the Identixia Face SDK demo.
///
/// These reproduce the look of the native Android app (the published
/// `facesdk-ui` package) so the Flutter demo reads as the same product:
/// the Identixia blue, an off-white canvas, flat outlined cards and a
/// green "ready" accent. Both a light and a dark scheme are provided and
/// the app follows the system setting.
class FaceSdkTheme {
  FaceSdkTheme._();

  // Brand + canvas, matching the native res/values colors.xml.
  static const Color brand = Color(0xFF2456EE);
  static const Color canvasLight = Color(0xFFFAFAF7);
  static const Color canvasDark = Color(0xFF101815);

  /// Horizontal gutter used by every scrolling screen.
  static const double gutter = 20;

  // ---- Light ------------------------------------------------------------

  static const ColorScheme _light = ColorScheme(
    brightness: Brightness.light,
    primary: brand,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDDE6FF),
    onPrimaryContainer: Color(0xFF0A2A7A),
    secondary: Color(0xFF1E9E6A), // positive / "ready" green
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCFF3E2),
    onSecondaryContainer: Color(0xFF0A3D28),
    tertiary: Color(0xFF8A5BE0),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFEADDFF),
    onTertiaryContainer: Color(0xFF2A1060),
    error: Color(0xFFC0362C),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE0DC),
    onErrorContainer: Color(0xFF5A140E),
    surface: canvasLight,
    onSurface: Color(0xFF141A22),
    onSurfaceVariant: Color(0xFF5A6472),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F3EE),
    surfaceContainer: Color(0xFFECECE6),
    surfaceContainerHigh: Color(0xFFE6E6DF),
    surfaceContainerHighest: Color(0xFFE0E0D9),
    outline: Color(0xFFC3C7CE),
    outlineVariant: Color(0xFFE2E4E2),
    inverseSurface: Color(0xFF2B312F),
    onInverseSurface: Color(0xFFF2F2EC),
    inversePrimary: Color(0xFFA9C0FF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: brand,
  );

  // ---- Dark -------------------------------------------------------------

  static const ColorScheme _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA9C0FF),
    onPrimary: Color(0xFF092466),
    primaryContainer: Color(0xFF1B3C9E),
    onPrimaryContainer: Color(0xFFDCE6FF),
    secondary: Color(0xFF6FD3A6),
    onSecondary: Color(0xFF06331F),
    secondaryContainer: Color(0xFF0F5236),
    onSecondaryContainer: Color(0xFFCFF3E2),
    tertiary: Color(0xFFCBB2FF),
    onTertiary: Color(0xFF34156B),
    tertiaryContainer: Color(0xFF4A2E8C),
    onTertiaryContainer: Color(0xFFEADDFF),
    error: Color(0xFFFFB4A9),
    onError: Color(0xFF5A140E),
    errorContainer: Color(0xFF7A241C),
    onErrorContainer: Color(0xFFFBE0DC),
    surface: canvasDark,
    onSurface: Color(0xFFE6EAE8),
    onSurfaceVariant: Color(0xFFA8B2AE),
    surfaceContainerLowest: Color(0xFF0B120F),
    surfaceContainerLow: Color(0xFF161E1A),
    surfaceContainer: Color(0xFF1B2420),
    surfaceContainerHigh: Color(0xFF212B26),
    surfaceContainerHighest: Color(0xFF2A352F),
    outline: Color(0xFF3A443F),
    outlineVariant: Color(0xFF2A332E),
    inverseSurface: Color(0xFFE6EAE8),
    onInverseSurface: Color(0xFF1B2420),
    inversePrimary: brand,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0xFFA9C0FF),
  );

  static ThemeData light() => _build(_light);
  static ThemeData dark() => _build(_dark);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
    );

    const shapes = <double>[10, 14, 20];
    return base.copyWith(
      textTheme: _typography(base.textTheme, scheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: _typography(base.textTheme, scheme).titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(shapes[2])),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(shapes[1])),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(shapes[1])),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes[1]),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes[1]),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes[1]),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(shapes[1])),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
    );
  }

  static TextTheme _typography(TextTheme base, ColorScheme scheme) {
    return base
        .copyWith(
          headlineMedium: base.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.1,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.15,
          ),
          titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );
  }
}

/// Shared corner radii, matching `MaterialTheme.shapes` on the native side.
class AppShapes {
  AppShapes._();
  static const double small = 10;
  static const double medium = 14;
  static const double large = 20;
}
