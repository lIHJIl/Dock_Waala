import 'dart:math';
import 'package:material_ui/material_ui.dart';

enum ClockAlignment { left, center, right }

/// AMOLED-first theme configuration for Dock Waala.
/// Uses true #000000 black background so OLED subpixels remain off.
class AmoledTheme {
  static const Color canvasBlack = Color(0xFF000000);
  static const Color railSurface = Color(0xFF070707);

  static const Map<String, Color> accentPresets = {
    'Pure White': Color(0xFFFFFFFF),
    'Warm Amber': Color(0xFFFFB300),
    'Cyan': Color(0xFF00E5FF),
    'Emerald': Color(0xFF00E676),
    'Crimson': Color(0xFFFF5252),
  };

  static const Map<String, List<Color>> paletteCategories = {
    'Soft': [
      Color(0xFFE8F5E9),
      Color(0xFFE0F7FA),
      Color(0xFFE3F2FD),
      Color(0xFFEDE7F6),
      Color(0xFFFCE4EC),
      Color(0xFFFFF3E0),
    ],
    'Pastels': [
      Color(0xFFA5D6A7),
      Color(0xFF80CBC4),
      Color(0xFF90CAF9),
      Color(0xFFB39DDB),
      Color(0xFFF48FB1),
      Color(0xFFFFCC80),
    ],
    'Saturated': [
      Color(0xFF4CAF50),
      Color(0xFF009688),
      Color(0xFF2196F3),
      Color(0xFF673AB7),
      Color(0xFFE91E63),
      Color(0xFFFF9800),
    ],
    'Neon': [
      Color(0xFF00E5FF),
      Color(0xFF76FF03),
      Color(0xFFFFEA00),
      Color(0xFFFF4081),
      Color(0xFFFF5252),
      Color(0xFF448AFF),
    ],
  };

  static const List<(String, String?)> fontOptions = [
    ('System Sans', null),
    ('Space Grotesk', 'SpaceGrotesk'),
    ('JetBrains Mono', 'JetBrainsMono'),
    ('Bebas Neue', 'BebasNeue'),
    ('Silkscreen', 'Silkscreen'),
    ('Fraunces', 'Fraunces'),
  ];

  final Color accentColor;
  final Color secondaryAccent;
  final double dimOpacity;
  final String? fontFamily;
  final ClockAlignment alignment;

  const AmoledTheme({
    this.accentColor = const Color(0xFFFFFFFF),
    this.secondaryAccent = const Color(0xFFA0A0A0),
    this.dimOpacity = 1.0,
    this.fontFamily,
    this.alignment = ClockAlignment.center,
  });

  double get _clampedDim => dimOpacity.clamp(0.25, 1.0);

  double get clampedDim => _clampedDim;

  Alignment get fittedAlignment {
    switch (alignment) {
      case ClockAlignment.left:
        return Alignment.centerLeft;
      case ClockAlignment.center:
        return Alignment.center;
      case ClockAlignment.right:
        return Alignment.centerRight;
    }
  }

  Color get effectiveAccent => accentColor.withValues(alpha: _clampedDim);

  Color get effectivePrimary => effectiveAccent;

  Color get effectiveSecondary => secondaryAccent.withValues(alpha: _clampedDim);

  Color get subtleText =>
      secondaryAccent.withValues(alpha: (0.82 * _clampedDim).clamp(0.22, 0.82));

  Color get hairlineBorder =>
      accentColor.withValues(alpha: (0.18 * _clampedDim).clamp(0.08, 0.28));

  CrossAxisAlignment get crossAxisAlignment {
    switch (alignment) {
      case ClockAlignment.left:
        return CrossAxisAlignment.start;
      case ClockAlignment.center:
        return CrossAxisAlignment.center;
      case ClockAlignment.right:
        return CrossAxisAlignment.end;
    }
  }

  TextAlign get textAlign {
    switch (alignment) {
      case ClockAlignment.left:
        return TextAlign.left;
      case ClockAlignment.center:
        return TextAlign.center;
      case ClockAlignment.right:
        return TextAlign.right;
    }
  }

  static List<Color> get _vibrantPaletteColors => [
        ...paletteCategories['Pastels']!,
        ...paletteCategories['Saturated']!,
        ...paletteCategories['Neon']!,
      ];

  static String colorToHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  static Color hexToColor(String hex, {Color fallback = const Color(0xFFFFFFFF)}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length != 6) return fallback;
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed == null) return fallback;
    return Color(parsed);
  }

  /// Picks a distinct dual-tone color pair from vibrant AMOLED palettes
  /// (Pastels, Saturated, Neon — excluding washed-out Soft off-whites).
  static (Color primary, Color secondary) randomDualTonePair([Random? rng]) {
    final r = rng ?? Random();
    final pool = _vibrantPaletteColors;
    final pIdx = r.nextInt(pool.length);
    final pHue = pIdx % 6;
    final sHue = (pHue + 1 + r.nextInt(5)) % 6;
    final sRow = r.nextInt(pool.length ~/ 6);
    final sIdx = sRow * 6 + sHue;
    return (pool[pIdx], pool[sIdx]);
  }

  /// Deterministic date-seeded dual-tone pair for "Refresh color daily".
  static (Color primary, Color secondary) dailyDualTonePair(DateTime date) {
    final seed = date.year * 100003 + date.month * 1009 + date.day * 37;
    return randomDualTonePair(Random(seed));
  }

  static ThemeData materialTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: canvasBlack,
      colorScheme: const ColorScheme.dark(
        surface: canvasBlack,
        primary: Color(0xFFFFFFFF),
      ),
      useMaterial3: true,
    );
  }
}
