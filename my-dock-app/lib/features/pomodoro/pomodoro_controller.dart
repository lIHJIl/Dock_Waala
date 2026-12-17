import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum PomodoroPhase {
  work,
  shortBreak,
  longBreak,
}

/// State machine for the Dock Waala Pomodoro focus timer.
class PomodoroController extends ChangeNotifier {
  int workMin;
  int shortBreakMin;
  int longBreakMin;
  int dailyTarget;
  int completedToday;
  final void Function(int completedToday)? onCompletedTodayChanged;

  PomodoroPhase _phase = PomodoroPhase.work;
  late Duration _remaining;
  bool _isRunning = false;
  int _workSessionsInCycle = 0;
  Timer? _timer;

  PomodoroController({
    this.workMin = 25,
    this.shortBreakMin = 5,
    this.longBreakMin = 15,
    this.dailyTarget = 6,
    this.completedToday = 0,
    this.onCompletedTodayChanged,
  }) {
    _remaining = Duration(minutes: workMin);
  }

  PomodoroPhase get phase => _phase;
  Duration get remaining => _remaining;
  bool get isRunning => _isRunning;

  Duration get totalPhaseDuration {
    switch (_phase) {
      case PomodoroPhase.work:
        return Duration(minutes: workMin);
      case PomodoroPhase.shortBreak:
        return Duration(minutes: shortBreakMin);
      case PomodoroPhase.longBreak:
        return Duration(minutes: longBreakMin);
    }
  }

  double get progress {
    final totalSec = totalPhaseDuration.inSeconds;
    if (totalSec <= 0) return 0.0;
    return ((totalSec - _remaining.inSeconds) / totalSec).clamp(0.0, 1.0);
  }

  String get phaseLabel {
    switch (_phase) {
      case PomodoroPhase.work:
        return 'FOCUS';
      case PomodoroPhase.shortBreak:
        return 'SHORT BREAK';
      case PomodoroPhase.longBreak:
        return 'LONG BREAK';
    }
  }

  void updateConfig({
    required int workMin,
    required int shortBreakMin,
    required int longBreakMin,
    required int dailyTarget,
    required int completedToday,
  }) {
    final phaseDurationChanged = (_phase == PomodoroPhase.work &&
            workMin != this.workMin) ||
        (_phase == PomodoroPhase.shortBreak &&
            shortBreakMin != this.shortBreakMin) ||
        (_phase == PomodoroPhase.longBreak &&
            longBreakMin != this.longBreakMin);

    this.workMin = workMin;
    this.shortBreakMin = shortBreakMin;
    this.longBreakMin = longBreakMin;
    this.dailyTarget = dailyTarget;
    this.completedToday = completedToday;

    if (phaseDurationChanged && !_isRunning) {
      _remaining = totalPhaseDuration;
    }
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void pause() {
    if (!_isRunning) return;
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void toggle() => _isRunning ? pause() : start();

  void reset() {
    pause();
    _remaining = totalPhaseDuration;
    notifyListeners();
  }

  void skip() {
    pause();
    _advancePhase(countWorkCompletion: false);
  }

  /// Advances the timer by 1 second (exposed for deterministic unit tests).
  void tick() {
    if (!_isRunning) return;
    if (_remaining.inSeconds > 1) {
      _remaining -= const Duration(seconds: 1);
      notifyListeners();
    } else {
      pause();
      HapticFeedback.mediumImpact().catchError((_) {});
      _advancePhase(countWorkCompletion: true);
    }
  }

  void _advancePhase({required bool countWorkCompletion}) {
    if (_phase == PomodoroPhase.work) {
      if (countWorkCompletion) {
        completedToday += 1;
        _workSessionsInCycle += 1;
        onCompletedTodayChanged?.call(completedToday);
      }
      _phase = (_workSessionsInCycle > 0 && _workSessionsInCycle % 4 == 0)
          ? PomodoroPhase.longBreak
          : PomodoroPhase.shortBreak;
    } else {
      _phase = PomodoroPhase.work;
    }
    _remaining = totalPhaseDuration;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
