import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import '../stats/performance_stats_face.dart';
import 'analog_dial_clock.dart';
import 'bold_condensed_clock.dart';
import 'flip_clock.dart';
import 'liquid_glass_clock.dart';
import 'material_expressive_clock.dart';
import 'minimal_digital_clock.dart';
import 'pacman_clock.dart';
import 'pixel_matrix_clock.dart';
import 'roman_analog_clock.dart';
import 'tilted_bold_clock.dart';
import 'weather_dashboard_face.dart';
import 'year_in_pixels_clock.dart';

typedef ClockFaceBuilder = Widget Function(
  AmoledTheme theme,
  bool is24Hour,
  bool showSeconds, {
  bool weatherEnabled,
  String weatherCity,
  String tempUnit,
  VoidCallback? onAnimate,
});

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
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          MinimalDigitalClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'retro_flip',
      name: 'Retro Flip',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          FlipClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'bold_condensed',
      name: 'Bold Condensed',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          BoldCondensedClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'pixel_matrix',
      name: 'Retro Pixel',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          PixelMatrixClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'analog_dial',
      name: 'Analog Dial',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          AnalogDialClock(
        theme: theme,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'material_expressive',
      name: 'Material 3',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          MaterialExpressiveClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'liquid_glass',
      name: 'Liquid Glass',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          LiquidGlassClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'year_in_pixels',
      name: 'Year in Pixels',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          YearInPixelsClock(
        theme: theme,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'roman_analog',
      name: 'Roman Analog',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          RomanAnalogClock(
        theme: theme,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'tilted_bold',
      name: 'Tilted Bold',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          TiltedBoldClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'weather_dashboard',
      name: 'Sun & Weather',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          WeatherDashboardFace(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
        weatherEnabled: weatherEnabled,
        weatherCity: weatherCity,
        tempUnit: tempUnit,
      ),
    ),
    ClockFaceDescriptor(
      id: 'performance_stats',
      name: 'HUD Clock',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          PerformanceStatsFace(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
      ),
    ),
    ClockFaceDescriptor(
      id: 'pacman_clock',
      name: 'Pac-Man',
      builder: (
        theme,
        is24h,
        showSec, {
        weatherEnabled = false,
        weatherCity = 'New Delhi',
        tempUnit = 'C',
        onAnimate,
      }) =>
          PacManClock(
        theme: theme,
        is24Hour: is24h,
        showSeconds: showSec,
        onAnimate: onAnimate,
      ),
    ),
  ];

  static ClockFaceDescriptor? byId(String id) {
    for (final face in faces) {
      if (face.id == id) return face;
    }
    return null;
  }
}

/// Registry and sanitization helpers for customizable Android-style Home pages.
class HomePageRegistry {
  static const String focusPageId = 'focus_timer';
  static const String standbyPageId = 'standby_split';
  static const String fallbackClockId = 'minimal_digital';

  static List<String> get defaultPageIds => [
        ...ClockFaceRegistry.faces.map((f) => f.id),
        focusPageId,
        standbyPageId,
      ];

  static List<String> get allSelectableIds => defaultPageIds;

  static bool isToolPage(String id) =>
      id == focusPageId || id == standbyPageId;

  static bool isValidPageId(String id) =>
      isToolPage(id) || ClockFaceRegistry.byId(id) != null;

  static String displayNameForPage(String id) {
    if (id == focusPageId) return 'Focus Timer';
    if (id == standbyPageId) return 'StandBy Split';
    return ClockFaceRegistry.byId(id)?.name ?? 'Minimal Digital';
  }

  static List<String> sanitizePageIds(List<String>? ids) {
    if (ids == null || ids.isEmpty) return [fallbackClockId];
    final valid = ids.where(isValidPageId).toList(growable: false);
    return valid.isEmpty ? [fallbackClockId] : valid;
  }
}
