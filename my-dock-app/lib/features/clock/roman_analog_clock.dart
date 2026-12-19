import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Roman Numeral Analog Dial inspired by Focus Dock, with inline Roman year.
class RomanAnalogClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const RomanAnalogClock({
    super.key,
    required this.theme,
    this.showSeconds = true,
    this.nowProvider,
  });

  static String toRomanNumeral(int number) {
    if (number <= 0) return '$number';
    const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const numerals = [
      'M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I',
    ];
    var remaining = number;
    final buf = StringBuffer();
    for (int i = 0; i < values.length; i++) {
      while (remaining >= values[i]) {
        buf.write(numerals[i]);
        remaining -= values[i];
      }
    }
    return buf.toString();
  }

  @override
  State<RomanAnalogClock> createState() => _RomanAnalogClockState();
}

class _RomanAnalogClockState extends State<RomanAnalogClock> {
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
  void didUpdateWidget(covariant RomanAnalogClock oldWidget) {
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
    final dateStr = DateFormat('EEE d MMM').format(_now).toUpperCase();
    final romanYear = RomanAnalogClock.toRomanNumeral(_now.year);
    final family = widget.theme.fontFamily ?? 'Fraunces';
    final numeralStyle = TextStyle(
      fontFamily: family,
      color: widget.theme.effectiveSecondary,
      fontSize: 28,
      fontWeight: FontWeight.w400,
    );

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 440,
        height: 250,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 4, child: Text('XII', style: numeralStyle)),
            Positioned(bottom: 4, child: Text('VI', style: numeralStyle)),
            Positioned(left: 24, child: Text('IX', style: numeralStyle)),
            Positioned(right: 24, child: Text('III', style: numeralStyle)),
            Positioned(
              right: 84,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: widget.theme.fontFamily,
                      color: widget.theme.subtleText,
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    romanYear,
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.effectiveSecondary.withValues(alpha: 0.78),
                      fontSize: 12,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 240,
              height: 240,
              child: CustomPaint(
                painter: _RomanDialPainter(
                  now: _now,
                  theme: widget.theme,
                  showSeconds: widget.showSeconds,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RomanDialPainter extends CustomPainter {
  final DateTime now;
  final AmoledTheme theme;
  final bool showSeconds;

  _RomanDialPainter({
    required this.now,
    required this.theme,
    required this.showSeconds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    final tickPaint = Paint()
      ..color = theme.subtleText.withValues(alpha: 0.55)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      if (i % 3 == 0) continue; // Roman numerals occupy 12, 3, 6, 9.
      final angle = (i * 30 - 90) * math.pi / 180;
      final outer = Offset(
        center.dx + (radius - 8) * math.cos(angle),
        center.dy + (radius - 8) * math.sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - 20) * math.cos(angle),
        center.dy + (radius - 20) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    // Hour hand (primary).
    final hourAngle =
        (((now.hour % 12) + now.minute / 60.0) * 30 - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.50 * math.cos(hourAngle),
        center.dy + radius * 0.50 * math.sin(hourAngle),
      ),
      Paint()
        ..color = theme.effectivePrimary
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // Minute hand (secondary).
    final minAngle =
        ((now.minute + now.second / 60.0) * 6 - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.78 * math.cos(minAngle),
        center.dy + radius * 0.78 * math.sin(minAngle),
      ),
      Paint()
        ..color = theme.effectiveSecondary
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Signature Crimson second hand.
    if (showSeconds) {
      final secAngle = (now.second * 6 - 90) * math.pi / 180;
      final secColor = const Color(0xFFFF5252).withValues(alpha: theme.dimOpacity);
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * 0.86 * math.cos(secAngle),
          center.dy + radius * 0.86 * math.sin(secAngle),
        ),
        Paint()
          ..color = secColor
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(center, 4.0, Paint()..color = secColor);
    } else {
      canvas.drawCircle(center, 4.0, Paint()..color = theme.effectivePrimary);
    }
  }

  @override
  bool shouldRepaint(covariant _RomanDialPainter oldDelegate) {
    return oldDelegate.now.second != now.second ||
        oldDelegate.now.minute != now.minute ||
        oldDelegate.theme.effectivePrimary != theme.effectivePrimary ||
        oldDelegate.theme.effectiveSecondary != theme.effectiveSecondary ||
        oldDelegate.showSeconds != showSeconds;
  }
}
