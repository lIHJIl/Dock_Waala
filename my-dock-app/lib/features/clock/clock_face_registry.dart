import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'analog_dial_clock.dart';
import 'bold_condensed_clock.dart';
import 'flip_clock.dart';
import 'liquid_glass_clock.dart';
import 'material_expressive_clock.dart';
import 'minimal_digital_clock.dart';
import 'pixel_matrix_clock.dart';

typedef ClockFaceBuilder = Widget Function(
  AmoledTheme theme,
  bool is24Hour,
  bool showSeconds,
);

/// Metadata and builder for a single Dock Waala clock face.
class ClockFaceDescriptor {
  final String id;
  final String name;
  final ClockFaceBuilder builder;

  const ClockFaceDescriptor({
    required this.id,
    required this.name,
    required this.builder,
  });
}

/// Central registry of all available AMOLED clock faces.
class ClockFaceRegistry {
  static final List<ClockFaceDescriptor> faces = [
    ClockFaceDescriptor(
      id: 'minimal_digital',
      name: 'Minimal Digital',
      builder: (theme, is24h, showSec) => MinimalDigitalClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'retro_flip',
      name: 'Retro Flip',
      builder: (theme, is24h, showSec) => FlipClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'bold_condensed',
      name: 'Bold Condensed',
      builder: (theme, is24h, showSec) => BoldCondensedClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'pixel_matrix',
      name: 'Retro Pixel',
      builder: (theme, is24h, showSec) => PixelMatrixClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'analog_dial',
      name: 'Analog Dial',
      builder: (theme, is24h, showSec) => AnalogDialClock(
        theme: theme,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'material_expressive',
      name: 'Material 3',
      builder: (theme, is24h, showSec) => MaterialExpressiveClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'liquid_glass',
      name: 'Liquid Glass',
      builder: (theme, is24h, showSec) => LiquidGlassClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
  ];
}
