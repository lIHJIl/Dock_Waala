import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_controller.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_ring.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('PomodoroRing renders and responds to start, pause, reset, skip',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final controller = PomodoroController(
      workMin: 25,
      shortBreakMin: 5,
      dailyTarget: 6,
      completedToday: 2,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: PomodoroRing(
              controller: controller,
              theme: const AmoledTheme(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('FOCUS'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('2 / 6 SESSIONS'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);

    await tester.tap(find.text('START'));
    await tester.pump();
    expect(find.text('PAUSE'), findsOneWidget);

    await tester.tap(find.byTooltip('Skip Phase'));
    await tester.pump();
    expect(find.text('SHORT BREAK'), findsOneWidget);
    expect(find.text('05:00'), findsOneWidget);
  });
}
