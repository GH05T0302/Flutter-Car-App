import 'package:flutter/material.dart';

/// "The Owner's Brochure": neutral showroom ground, white grouped sections, near-black ink,
/// and one named paint per car. Archivo set wide and light for numbers and titles.

const _family = 'Archivo';

// Archivo ships as one variable font whose default instance is SemiBold, so every
// style sets its axes explicitly instead of relying on FontWeight alone.
TextStyle archivo(double size, int weight, {double width = 100, double? height, double spacing = 0}) {
  return TextStyle(
    fontFamily: _family,
    fontSize: size,
    height: height,
    // Material's split. The text engine's layout cache ignores this setting, so mixing
    // proportional and even styles made the same words sit at different heights run to run.
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: spacing,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontFeatures: const [FontFeature.tabularFigures()], // numbers line up in every list
    fontVariations: [FontVariation('wght', weight.toDouble()), FontVariation('wdth', width)],
  );
}

TextTheme _textTheme(Color ink) {
  final t = TextTheme(
    // Expanded and light: the brochure's spec figures and large titles.
    displayLarge: archivo(64, 300, width: 125, height: 1.0, spacing: -2),
    displayMedium: archivo(44, 300, width: 125, height: 1.05, spacing: -1.2),
    displaySmall: archivo(34, 300, width: 125, height: 1.1, spacing: -0.6),
    headlineLarge: archivo(30, 400, width: 125, height: 1.15, spacing: -0.5),
    headlineMedium: archivo(26, 400, width: 122, height: 1.2, spacing: -0.4),
    headlineSmall: archivo(21, 500, width: 115, height: 1.25, spacing: -0.2),
    titleLarge: archivo(19, 600, height: 1.3),
    titleMedium: archivo(16.5, 500, height: 1.35),
    titleSmall: archivo(14.5, 600, height: 1.3),
    bodyLarge: archivo(16.5, 400, height: 1.45),
    bodyMedium: archivo(14.5, 400, height: 1.45),
    bodySmall: archivo(12.5, 400, height: 1.4),
    labelLarge: archivo(15, 600, spacing: 0.1),
    labelMedium: archivo(13, 500, spacing: 0.1),
    labelSmall: archivo(11.5, 500, spacing: 0.2),
  );
  return t.apply(bodyColor: ink, displayColor: ink);
}

/// The quiet sentence-case label above a group of fields or a grouped list ("Car", "Account").
TextStyle groupLabel(BuildContext context, {Color? color}) => archivo(13, 500, spacing: 0.1)
    .copyWith(color: color ?? Theme.of(context).colorScheme.onSurfaceVariant);

/// A car's paint: its one colour, used only for its lead card, its swatch and its selected state.
typedef CarPaint = ({String name, Color color});

const List<CarPaint> paints = [
  (name: 'Abyss Blue', color: Color(0xFF1F3A5F)),
  (name: 'Moss', color: Color(0xFF3D5A48)),
  (name: 'Graphite', color: Color(0xFF3A3E45)),
  (name: 'Glacier', color: Color(0xFF41657A)),
  (name: 'Aubergine', color: Color(0xFF4E3A52)),
  (name: 'Bronze', color: Color(0xFF6B5230)),
];

/// Status colours beyond the Material roles: amber means due within the lead time, nothing else.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  final Color soon, onSoon, soonContainer, onSoonContainer;
  const StatusColors({
    required this.soon,
    required this.onSoon,
    required this.soonContainer,
    required this.onSoonContainer,
  });

  @override
  StatusColors copyWith() => this;
  @override
  StatusColors lerp(StatusColors? other, double t) => other ?? this;
}

extension StatusColorsX on BuildContext {
  StatusColors get status => Theme.of(this).extension<StatusColors>()!;
}

/// One theme's colours for one brightness. Everything else in the scheme is derived from these.
typedef _Tone = ({Color ground, Color section, Color ink, Color muted, Color hairline});

