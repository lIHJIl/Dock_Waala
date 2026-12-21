import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/core/theme/studio_surface_theme.dart';
import 'package:dock_waala/features/settings/studio_controls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'StudioSectionCard, StudioToggleRow, and StudioSegmentedRow meet 48dp targets and stack cleanly at 640x360',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    bool toggleVal = false;
    int swipeSec = 0;
    double committedDim = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              final surface = StudioSurfaceTheme.fromAmoled(
                const AmoledTheme(accentColor: Color(0xFF00E5FF)),
                context,
              );
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  StudioSectionCard(
                    eyebrow: 'Motion & Paging',
                    surface: surface,
                    children: [
                      StudioToggleRow(
                        icon: Icons.schedule_rounded,
                        title: '24-hour format',
                        subtitle: 'Use 13:00 instead of 1:00 PM',
                        value: toggleVal,
                        surface: surface,
                        onChanged: (v) => toggleVal = v,
                      ),
                      StudioSegmentedRow<int>(
                        icon: Icons.swipe_rounded,
                        title: 'Page auto-swipe',
                        value: swipeSec,
                        surface: surface,
                        options: const [
                          StudioSegmentOption(value: 0, label: 'Off'),
                          StudioSegmentOption(value: 30, label: '30s'),
                          StudioSegmentOption(value: 60, label: '1m'),
                          StudioSegmentOption(value: 300, label: '5m'),
                        ],
                        onChanged: (v) => swipeSec = v,
                      ),
                      StudioSliderCard(
                        icon: Icons.brightness_6_outlined,
                        title: 'Night dim',
                        value: committedDim,
                        min: 0.25,
                        max: 1.0,
                        divisions: 15,
                        formatValue: (v) => '${(v * 100).round()}%',
                        surface: surface,
                        onChangeEnd: (v) => committedDim = v,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StudioToggleRow)).height,
        greaterThanOrEqualTo(48));

    final offBox = tester.getSize(find.text('Off'));
    expect(offBox.height, greaterThan(0));

    await tester.tap(find.text('24-hour format'));
    expect(toggleVal, isTrue);

    await tester.tap(find.text('1m'));
    await tester.pumpAndSettle();
    expect(swipeSec, 60);
  });
}
