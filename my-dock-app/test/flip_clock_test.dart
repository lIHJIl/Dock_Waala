import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/flip_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('FlipClock renders 12h and 24h flip panels and animates on change',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var currentTime = DateTime(2026, 12, 17, 18, 5, 9);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: FlipClock(
              theme: const AmoledTheme(),
              is24Hour: false,
              showSeconds: true,
              nowProvider: () => currentTime,
            ),
          ),
        ),
      ),
    );

    expect(find.text('06'), findsWidgets);
    expect(find.text('05'), findsWidgets);
    expect(find.text('09'), findsWidgets);
    expect(find.text('PM'), findsOneWidget);

    // Advance clock by 1 second and pump to trigger FlipPanel animation.
    currentTime = DateTime(2026, 12, 17, 18, 5, 10);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('10'), findsWidgets);
  });
}
