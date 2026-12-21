import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/settings/home_pages_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Add Page assigns selected clock face instead of resetting to minimal_digital',
      (tester) async {
    tester.view.physicalSize = const Size(900, 460);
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

    await tester.tap(find.text('Add Page'));
    await tester.pumpAndSettle();

    expect(find.text('Page 3 of 3'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Pac-Man'),
      200,
      scrollable: find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(find.text('Pac-Man'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pac-Man'));
    await tester.pumpAndSettle();

    expect(
      latest.resolvedHomePageIds,
      equals(['minimal_digital', 'retro_flip', 'pacman_clock']),
    );
  });

  testWidgets(
      'HomePagesEditor uses Wrap with vertical scroll and page number indicator',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const settings = DockSettings(
      homePageIds: [
        'minimal_digital',
        'retro_flip',
        'pacman_clock',
        'hud_clock',
      ],
      clockFaceIndex: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: HomePagesEditor(
              settings: settings,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(Wrap), findsOneWidget);
    expect(find.text('Page 2 / 4'), findsOneWidget);
    expect(find.text('Page 1'), findsOneWidget);
    expect(find.text('Page 4'), findsOneWidget);
  });
}
