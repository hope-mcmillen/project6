import 'package:flutter/material.dart';

/// Color tokens from docs/STYLE_GUIDE.md. Every text and background pair the
/// guide allows has at least 4.5:1 contrast.
abstract final class FitColors {
  static const paper = Color(0xFFEEEBE4);
  static const card = Color(0xFFFAF8F3);
  static const ink = Color(0xFF141414);
  static const muted = Color(0xFF5E5A54);
  static const hairline = Color(0xFFD9D4CA);
  static const raised = Color(0xFFE4E0D7);
  static const tomato = Color(0xFFE5432B);
  static const tomatoTint = Color(0xFFF9D3CB);
  static const cobalt = Color(0xFF2563C9);
  static const cobaltTint = Color(0xFFD9E5F8);
  static const sun = Color(0xFFF3CF2E);
  static const sunTint = Color(0xFFFBEFB8);
  static const error = Color(0xFFB42318);
  static const errorTint = Color(0xFFFBE4DF);
  static const success = Color(0xFF1F7A3A);
  static const successTint = Color(0xFFE1F0E3);
}

/// Dark-mode tokens from docs/STYLE_GUIDE.md.
abstract final class FitColorsDark {
  static const background = Color(0xFF161514);
  static const card = Color(0xFF211F1D);
  static const raised = Color(0xFF2E2B29);
  static const text = Color(0xFFEEEBE4);
  static const muted = Color(0xFFA8A39B);
  static const hairline = Color(0xFF3A3633);
  static const tomato = Color(0xFFEF5B41);
  static const tomatoTint = Color(0xFF4A2019);
  static const cobalt = Color(0xFF6E9BF2);
  static const cobaltTint = Color(0xFF1C2D4F);
  static const sunTint = Color(0xFF463B0E);
  static const error = Color(0xFFFF8A7A);
  static const success = Color(0xFF6FCF8A);
}

/// Corner radius for buttons, cards, tiles, and inputs.
const fitRadius = 18.0;

/// Border width for poster-style outlines: cards, tiles, and buttons.
const fitBorderWidth = 2.0;

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: FitColors.tomato,
  onPrimary: FitColors.ink,
  primaryContainer: FitColors.tomatoTint,
  onPrimaryContainer: FitColors.ink,
  secondary: FitColors.cobalt,
  onSecondary: Colors.white,
  secondaryContainer: FitColors.cobaltTint,
  onSecondaryContainer: FitColors.ink,
  tertiary: FitColors.sun,
  onTertiary: FitColors.ink,
  tertiaryContainer: FitColors.sunTint,
  onTertiaryContainer: FitColors.ink,
  error: FitColors.error,
  onError: Colors.white,
  errorContainer: FitColors.errorTint,
  onErrorContainer: FitColors.ink,
  surface: FitColors.paper,
  onSurface: FitColors.ink,
  onSurfaceVariant: FitColors.muted,
  surfaceContainerLowest: FitColors.card,
  surfaceContainerLow: FitColors.card,
  surfaceContainer: FitColors.card,
  surfaceContainerHigh: FitColors.raised,
  surfaceContainerHighest: FitColors.hairline,
  outline: FitColors.ink,
  outlineVariant: FitColors.hairline,
  inverseSurface: FitColors.ink,
  onInverseSurface: FitColors.paper,
  inversePrimary: FitColorsDark.tomato,
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: FitColorsDark.tomato,
  onPrimary: FitColors.ink,
  primaryContainer: FitColorsDark.tomatoTint,
  onPrimaryContainer: FitColorsDark.text,
  secondary: FitColorsDark.cobalt,
  onSecondary: FitColors.ink,
  secondaryContainer: FitColorsDark.cobaltTint,
  onSecondaryContainer: FitColorsDark.text,
  tertiary: FitColors.sun,
  onTertiary: FitColors.ink,
  tertiaryContainer: FitColorsDark.sunTint,
  onTertiaryContainer: FitColorsDark.text,
  error: FitColorsDark.error,
  onError: FitColors.ink,
  errorContainer: FitColorsDark.tomatoTint,
  onErrorContainer: FitColorsDark.text,
  surface: FitColorsDark.background,
  onSurface: FitColorsDark.text,
  onSurfaceVariant: FitColorsDark.muted,
  surfaceContainerLowest: FitColorsDark.card,
  surfaceContainerLow: FitColorsDark.card,
  surfaceContainer: FitColorsDark.card,
  surfaceContainerHigh: FitColorsDark.raised,
  surfaceContainerHighest: FitColorsDark.hairline,
  outline: FitColorsDark.text,
  outlineVariant: FitColorsDark.hairline,
  inverseSurface: FitColorsDark.text,
  onInverseSurface: FitColors.ink,
  inversePrimary: FitColors.tomato,
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

/// The app theme for [brightness], built from the style guide's tokens.
ThemeData buildAppTheme(Brightness brightness) {
  final scheme = brightness == Brightness.light ? _lightScheme : _darkScheme;
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = _textTheme(base.textTheme);
  final ink = BorderSide(color: scheme.outline, width: fitBorderWidth);
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(fitRadius),
  );
  final outlined = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(fitRadius),
    side: ink,
  );

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _buttonStyle(
        scheme,
        text,
        background: scheme.primary,
        foreground: scheme.onPrimary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _buttonStyle(
        scheme,
        text,
        background: scheme.surfaceContainerLowest,
        foreground: scheme.onSurface,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.onSurface,
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: rounded,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: scheme.onSurface),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: outlined,
      extendedTextStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
      side: BorderSide(color: scheme.outline, width: 1.5),
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fitRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fitRadius),
        borderSide: ink,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fitRadius),
        borderSide: BorderSide(color: scheme.error, width: fitBorderWidth),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fitRadius),
        borderSide: BorderSide(color: scheme.error, width: fitBorderWidth),
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: outlined,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      shape: outlined,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primary,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: scheme.onSurface)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: text.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.outlineVariant,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    listTileTheme: ListTileThemeData(iconColor: scheme.onSurface),
  );
}

/// Filled and outlined buttons share one shape: a 2px ink outline, radius 18.
ButtonStyle _buttonStyle(
  ColorScheme scheme,
  TextTheme text, {
  required Color background,
  required Color foreground,
}) {
  final disabledFill = scheme.onSurface.withValues(alpha: 0.08);
  final disabledText = scheme.onSurface.withValues(alpha: 0.38);
  return ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.disabled) ? disabledFill : background,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.disabled) ? disabledText : foreground,
    ),
    side: WidgetStateProperty.resolveWith(
      (states) => BorderSide(
        color: states.contains(WidgetState.disabled)
            ? scheme.outlineVariant
            : scheme.outline,
        width: fitBorderWidth,
      ),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(fitRadius)),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24, vertical: 17),
    ),
    elevation: const WidgetStatePropertyAll(0),
    textStyle: WidgetStatePropertyAll(
      text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

/// The guide's type scale. Display and headline styles use the heaviest
/// weight for the poster look; body text stays regular.
TextTheme _textTheme(TextTheme base) => base.copyWith(
  displaySmall: base.displaySmall?.copyWith(
    fontSize: 40,
    height: 44 / 40,
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
  ),
  headlineMedium: base.headlineMedium?.copyWith(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
  ),
  headlineSmall: base.headlineSmall?.copyWith(
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
  ),
  titleLarge: base.titleLarge?.copyWith(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
  ),
  titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
  bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 24 / 16),
  labelLarge: base.labelLarge?.copyWith(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
  ),
  bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 16 / 12),
);
