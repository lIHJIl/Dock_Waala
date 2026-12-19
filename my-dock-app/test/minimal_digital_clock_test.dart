import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/minimal_digital_clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MinimalDigitalClock renders 12h and 24h formats in landscape without overflow', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fixedTime = DateTime(2026, 12, 17, 18, 5);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: MinimalDigitalClock(
              theme: const AmoledTheme(),
              is24Hour: false,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );

    expect(find.text('6'), findsOneWidget);
    expect(find.text(':05'), findsOneWidget);
    expect(find.text('PM'), findsOneWidget);
    expect(find.text('THU, DEC 17'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: MinimalDigitalClock(
              theme: const AmoledTheme(),
              is24Hour: true,
              nowProvider: () => fixedTime,
            ),
          ),
        ),
      ),
    );

    expect(find.text('18'), findsOneWidget);
    expect(find.text(':05'), findsOneWidget);
    expect(find.text('PM'), findsNothing);
  });
}
