import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/clock_face_registry.dart';
import 'package:dock_waala/features/settings/home_pages_editor.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'StandbyScreen tap reveals toolbar, syncs dots, and scales StandBySplitScreen',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: StandbyScreen(
          initialSettings: DockSettings(
            homePageIds: [HomePageRegistry.standbyPageId, 'minimal_digital'],
            clockFaceIndex: 0,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('standby_focus_scale')),
        findsOneWidget);

    await tester.tapAt(const Offset(100, 180));
    await tester.pump(const Duration(milliseconds: 260));

    final scaleWidget = tester.widget<AnimatedScale>(
      find.byKey(const ValueKey<String>('standby_focus_scale')),
    );
    expect(scaleWidget.scale, closeTo(0.72 / 0.90, 0.01));

    final dotsWidget = tester.widget<AnimatedOpacity>(
      find.byKey(const ValueKey<String>('page_dots_opacity')),
    );
    expect(dotsWidget.opacity, 1.0);
  });

  testWidgets(
      'HomePagesEditor responsive Picker uses 2 columns at 640x360 without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: HomePagesEditor(
            settings: const DockSettings(
              homePageIds: ['minimal_digital', 'pacman_clock'],
            ),
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Page 1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 2);
  });
}
