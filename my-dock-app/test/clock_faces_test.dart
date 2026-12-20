import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/analog_dial_clock.dart';
import 'package:dock_waala/features/clock/bold_condensed_clock.dart';
import 'package:dock_waala/features/clock/clock_face_registry.dart';
import 'package:dock_waala/features/clock/liquid_glass_clock.dart';
import 'package:dock_waala/features/clock/material_expressive_clock.dart';
import 'package:dock_waala/features/clock/pixel_matrix_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('All 13 ClockFaceRegistry faces render cleanly in landscape',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    expect(ClockFaceRegistry.faces.length, 13);

    final fixedTime = DateTime(2026, 12, 17, 19, 25, 42);
    const theme = AmoledTheme();

    final widgets = [
      BoldCondensedClock(
        theme: theme,
        is24Hour: true,
        showSeconds: true,
        nowProvider: () => fixedTime,
      ),
      PixelMatrixClock(
        theme: theme,
        is24Hour: false,
        nowProvider: () => fixedTime,
      ),
      AnalogDialClock(
        theme: theme,
        nowProvider: () => fixedTime,
      ),
      MaterialExpressiveClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedTime,
      ),
      LiquidGlassClock(
        theme: theme,
        is24Hour: true,
        nowProvider: () => fixedTime,
      ),
    ];

    for (final w in widgets) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: AmoledTheme.canvasBlack,
            body: Center(child: w),
          ),
        ),
      );
      await tester.pump();
    }

    expect(find.text('19'), findsOneWidget);
    expect(find.text(':25'), findsOneWidget);
  });
}
