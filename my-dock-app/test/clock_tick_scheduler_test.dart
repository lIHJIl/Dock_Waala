import 'package:dock_waala/features/clock/clock_tick_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ClockTickScheduler aligns to next minute when showSeconds is false', () {
    final now = DateTime(2026, 12, 19, 20, 30, 15, 200);
    final delay = ClockTickScheduler.nextDelay(now, showSeconds: false);
    // 45s - 200ms + 50ms = 44,850ms
    expect(delay, const Duration(milliseconds: 44850));
  });

  test('ClockTickScheduler aligns to next second when showSeconds is true', () {
    final now = DateTime(2026, 12, 19, 20, 30, 15, 250);
    final delay = ClockTickScheduler.nextDelay(now, showSeconds: true);
    // 750ms + 20ms = 770ms
    expect(delay, const Duration(milliseconds: 770));
  });
}
