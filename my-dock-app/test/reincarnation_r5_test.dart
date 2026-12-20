import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/clock_face_registry.dart';
import 'package:dock_waala/features/clock/pacman_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('ClockFaceRegistry includes HUD Clock and Pac-Man (13 faces)', () {
    expect(ClockFaceRegistry.faces.length, 13);
    expect(ClockFaceRegistry.faces.any((f) => f.name == 'HUD Clock'), isTrue);
    expect(ClockFaceRegistry.faces.any((f) => f.name == 'Pac-Man'), isTrue);
  });

  testWidgets('PacManClock animates changed digit through chomp and pellet pop',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var currentTime = DateTime(2026, 12, 20, 7, 35, 0);
    int animateCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: PacManClock(
              theme: const AmoledTheme(),
              is24Hour: true,
              showSeconds: false,
              onAnimate: () => animateCalls++,
              nowProvider: () => currentTime,
            ),
          ),
        ),
      ),
    );

    expect(find.text('5'), findsOneWidget);

    // Advance past the minute boundary (+50ms scheduler buffer).
    currentTime = DateTime(2026, 12, 20, 7, 36, 0);
    await tester.pump(const Duration(minutes: 1, milliseconds: 100));
    expect(animateCalls, 1);

    // Mid-entry (22%), mid-chomp (50%), and exit-complete (1350ms).
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('6'), findsOneWidget);
    expect(find.text('5'), findsNothing);

    final digitWidget = tester.widget<Text>(find.text('6'));
    expect(digitWidget.style?.fontFamily, 'Crackman');
    expect(digitWidget.style?.color, PacManClock.pelletPeach);
  });
}
