import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Minimal AMOLED Analog Dial rendered with CustomPainter on #000000.
class AnalogDialClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const AnalogDialClock({
    super.key,
    required this.theme,
    this.showSeconds = true,
    this.nowProvider,
  });

  @override
  State<AnalogDialClock> createState() => _AnalogDialClockState();
}

class _AnalogDialClockState extends State<AnalogDialClock> {
  late final ClockTickScheduler _scheduler;
  late DateTime _now;

  DateTime _getNow() => widget.nowProvider?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _now = _getNow();
    _scheduler = ClockTickScheduler(
      showSeconds: widget.showSeconds,
      nowProvider: _getNow,
      onTick: (now) {
        if (!mounted) return;
        setState(() => _now = now);
      },
    );
  }

  @override
  void didUpdateWidget(covariant AnalogDialClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSeconds != widget.showSeconds) {
      _scheduler.updateConfig(showSeconds: widget.showSeconds);
    }
  }

  @override
  void dispose() {
    _scheduler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dayStr = DateFormat('EEE').format(_now).toUpperCase();
    final dateNum = DateFormat('d').format(_now);

    return FittedBox(
      fit: BoxFit.contain,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 240,
            height: 240,
            child: CustomPaint(
              painter: _AnalogDialPainter(
                now: _now,
                theme: widget.theme,
                showSeconds: widget.showSeconds,
              ),
            ),
          ),
          const SizedBox(width: 32),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayStr,
                style: TextStyle(
                  color: widget.theme.subtleText,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 4.0,
                ),
              ),
              Text(
                dateNum,
                style: TextStyle(
                  color: widget.theme.effectiveAccent,
                  fontSize: 72,
                  fontWeight: FontWeight.w200,
                  height: 1.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalogDialPainter extends CustomPainter {
  final DateTime now;
  final AmoledTheme theme;
  final bool showSeconds;

  _AnalogDialPainter({
    required this.now,
    required this.theme,
    required this.showSeconds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    final ringPaint = Paint()
      ..color = theme.hairlineBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, ringPaint);

    // 12 subtle hour ticks.
    final tickPaint = Paint()
      ..color = theme.subtleText
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final outer = Offset(
        center.dx + (radius - 6) * math.cos(angle),
        center.dy + (radius - 6) * math.sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - (i % 3 == 0 ? 18 : 12)) * math.cos(angle),
        center.dy + (radius - (i % 3 == 0 ? 18 : 12)) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Hour hand.
    final hourAngle =
        (((now.hour % 12) + now.minute / 60.0) * 30 - 90) * math.pi / 180;
    final hourPaint = Paint()
      ..color = theme.effectiveAccent
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.52 * math.cos(hourAngle),
        center.dy + radius * 0.52 * math.sin(hourAngle),
      ),
      hourPaint,
    );

    // Minute hand.
    final minAngle =
        ((now.minute + now.second / 60.0) * 6 - 90) * math.pi / 180;
    final minPaint = Paint()
      ..color = theme.effectiveSecondary
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.76 * math.cos(minAngle),
        center.dy + radius * 0.76 * math.sin(minAngle),
      ),
      minPaint,
    );

    // Optional second hand.
    if (showSeconds) {
      final secAngle = (now.second * 6 - 90) * math.pi / 180;
      final secPaint = Paint()
        ..color = theme.effectiveSecondary
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * 0.84 * math.cos(secAngle),
          center.dy + radius * 0.84 * math.sin(secAngle),
        ),
        secPaint,
      );
    }

    canvas.drawCircle(
      center,
      4.5,
      Paint()..color = theme.effectiveAccent,
    );
  }

  @override
  bool shouldRepaint(covariant _AnalogDialPainter oldDelegate) {
    return oldDelegate.now.second != now.second ||
        oldDelegate.now.minute != now.minute ||
        oldDelegate.theme.effectiveAccent != theme.effectiveAccent ||
        oldDelegate.showSeconds != showSeconds;
  }
}
