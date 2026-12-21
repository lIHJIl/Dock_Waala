import 'dart:math' as math;
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/battery/battery_pill.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_controller.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_ring.dart';
import 'package:dock_waala/features/standby/standby_split_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _channelLuminance(double c) {
  return c <= 0.03928
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _contrastRatioOverBlack(Color fg) {
  // Alpha-composite fg over pure #000000 canvas.
  final a = fg.a;
  final r = _channelLuminance(fg.r * a);
  final g = _channelLuminance(fg.g * a);
  final b = _channelLuminance(fg.b * a);
  final l = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  return (l + 0.05) / 0.05;
}

void main() {
  test('AmoledTheme subtleText meets WCAG AA >= 4.5:1 contrast over #000000',
      () {
    const theme = AmoledTheme();
    expect(_contrastRatioOverBlack(theme.subtleText), greaterThanOrEqualTo(4.5));

    const minDimTheme = AmoledTheme(dimOpacity: 0.1);
    expect(minDimTheme.clampedDim, equals(0.25));
  });

  testWidgets('BatteryPill exposes unified semantics and excludes raw text',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: AmoledTheme.canvasBlack,
            body: Center(
              child: BatteryPill(theme: AmoledTheme()),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.bySemanticsLabel('Battery level unknown'), findsOneWidget);
      expect(find.bySemanticsLabel('--%'), findsNothing);
    } finally {
      handle.dispose();
    }
  });

  testWidgets(
      'PomodoroRing exposes unified spoken semantics with liveRegion disabled',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      final controller = PomodoroController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: AmoledTheme.canvasBlack,
            body: PomodoroRing(
              controller: controller,
              theme: const AmoledTheme(),
            ),
          ),
        ),
      );
      await tester.pump();

      const expectedLabel =
          'FOCUS timer, 25 minutes 0 seconds remaining, 0 of 6 sessions completed';
      final ringFinder = find.bySemanticsLabel(expectedLabel);
      expect(ringFinder, findsOneWidget);

      final semanticsData = tester.getSemantics(ringFinder).getSemanticsData();
      expect(semanticsData.flagsCollection.isLiveRegion, isFalse);

      expect(find.bySemanticsLabel('START'), findsOneWidget);
      expect(find.byTooltip('Reset Timer'), findsOneWidget);
      expect(find.byTooltip('Skip Phase'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('StandBySplitScreen timer exposes unified spoken semantics',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final controller = PomodoroController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: AmoledTheme.canvasBlack,
            body: StandBySplitScreen(
              theme: const AmoledTheme(),
              is24Hour: false,
              showSeconds: false,
              weatherEnabled: false,
              weatherCity: 'New Delhi',
              pomodoroController: controller,
            ),
          ),
        ),
      );
      await tester.pump();

      final timerFinder =
          find.bySemanticsLabel('FOCUS timer, 25 minutes 0 seconds remaining');
      expect(timerFinder, findsOneWidget);

      final semanticsData = tester.getSemantics(timerFinder).getSemanticsData();
      expect(semanticsData.flagsCollection.isLiveRegion, isFalse);

      expect(find.byTooltip('Toggle Focus'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });
}
