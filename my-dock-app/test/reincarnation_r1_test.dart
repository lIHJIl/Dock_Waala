import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('DockPreferences persists infiniteScrollEnabled and autoSwipeIntervalSec',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = DockPreferences();
    final defaults = await prefs.load();
    expect(defaults.infiniteScrollEnabled, isFalse);
    expect(defaults.autoSwipeIntervalSec, 0);

    await prefs.save(
      defaults.copyWith(
        infiniteScrollEnabled: true,
        autoSwipeIntervalSec: 60,
      ),
    );
    final loaded = await prefs.load();
    expect(loaded.infiniteScrollEnabled, isTrue);
    expect(loaded.autoSwipeIntervalSec, 60);
  });

  testWidgets('Page indicator dots appear only while scrolling and fade out',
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

    final dotsFinder = find.byKey(const ValueKey<String>('page_dots_opacity'));
    expect(tester.widget<AnimatedOpacity>(dotsFinder).opacity, 0.0);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(dotsFinder).opacity, 1.0);

    await tester.pumpAndSettle();
    // Advance past the 1500ms auto-hide delay.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<AnimatedOpacity>(dotsFinder).opacity, 0.0);
  });
}
