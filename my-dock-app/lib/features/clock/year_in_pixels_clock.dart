import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Year in Pixels clock face: 365/366-dot elapsed grid + Year % and Month % rings.
class YearInPixelsClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const YearInPixelsClock({
    super.key,
    required this.theme,
    this.showSeconds = false,
    this.nowProvider,
  });

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static int daysInYear(int year) => isLeapYear(year) ? 366 : 365;

  static int dayOfYear(DateTime date) {
    final start = DateTime(date.year, 1, 1);
    return date.difference(start).inDays + 1;
  }

  static int daysInMonth(int year, int month) {
    final nextMonth = month == 12
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);
    return nextMonth.subtract(const Duration(days: 1)).day;
  }

  @override
  State<YearInPixelsClock> createState() => _YearInPixelsClockState();
}

class _YearInPixelsClockState extends State<YearInPixelsClock> {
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
  void didUpdateWidget(covariant YearInPixelsClock oldWidget) {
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
    final totalDays = YearInPixelsClock.daysInYear(_now.year);
    final elapsedDays = YearInPixelsClock.dayOfYear(_now).clamp(1, totalDays);
    final yearPercent = (elapsedDays / totalDays) * 100.0;

    final monthDays = YearInPixelsClock.daysInMonth(_now.year, _now.month);
    final monthPercent = (_now.day / monthDays) * 100.0;
    final monthLabel = DateFormat('MMM').format(_now).toUpperCase();

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 680,
        height: 300,
        child: Row(
          children: [
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: widget.theme.crossAxisAlignment,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Year ${_now.year} in pixels.',
                    style: TextStyle(
                      fontFamily: widget.theme.fontFamily,
                      color: widget.theme.effectivePrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$elapsedDays of $totalDays days',
                    style: TextStyle(
                      fontFamily: widget.theme.fontFamily,
                      color: widget.theme.subtleText,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 470,
                    height: 176,
                    child: CustomPaint(
                      painter: _YearDotGridPainter(
                        totalDays: totalDays,
                        elapsedDays: elapsedDays,
                        todayColor: widget.theme.effectivePrimary,
                        elapsedColor:
                            widget.theme.effectiveSecondary.withValues(alpha: 0.45),
                        remainingColor: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PercentRing(
                  title: '${_now.year}',
                  percentLabel: '${yearPercent.toStringAsFixed(1)}%',
                  progress: elapsedDays / totalDays,
                  ringColor: widget.theme.effectivePrimary,
                  trackColor: widget.theme.hairlineBorder,
                  textColor: widget.theme.effectivePrimary,
                  subTextColor: widget.theme.subtleText,
                  fontFamily: widget.theme.fontFamily,
                ),
                const SizedBox(height: 18),
                _PercentRing(
                  title: monthLabel,
                  percentLabel: '${monthPercent.round()}%',
                  progress: _now.day / monthDays,
                  ringColor: widget.theme.effectiveSecondary,
                  trackColor: widget.theme.hairlineBorder,
                  textColor: widget.theme.effectiveSecondary,
                  subTextColor: widget.theme.subtleText,
                  fontFamily: widget.theme.fontFamily,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _YearDotGridPainter extends CustomPainter {
  final int totalDays;
  final int elapsedDays;
  final Color todayColor;
  final Color elapsedColor;
  final Color remainingColor;

  _YearDotGridPainter({
    required this.totalDays,
    required this.elapsedDays,
    required this.todayColor,
    required this.elapsedColor,
    required this.remainingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const cols = 30;
    final rows = (totalDays / cols).ceil();
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final radius = math.min(cellW, cellH) * 0.34;

    final elapsedPaint = Paint()..color = elapsedColor;
    final todayPaint = Paint()..color = todayColor;
    final remainingPaint = Paint()..color = remainingColor;

    for (int i = 0; i < totalDays; i++) {
      final col = i % cols;
      final row = i ~/ cols;
      final center = Offset((col + 0.5) * cellW, (row + 0.5) * cellH);
      final dayNum = i + 1;
      final paint = dayNum < elapsedDays
          ? elapsedPaint
          : (dayNum == elapsedDays ? todayPaint : remainingPaint);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _YearDotGridPainter oldDelegate) {
    return oldDelegate.totalDays != totalDays ||
        oldDelegate.elapsedDays != elapsedDays ||
        oldDelegate.todayColor != todayColor ||
        oldDelegate.elapsedColor != elapsedColor;
  }
}

class _PercentRing extends StatelessWidget {
  final String title;
  final String percentLabel;
  final double progress;
  final Color ringColor;
  final Color trackColor;
  final Color textColor;
  final Color subTextColor;
  final String? fontFamily;

  const _PercentRing({
    required this.title,
    required this.percentLabel,
    required this.progress,
    required this.ringColor,
    required this.trackColor,
    required this.textColor,
    required this.subTextColor,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(112, 112),
            painter: _RingPainter(
              progress: progress.clamp(0.0, 1.0),
              ringColor: ringColor,
              trackColor: trackColor,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: subTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                percentLabel,
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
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

class _RingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    const stroke = 6.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.trackColor != trackColor;
  }
}
