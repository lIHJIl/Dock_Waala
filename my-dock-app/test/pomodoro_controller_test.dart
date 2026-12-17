import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PomodoroController transitions work -> shortBreak -> longBreak after 4 cycles',
      () {
    int lastSavedCount = 0;
    final controller = PomodoroController(
      workMin: 1,
      shortBreakMin: 1,
      longBreakMin: 2,
      dailyTarget: 4,
      onCompletedTodayChanged: (c) => lastSavedCount = c,
    );

    expect(controller.phase, PomodoroPhase.work);
    expect(controller.remaining, const Duration(minutes: 1));

    // Complete 3 work + short break cycles.
    for (int cycle = 0; cycle < 3; cycle++) {
      controller.start();
      for (int s = 0; s < 60; s++) {
        controller.tick();
      }
      expect(controller.phase, PomodoroPhase.shortBreak);
      expect(controller.completedToday, cycle + 1);
      expect(lastSavedCount, cycle + 1);

      controller.skip();
      expect(controller.phase, PomodoroPhase.work);
    }

    // 4th completed work session transitions to longBreak.
    controller.start();
    for (int s = 0; s < 60; s++) {
      controller.tick();
    }
    expect(controller.phase, PomodoroPhase.longBreak);
    expect(controller.completedToday, 4);
    expect(controller.remaining, const Duration(minutes: 2));

    controller.dispose();
  });

  test('DockPreferences resets pomodoroCompletedToday on date rollover', () async {
    SharedPreferences.setMockInitialValues({
      'pomo_completed_today': 5,
      'pomo_last_date': '2026-12-16',
    });

    final prefs = DockPreferences();
    final loaded = await prefs.load(now: DateTime(2026, 12, 17));
    expect(loaded.pomodoroCompletedToday, 0);
    expect(loaded.pomodoroLastDate, '2026-12-17');
  });
}