/// The four themes the owner can choose from, each finished in light and dark.
const themeNames = ['Showroom', 'Stone', 'Glacier', 'Midnight'];

const Map<String, ({_Tone light, _Tone dark})> _tones = {
  'Showroom': (
    light: (ground: Color(0xFFF2F3F5), section: Color(0xFFFFFFFF), ink: Color(0xFF15171A), muted: Color(0xFF5C636D), hairline: Color(0xFFE1E3E7)),
    dark: (ground: Color(0xFF0E0F11), section: Color(0xFF1A1B1E), ink: Color(0xFFF2F3F5), muted: Color(0xFF9EA4AD), hairline: Color(0xFF2C2E33)),
  ),
  'Stone': (
    light: (ground: Color(0xFFEEECE9), section: Color(0xFFFBFAF9), ink: Color(0xFF2A211C), muted: Color(0xFF675E57), hairline: Color(0xFFE2DED9)),
    dark: (ground: Color(0xFF12100E), section: Color(0xFF1F1C19), ink: Color(0xFFF1EDE8), muted: Color(0xFFA99F96), hairline: Color(0xFF302B27)),
  ),
  'Glacier': (
    light: (ground: Color(0xFFE5EDF1), section: Color(0xFFFFFFFF), ink: Color(0xFF142634), muted: Color(0xFF526371), hairline: Color(0xFFDAE3E9)),
    dark: (ground: Color(0xFF0B1116), section: Color(0xFF162029), ink: Color(0xFFEAF1F5), muted: Color(0xFF95A7B4), hairline: Color(0xFF26323C)),
  ),
  'Midnight': (
    light: (ground: Color(0xFFE8EAF3), section: Color(0xFFFFFFFF), ink: Color(0xFF1B2147), muted: Color(0xFF575C78), hairline: Color(0xFFDFE1EB)),
    dark: (ground: Color(0xFF0A0C18), section: Color(0xFF151A2E), ink: Color(0xFFE9EBF7), muted: Color(0xFF999EBB), hairline: Color(0xFF262B44)),
  ),
};

ColorScheme _scheme(_Tone t, Brightness b) {
  final dark = b == Brightness.dark;
  Color mix(double k) => Color.lerp(t.ground, t.ink, k)!; // ground stepped toward ink
  return ColorScheme(
    brightness: b,
    primary: t.ink,
    onPrimary: t.ground,
    primaryContainer: mix(0.10),
    onPrimaryContainer: t.ink,
    secondary: t.muted,
    onSecondary: t.ground,
    secondaryContainer: mix(dark ? 0.16 : 0.08),
    onSecondaryContainer: t.ink,
    tertiary: dark ? const Color(0xFFF0B44C) : const Color(0xFF9A6200),
    onTertiary: dark ? const Color(0xFF3D2700) : const Color(0xFFFFFFFF),
    tertiaryContainer: dark ? const Color(0xFF4A3300) : const Color(0xFFFBEBCB),
    onTertiaryContainer: dark ? const Color(0xFFFBEBCB) : const Color(0xFF3D2700),
    error: dark ? const Color(0xFFFF7A6E) : const Color(0xFFC4342B),
    onError: dark ? const Color(0xFF4A0B05) : const Color(0xFFFFFFFF),
    errorContainer: dark ? const Color(0xFF5A1A14) : const Color(0xFFFBE3E0),
    onErrorContainer: dark ? const Color(0xFFFFDAD5) : const Color(0xFF5C120A),
    surface: t.ground,
    onSurface: t.ink,
    onSurfaceVariant: t.muted,
    // Grouped sections: white on the light ground, lifted above the night ground.
    surfaceContainerLowest: t.section,
    surfaceContainerLow: mix(0.03),
    surfaceContainer: mix(0.05),
    surfaceContainerHigh: mix(dark ? 0.12 : 0.07),
    surfaceContainerHighest: mix(dark ? 0.16 : 0.10),
    outline: mix(0.45),
    outlineVariant: t.hairline,
    inverseSurface: mix(0.88),
    onInverseSurface: t.ground,
    inversePrimary: mix(0.25),
    shadow: dark ? const Color(0xFF000000) : t.ink,
    scrim: const Color(0xFF000000),
    surfaceTint: const Color(0x00000000),
  );
}

