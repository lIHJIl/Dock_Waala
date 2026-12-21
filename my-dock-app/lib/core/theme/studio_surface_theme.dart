import 'package:material_ui/material_ui.dart';
import 'amoled_theme.dart';

/// Controlled-chroma dark surface token system for Dock Waala's configuration
/// and navigation chrome (`CustomizationStudio`, `HomePagesEditor`,
/// `_FaceGridPickerDialog`, and `StandbyScreen` floating toolbar).
///
/// Always seeded from opaque `globalTheme.accentColor` (immune to `dimOpacity`
/// and per-face overrides), while keeping `#000000` strictly inside clock
/// preview bezels and mini thumbnails.
@immutable
class StudioSurfaceTheme {
  final Color canvas;
  final Color rail;
  final Color card;
  final Color track;
  final Color swatchWell;
  final Color previewBezel;
  final Color activeFill;
  final Color activeForeground;
  final Color activeBorder;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;

  const StudioSurfaceTheme({
    required this.canvas,
    required this.rail,
    required this.card,
    required this.track,
    required this.swatchWell,
    required this.previewBezel,
    required this.activeFill,
    required this.activeForeground,
    required this.activeBorder,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
  });

  static int? _cachedKey;
  static StudioSurfaceTheme? _cachedTheme;

  static const Color _neutralCanvas = Color(0xFF0F1115);
  static const Color _neutralRail = Color(0xFF171A20);
  static const Color _neutralCard = Color(0xFF1E222B);
  static const Color _neutralTrack = Color(0xFF272C36);

  /// Generates (and memoizes) a controlled `tonalSpot` dark surface palette.
  factory StudioSurfaceTheme.fromAmoled(
    AmoledTheme globalTheme,
    BuildContext context,
  ) {
    final highContrast = MediaQuery.highContrastOf(context);
    final opaqueSeed = globalTheme.accentColor.withValues(alpha: 1.0);
    final key = Object.hash(opaqueSeed.toARGB32(), highContrast);
    if (_cachedKey == key && _cachedTheme != null) {
      return _cachedTheme!;
    }

    final scheme = ColorScheme.fromSeed(
      seedColor: opaqueSeed,
      brightness: Brightness.dark,
      dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
    );

    // Blend surface tiers toward neutral slate (~42% scheme tint) so yellow/neon
    // seeds never turn muddy olive and white seeds get crisp slate separation.
    final canvas = highContrast
        ? Colors.black
        : Color.lerp(_neutralCanvas, scheme.surfaceContainerLowest, 0.42)!;
    final rail = Color.lerp(_neutralRail, scheme.surfaceContainerLow, 0.42)!;
    final card = Color.lerp(_neutralCard, scheme.surfaceContainer, 0.42)!;
    final track = Color.lerp(_neutralTrack, scheme.surfaceContainerHigh, 0.42)!;

    final result = StudioSurfaceTheme(
      canvas: canvas,
      rail: rail,
      card: card,
      track: track,
      swatchWell: const Color(0xFF121214),
      previewBezel: AmoledTheme.canvasBlack,
      activeFill: scheme.primaryContainer,
      activeForeground: scheme.onPrimaryContainer,
      activeBorder:
          highContrast ? scheme.primary : scheme.primary.withValues(alpha: 0.72),
      cardBorder: highContrast
          ? scheme.outline
          : scheme.outlineVariant.withValues(alpha: 0.55),
      textPrimary: scheme.onSurface,
      textSecondary: scheme.onSurfaceVariant,
      accent: scheme.primary,
    );

    _cachedKey = key;
    _cachedTheme = result;
    return result;
  }
}
