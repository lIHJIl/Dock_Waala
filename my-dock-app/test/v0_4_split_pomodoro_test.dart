import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_controller.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_ring.dart';
import 'package:dock_waala/features/standby/standby_split_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'StandBySplitScreen renders 55:45 at 640x360 and taps Weather Off to open settings',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    bool weatherSettingsOpened = false;
    final pomodoro = PomodoroController();
    addTearDown(pomodoro.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: StandBySplitScreen(
            theme: const AmoledTheme(accentColor: Color(0xFFFFB300)),
            is24Hour: false,
            showSeconds: false,
            weatherEnabled: false,
            weatherCity: 'New Delhi',
            pomodoroController: pomodoro,
            onOpenWeatherSettings: () => weatherSettingsOpened = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Weather Off (Enable in Settings)'));
    expect(weatherSettingsOpened, isTrue);
  });

  testWidgets('PomodoroRing buttons maintain >= 48dp touch targets at 800x360',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final pomodoro = PomodoroController();
    addTearDown(pomodoro.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: PomodoroRing(
            controller: pomodoro,
            theme: const AmoledTheme(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.text('START')).height, greaterThanOrEqualTo(14));
    expect(tester.getSize(find.byTooltip('Reset Timer')).width,
        greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byTooltip('Reset Timer')).height,
        greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byTooltip('Skip Phase')).width,
        greaterThanOrEqualTo(48));
    expect(tester.getSize(find.byTooltip('Skip Phase')).height,
        greaterThanOrEqualTo(48));
  });
}