ThemeData _build(ColorScheme c, StatusColors s) {
  final text = _textTheme(c.onSurface);
  final field = BorderRadius.circular(12);
  final button = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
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
    // Grouped sections: white on the showroom ground, no borders, no shadows.
    cardTheme: CardThemeData(
      color: c.surfaceContainerLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: text.titleMedium,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
      iconColor: c.onSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    ),
    dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1, thickness: 1),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: c.shadow.withValues(alpha: 0.3),
      position: PopupMenuPosition.under,
      menuPadding: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelTextStyle: WidgetStatePropertyAll(text.bodyLarge),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceContainerLowest,
      // Underline borders keep the floating label inside the filled field instead of on its edge.
      border: UnderlineInputBorder(borderRadius: field, borderSide: BorderSide.none),
      enabledBorder: UnderlineInputBorder(borderRadius: field, borderSide: BorderSide.none),
      focusedBorder: UnderlineInputBorder(borderRadius: field, borderSide: BorderSide(color: c.primary, width: 1.5)),
      errorBorder: UnderlineInputBorder(borderRadius: field, borderSide: BorderSide(color: c.error)),
      focusedErrorBorder: UnderlineInputBorder(borderRadius: field, borderSide: BorderSide(color: c.error, width: 1.5)),
      labelStyle: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
      floatingLabelStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
      hintStyle: text.bodyLarge?.copyWith(color: c.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: button,
        textStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: button,
        foregroundColor: c.onSurface,
        textStyle: text.labelLarge,
        side: BorderSide(color: c.outline.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
          minimumSize: const Size(48, 48), foregroundColor: c.onSurface, textStyle: text.labelLarge),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.primary,
      foregroundColor: c.onPrimary,
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      extendedTextStyle: text.labelLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.secondaryContainer,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => text.labelSmall?.copyWith(
          color: states.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant)),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? c.onSurface : c.onSurfaceVariant)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? c.primary : c.surfaceContainerHigh),
        foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? c.onPrimary : c.onSurface),
        textStyle: WidgetStatePropertyAll(text.labelLarge),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      ),
    ),
    chipTheme: ChipThemeData(
      labelStyle: text.labelLarge,
      backgroundColor: c.surfaceContainerLowest,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverseSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
    ),
  );
}

const _lightStatus = StatusColors(
  soon: Color(0xFF9A6200),
  onSoon: Color(0xFFFFFFFF),
  soonContainer: Color(0xFFFBEBCB),
  onSoonContainer: Color(0xFF3D2700),
);
const _darkStatus = StatusColors(
  soon: Color(0xFFF0B44C),
  onSoon: Color(0xFF3D2700),
  soonContainer: Color(0xFF4A3300),
  onSoonContainer: Color(0xFFFBEBCB),
);

/// The named theme in one brightness; an unknown name falls back to Showroom.
ThemeData appTheme(String name, Brightness b) {
  final tones = _tones[name] ?? _tones['Showroom']!;
  final dark = b == Brightness.dark;
  return _build(_scheme(dark ? tones.dark : tones.light, b), dark ? _darkStatus : _lightStatus);
}

/// A theme's swatch colours for the picker: (ground, section, ink) in that brightness.
List<Color> themeSwatch(String name, Brightness b) {
  final t = b == Brightness.dark ? _tones[name]!.dark : _tones[name]!.light;
  return [t.ground, t.section, t.ink];
}

final lightTheme = appTheme('Showroom', Brightness.light);
final darkTheme = appTheme('Showroom', Brightness.dark);
