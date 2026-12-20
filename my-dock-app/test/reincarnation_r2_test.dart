import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/settings/customization_studio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dailyDualTonePair is deterministic per calendar date', () {
    final day1a = AmoledTheme.dailyDualTonePair(DateTime(2026, 12, 19));
    final day1b = AmoledTheme.dailyDualTonePair(DateTime(2026, 12, 19));
    expect(day1a, equals(day1b));
    expect(day1a.$1, isNot(equals(day1a.$2)));
  });

  test('DockPreferences persists FaceOverride, tempUnit, and dailyColorRefresh',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = DockPreferences();
    final settings = DockSettings(
      primaryColorHex: '#00E5FF',
      secondaryColorHex: '#FFB300',
      dailyColorRefresh: true,
      fontFamily: 'SpaceGrotesk',
      clockAlignment: ClockAlignment.left,
      tempUnit: 'F',
      faceOverrides: const {
        'retro_flip': FaceOverride(
          enabled: true,
          primaryHex: '#FF5252',
          fontFamily: 'Fraunces',
          alignment: ClockAlignment.right,
        ),
      },
    );

    await prefs.save(settings);
    final loaded = await prefs.load();

    expect(loaded.dailyColorRefresh, isTrue);
    expect(loaded.fontFamily, 'SpaceGrotesk');
    expect(loaded.clockAlignment, ClockAlignment.left);
    expect(loaded.tempUnit, 'F');

    final flipTheme = loaded.resolveThemeForFace('retro_flip');
    expect(flipTheme.accentColor, const Color(0xFFFF5252));
    expect(flipTheme.fontFamily, 'Fraunces');
    expect(flipTheme.alignment, ClockAlignment.right);
  });

  testWidgets('CustomizationStudio switches tabs and updates per-face override',
      (tester) async {
    tester.view.physicalSize = const Size(900, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DockSettings latest = const DockSettings();

    await tester.pumpWidget(
      MaterialApp(
        home: CustomizationStudio(
          initialSettings: latest,
          activeFaceId: 'minimal_digital',
          onChanged: (updated) => latest = updated,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Face'));
    await tester.pumpAndSettle();

    expect(find.text('Customize this face'), findsOneWidget);
    await tester.tap(find.text('Customize this face'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();

    expect(latest.faceOverrides['minimal_digital']?.enabled, isTrue);
    expect(
      latest.faceOverrides['minimal_digital']?.alignment,
      ClockAlignment.left,
    );
  });

  test('dailyDualTonePair excludes washed-out Soft off-whites', () {
    final softColors = AmoledTheme.paletteCategories['Soft']!.toSet();
    for (int d = 1; d <= 31; d++) {
      final (p, s) = AmoledTheme.dailyDualTonePair(DateTime(2026, 12, d));
      expect(softColors.contains(p), isFalse);
      expect(softColors.contains(s), isFalse);
      expect(p, isNot(equals(s)));
    }
  });

  testWidgets('Randomise keeps Refresh color daily enabled and updates today',
      (tester) async {
    tester.view.physicalSize = const Size(900, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DockSettings latest = const DockSettings(dailyColorRefresh: true);

    await tester.pumpWidget(
      MaterialApp(
        home: CustomizationStudio(
          initialSettings: latest,
          activeFaceId: 'minimal_digital',
          onChanged: (updated) => latest = updated,
        ),
      ),
    );

    await tester.tap(find.byTooltip('Color'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Randomise'));
    await tester.pumpAndSettle();

    expect(latest.dailyColorRefresh, isTrue);
    expect(latest.lastDailyColorDate, DockSettings.dateKey(DateTime.now()));
  });
}
