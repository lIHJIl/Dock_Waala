import 'dart:convert';
import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/roman_analog_clock.dart';
import 'package:dock_waala/features/clock/tilted_bold_clock.dart';
import 'package:dock_waala/features/clock/weather_dashboard_face.dart';
import 'package:dock_waala/features/clock/year_in_pixels_clock.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:dock_waala/features/weather/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('YearInPixelsClock handles leap years and day-of-year math', () {
    expect(YearInPixelsClock.daysInYear(2026), 365);
    expect(YearInPixelsClock.daysInYear(2024), 366);
    expect(YearInPixelsClock.dayOfYear(DateTime(2026, 12, 19)), 353);
    expect(YearInPixelsClock.daysInMonth(2024, 2), 29);
    expect(YearInPixelsClock.daysInMonth(2026, 2), 28);
  });

  test('RomanAnalogClock converts years to Roman numerals', () {
    expect(RomanAnalogClock.toRomanNumeral(2026), 'MMXXVI');
    expect(RomanAnalogClock.toRomanNumeral(1999), 'MCMXCIX');
  });

  test('WeatherDashboardFace calculates valid moon phase names', () {
    final (fraction, name) = WeatherDashboardFace.calculateMoonPhase(
      DateTime(2026, 12, 19),
    );
    expect(fraction, inInclusiveRange(0.0, 1.0));
    expect(name, isNotEmpty);
  });

  test('WeatherService parses extended humidity, wind, pressure, and sun times',
      () async {
    final mockClient = MockClient((request) async {
      if (request.url.host == 'geocoding-api.open-meteo.com') {
        return http.Response(
          jsonEncode({
            'results': [
              {'name': 'New Delhi', 'latitude': 28.6139, 'longitude': 77.2090}
            ]
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'current': {
            'temperature_2m': 22.4,
            'weather_code': 1,
            'relative_humidity_2m': 48,
            'wind_speed_10m': 11.2,
            'surface_pressure': 1015.6,
          },
          'daily': {
            'sunrise': ['2026-12-19T07:08'],
            'sunset': ['2026-12-19T17:29'],
          }
        }),
        200,
      );
    });

    final snap = await WeatherService(client: mockClient).fetchByCity('New Delhi');
    expect(snap, isNotNull);
    expect(snap!.humidity, 48);
    expect(snap.windSpeedKmh, 11.2);
    expect(snap.pressureHpa, 1015.6);
    expect(snap.sunrise?.hour, 7);
    expect(snap.sunset?.hour, 17);
  });

  testWidgets('All 4 Phase R3 faces render cleanly in landscape', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fixedTime = DateTime(2026, 12, 19, 7, 36);
    const theme = AmoledTheme();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: YearInPixelsClock(
              theme: theme,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Year 2026 in pixels.'), findsOneWidget);
    expect(find.text('353 of 365 days'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: RomanAnalogClock(
              theme: theme,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );
    expect(find.text('XII'), findsOneWidget);
    expect(find.text('MMXXVI'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: TiltedBoldClock(
              theme: theme,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );
    expect(find.text('07'), findsOneWidget);
    expect(find.text('36'), findsWidgets);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: WeatherDashboardFace(
              theme: theme,
              weatherEnabled: false,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Weather off · Enable in Settings'), findsOneWidget);
  });

  testWidgets('StandbyScreen scales 90% idle <-> 72% on tap and auto-restores',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: StandbyScreen(
          initialSettings: DockSettings(burnInShiftEnabled: false),
        ),
      ),
    );

    final scaleFinder = find.byKey(const ValueKey<String>('standby_focus_scale'));
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1.0);

    // First tap reveals toolbar and shrinks to 0.72 / 0.90.
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, closeTo(0.8, 0.001));

    // Second tap immediately restores 1.0 (90% fullscreen).
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1.0);
  });
}
