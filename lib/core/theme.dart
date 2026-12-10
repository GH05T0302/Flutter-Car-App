import 'package:flutter/material.dart';

/// "Windscreen sticker" design system: glass-white ground, navy ink, print blue,
/// red for overdue, amber for due soon. Archivo (variable: wght + wdth) everywhere.

const _family = 'Archivo';

// Archivo ships as one variable font whose default instance is SemiBold, so every
// style sets its axes explicitly instead of relying on FontWeight alone.
TextStyle archivo(double size, int weight,
    {double width = 100, double? height, double spacing = 0}) {
  return TextStyle(
    fontFamily: _family,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: [
      FontVariation('wght', weight.toDouble()),
      FontVariation('wdth', width),
    ],
  );
}

TextTheme _textTheme(Color ink, Color muted) {
  final t = TextTheme(
    displaySmall: archivo(40, 800, width: 88, height: 1.05, spacing: -0.8),
    headlineLarge: archivo(32, 750, width: 90, height: 1.1, spacing: -0.5),
    headlineMedium: archivo(28, 700, width: 92, height: 1.15, spacing: -0.3),
    headlineSmall: archivo(24, 700, height: 1.2, spacing: -0.2),
    titleLarge: archivo(20, 650, height: 1.25),
    titleMedium: archivo(16, 600, height: 1.3, spacing: 0.1),
    titleSmall: archivo(14, 600, height: 1.3, spacing: 0.1),
    bodyLarge: archivo(16, 400, height: 1.45),
    bodyMedium: archivo(14, 400, height: 1.45),
    bodySmall: archivo(12, 400, height: 1.4),
    labelLarge: archivo(14, 600, spacing: 0.2),
    labelMedium: archivo(12, 600, spacing: 0.3),
    labelSmall: archivo(11, 600, spacing: 0.4),
  );
  return t.apply(bodyColor: ink, displayColor: ink);
}

/// Small printed caps label, as on the garage sticker ("NEXT SERVICE DUE", "VEHICLE").
TextStyle printLabel(BuildContext context, {Color? color}) =>
    archivo(11, 650, width: 78, spacing: 1.4).copyWith(
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant);

/// Status colours beyond the Material roles.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  final Color soon, onSoon, soonContainer, onSoonContainer;
  final Color stickerFace, stickerRule;
  // Printed band inks: the same physical colours in light and dark.
  static const bandBlue = Color(0xFF1E5BD8), bandRed = Color(0xFFC8372A);
  const StatusColors({
    required this.soon,
    required this.onSoon,
    required this.soonContainer,
    required this.onSoonContainer,
    required this.stickerFace,
    required this.stickerRule,
  });

  @override
  StatusColors copyWith() => this;
  @override
  StatusColors lerp(StatusColors? other, double t) => other ?? this;
}

