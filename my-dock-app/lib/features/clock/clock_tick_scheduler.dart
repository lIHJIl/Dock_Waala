import 'dart:async';

/// Schedules clock updates aligned to the next minute boundary when
/// [showSeconds] is false (producing zero frames for ~59.9s so LTPO/AMOLED
/// displays can idle cleanly), or to the next second boundary when true.
class ClockTickScheduler {
  bool showSeconds;
  final DateTime Function() nowProvider;
  final void Function(DateTime now) onTick;
  Timer? _timer;

  ClockTickScheduler({
    required this.showSeconds,
    required this.nowProvider,
    required this.onTick,
  }) {
    _scheduleNext();
  }

  /// Computes the delay until the next tick boundary for [now].
  static Duration nextDelay(DateTime now, {required bool showSeconds}) {
    if (showSeconds) {
      final ms = (1000 - now.millisecond) + 20;
      return Duration(milliseconds: ms);
    }
    final remainingSeconds = 60 - now.second;
    final ms = (remainingSeconds * 1000 - now.millisecond) + 50;
    return Duration(milliseconds: ms > 50 ? ms : 60050);
  }

  void updateConfig({required bool showSeconds}) {
    if (this.showSeconds == showSeconds) return;
    this.showSeconds = showSeconds;
    _timer?.cancel();
    _scheduleNext();
  }

  void _scheduleNext() {
    final now = nowProvider();
    final delay = nextDelay(now, showSeconds: showSeconds);
    _timer = Timer(delay, () {
      onTick(nowProvider());
      _scheduleNext();
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
