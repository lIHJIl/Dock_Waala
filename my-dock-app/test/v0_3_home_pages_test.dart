import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/clock_face_registry.dart';
import 'package:dock_waala/features/settings/home_pages_editor.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('HomePageRegistry.sanitizePageIds filters invalid IDs and keeps >= 1', () {
    expect(
      HomePageRegistry.sanitizePageIds(const []),
      equals([HomePageRegistry.fallbackClockId]),
    );
    expect(
      HomePageRegistry.sanitizePageIds(const ['unknown_id']),
      equals([HomePageRegistry.fallbackClockId]),
    );
    expect(
      HomePageRegistry.sanitizePageIds(
        const ['pacman_clock', 'bogus', HomePageRegistry.standbyPageId],
      ),
      equals(['pacman_clock', HomePageRegistry.standbyPageId]),
    );
  });

  test('DockPreferences persists custom homePageIds offline', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = DockPreferences();
    final settings = DockSettings(
      homePageIds: const ['pacman_clock', 'performance_stats'],
      clockFaceIndex: 1,
    );

    await prefs.save(settings);
    final loaded = await prefs.load();

    expect(loaded.resolvedHomePageIds, equals(['pacman_clock', 'performance_stats']));
    expect(loaded.clockFaceIndex, 1);
  });

  testWidgets(
      'HomePagesEditor long-press opens swipeable grid picker and assigns face',
      (tester) async {
    tester.view.physicalSize = const Size(900, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DockSettings latest = const DockSettings(
      homePageIds: ['minimal_digital', 'retro_flip'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: HomePagesEditor(
                  settings: latest,
                  onChanged: (next) => setState(() => latest = next),
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Home Pages (2)'), findsOneWidget);
    expect(find.text('Page 1'), findsOneWidget);
    expect(find.text('Page 2'), findsOneWidget);

    // Press and hold Page 1 to open the swipeable Visual Grid Picker.
    await tester.longPress(find.text('Page 1'));
    await tester.pumpAndSettle();

    expect(find.text('Page 1 of 2'), findsOneWidget);

    // Swipe left inside the picker to switch to Page 2.
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Page 2 of 2'), findsOneWidget);

    // Scroll grid to Pac-Man tile and tap it to assign to Page 2.
    await tester.scrollUntilVisible(
      find.text('Pac-Man'),
      200,
      scrollable: find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text('Pac-Man'));
    await tester.pumpAndSettle();

    expect(latest.resolvedHomePageIds, equals(['minimal_digital', 'pacman_clock']));
  });

  testWidgets('StandbyScreen renders custom 1-page layout cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: StandbyScreen(
          initialSettings: DockSettings(
            homePageIds: ['minimal_digital'],
            infiniteScrollEnabled: true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('page_dots_opacity')),
        findsNothing);
  });

  testWidgets('HomePagesEditor drags 6-dot handle to reorder pages freely',
      (tester) async {
    tester.view.physicalSize = const Size(900, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DockSettings latest = const DockSettings(
      homePageIds: ['minimal_digital', 'retro_flip', 'pacman_clock'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: HomePagesEditor(
                  settings: latest,
                  onChanged: (next) => setState(() => latest = next),
                ),
              );
            },
          ),
        ),
      ),
    );

    final dragHandle0 = find.byKey(const ValueKey('drag_handle_0'));
    expect(dragHandle0, findsOneWidget);

    await tester.timedDrag(
      dragHandle0,
      const Offset(260, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(
      latest.resolvedHomePageIds,
      equals(['retro_flip', 'pacman_clock', 'minimal_digital']),
    );
  });
}