extension StatusColorsX on BuildContext {
  StatusColors get status => Theme.of(this).extension<StatusColors>()!;
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF1E5BD8),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFDCE6FB),
  onPrimaryContainer: Color(0xFF0B2C70),
  secondary: Color(0xFF0F1B2D),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFDDE4EE),
  onSecondaryContainer: Color(0xFF0F1B2D),
  tertiary: Color(0xFF8A5A00),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFCEBC7),
  onTertiaryContainer: Color(0xFF3D2700),
  error: Color(0xFFC8372A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFBE1DD),
  onErrorContainer: Color(0xFF5C120A),
  surface: Color(0xFFF4F6F8),
  onSurface: Color(0xFF0F1B2D),
  onSurfaceVariant: Color(0xFF4B5A70),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFEEF1F5),
  surfaceContainer: Color(0xFFE8ECF1),
  surfaceContainerHigh: Color(0xFFE1E6ED),
  surfaceContainerHighest: Color(0xFFD9E0E8),
  outline: Color(0xFF8592A6),
  outlineVariant: Color(0xFFD3DAE4),
  inverseSurface: Color(0xFF1A2638),
  onInverseSurface: Color(0xFFEDF1F6),
  inversePrimary: Color(0xFF7AA2FF),
  shadow: Color(0xFF0F1B2D),
  scrim: Color(0xFF000000),
  surfaceTint: Color(0x00000000),
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF7AA2FF),
  onPrimary: Color(0xFF08245F),
  primaryContainer: Color(0xFF1A3C8F),
  onPrimaryContainer: Color(0xFFDCE6FB),
  secondary: Color(0xFFC9D3E2),
  onSecondary: Color(0xFF0F1B2D),
  secondaryContainer: Color(0xFF26334D),
  onSecondaryContainer: Color(0xFFE8EDF5),
  tertiary: Color(0xFFF2B544),
  onTertiary: Color(0xFF3D2700),
  tertiaryContainer: Color(0xFF4A3300),
  onTertiaryContainer: Color(0xFFFCEBC7),
  error: Color(0xFFFF8A7E),
  onError: Color(0xFF4A0B05),
  errorContainer: Color(0xFF6B1A12),
  onErrorContainer: Color(0xFFFBE1DD),
  surface: Color(0xFF0B1220),
  onSurface: Color(0xFFE8EDF5),
  onSurfaceVariant: Color(0xFFA7B3C6),
  surfaceContainerLowest: Color(0xFF070C17),
  surfaceContainerLow: Color(0xFF101828),
  surfaceContainer: Color(0xFF131C2E),
  surfaceContainerHigh: Color(0xFF1B2740),
  surfaceContainerHighest: Color(0xFF23304A),
  outline: Color(0xFF66748C),
  outlineVariant: Color(0xFF2A3650),
  inverseSurface: Color(0xFFE8EDF5),
  onInverseSurface: Color(0xFF1A2638),
  inversePrimary: Color(0xFF1E5BD8),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  surfaceTint: Color(0x00000000),
);

ThemeData _build(ColorScheme c, StatusColors s) {
  final text = _textTheme(c.onSurface, c.onSurfaceVariant);
  final fieldRadius = BorderRadius.circular(12);
  return ThemeData(
    useMaterial3: true,
    colorScheme: c,
    textTheme: text,
    fontFamily: _family,
    scaffoldBackgroundColor: c.surface,
    extensions: [s],
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: c.surface,
      foregroundColor: c.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: c.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.outlineVariant),
      ),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: text.titleMedium,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
      iconColor: c.onSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    ),
    dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1, thickness: 1),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: c.shadow.withValues(alpha: 0.35),
      position: PopupMenuPosition.under,
      menuPadding: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.7)),
      ),
      labelTextStyle: WidgetStatePropertyAll(text.bodyLarge),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: fieldRadius),
      enabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius, borderSide: BorderSide(color: c.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius, borderSide: BorderSide(color: c.primary, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius, borderSide: BorderSide(color: c.error)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius, borderSide: BorderSide(color: c.error, width: 2)),
      labelStyle: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
      floatingLabelStyle: text.bodyMedium?.copyWith(color: c.primary),
      hintStyle: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
        side: BorderSide(color: c.outline),
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: text.labelLarge),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.primary,
      foregroundColor: c.onPrimary,
      extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surfaceContainerLow,
      indicatorColor: c.secondaryContainer,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => text.labelMedium?.copyWith(
          color: states.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant)),
    ),
    chipTheme: ChipThemeData(
      labelStyle: text.labelLarge,
      side: BorderSide(color: c.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverseSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceContainerLowest,
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    ),
  );
}

final lightTheme = _build(
  _light,
  const StatusColors(
    soon: Color(0xFF8A5A00),
    onSoon: Color(0xFFFFFFFF),
    soonContainer: Color(0xFFFCEBC7),
    onSoonContainer: Color(0xFF3D2700),
    stickerFace: Color(0xFFFFFFFF),
    stickerRule: Color(0xFFC7D3EA),
  ),
);

final darkTheme = _build(
  _dark,
  const StatusColors(
    soon: Color(0xFFF2B544),
    onSoon: Color(0xFF3D2700),
    soonContainer: Color(0xFF4A3300),
    onSoonContainer: Color(0xFFFCEBC7),
    stickerFace: Color(0xFF16213A),
    stickerRule: Color(0xFF2E3D5E),
  ),
);
