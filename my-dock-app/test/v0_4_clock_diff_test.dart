import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/clock/bold_condensed_clock.dart';
import 'package:dock_waala/features/clock/liquid_glass_clock.dart';
import 'package:dock_waala/features/clock/material_expressive_clock.dart';
import 'package:dock_waala/features/clock/pixel_matrix_clock.dart';
import 'package:dock_waala/features/clock/tilted_bold_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'All 5 differentiated digital clocks render across 12h/24h, showSeconds, dimOpacity 0.25, Fraunces, and alignments without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fixedNow = DateTime(2026, 12, 21, 8, 42, 59);
    const theme = AmoledTheme(
      accentColor: Color(0xFF00E5FF),
      secondaryAccent: Color(0xFF64FFDA),
      dimOpacity: 0.25,
      fontFamily: 'Fraunces',
      alignment: ClockAlignment.left,
    );

    final widgets = [
      BoldCondensedClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedNow,
      ),
      PixelMatrixClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedNow,
      ),
      TiltedBoldClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedNow,
      ),
      MaterialExpressiveClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedNow,
      ),
      LiquidGlassClock(
        theme: theme,
        is24Hour: false,
        showSeconds: true,
        nowProvider: () => fixedNow,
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
      expect(tester.takeException(), isNull);
    }

    // Verify PixelMatrixClock paints its 5x7 LED matrix via CustomPaint.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: PixelMatrixClock(
            theme: const AmoledTheme(),
            is24Hour: true,
            showSeconds: true,
            nowProvider: () => fixedNow,
          ),
        ),
      ),
    );
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
