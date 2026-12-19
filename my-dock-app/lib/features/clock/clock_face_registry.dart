import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'analog_dial_clock.dart';
import 'bold_condensed_clock.dart';
import 'flip_clock.dart';
import 'liquid_glass_clock.dart';
import 'material_expressive_clock.dart';
import 'minimal_digital_clock.dart';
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
  ];
}
