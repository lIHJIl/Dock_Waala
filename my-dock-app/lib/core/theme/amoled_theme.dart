import 'package:material_ui/material_ui.dart';

/// AMOLED-first theme configuration for Dock Waala.
/// Uses true #000000 black background so OLED subpixels remain off.
class AmoledTheme {
  static const Color canvasBlack = Color(0xFF000000);

  static const Map<String, Color> accentPresets = {
    'Pure White': Color(0xFFFFFFFF),
    'Warm Amber': Color(0xFFFFB300),
    'Cyan': Color(0xFF00E5FF),
    'Emerald': Color(0xFF00E676),
    'Crimson': Color(0xFFFF5252),
  };

  final Color accentColor;
  final double dimOpacity;

  const AmoledTheme({
    this.accentColor = const Color(0xFFFFFFFF),
    this.dimOpacity = 1.0,
  });

  Color get effectiveAccent => accentColor.withValues(alpha: dimOpacity.clamp(0.2, 1.0));

  Color get subtleText => accentColor.withValues(alpha: (0.65 * dimOpacity).clamp(0.15, 0.7));

  Color get hairlineBorder => accentColor.withValues(alpha: (0.22 * dimOpacity).clamp(0.08, 0.3));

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
