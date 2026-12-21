import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Retro LED 5x7 dot-matrix clock face rendered via CustomPainter.
/// Dim-scaled unlit LED sockets preserve lit-vs-unlit contrast at night.
class PixelMatrixClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const PixelMatrixClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<PixelMatrixClock> createState() => _PixelMatrixClockState();
}

class _PixelMatrixClockState extends State<PixelMatrixClock> {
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
  void didUpdateWidget(covariant PixelMatrixClock oldWidget) {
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
    final hourVal = widget.is24Hour
        ? _now.hour
        : (_now.hour % 12 == 0 ? 12 : _now.hour % 12);
    final hourStr = hourVal.toString().padLeft(2, '0');
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEE MMM d').format(_now).toUpperCase();
    final family = widget.theme.fontFamily ?? 'Silkscreen';
    final dim = widget.theme.clampedDim;
    final unlitColor = widget.theme.accentColor.withValues(
      alpha: (0.045 * dim).clamp(0.012, 0.05),
    );
    final dateColor = widget.theme.secondaryAccent.withValues(
      alpha: (0.85 * dim).clamp(0.24, 0.85),
    );

    return FittedBox(
      fit: BoxFit.contain,
      alignment: widget.theme.fittedAlignment,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.theme.crossAxisAlignment,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            decoration: BoxDecoration(
              color: AmoledTheme.canvasBlack,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.theme.hairlineBorder,
                width: 1.5,
              ),
            ),
            child: CustomPaint(
              size: const Size(430, 112),
              painter: _PixelMatrixPainter(
                hourStr: hourStr,
                minStr: minStr,
                hourColor: widget.theme.effectivePrimary,
                minColor: widget.theme.effectiveSecondary,
                unlitColor: unlitColor,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dateStr,
                style: TextStyle(
                  fontFamily: family,
                  color: dateColor,
                  fontSize: 18,
                  letterSpacing: 3.5,
                ),
              ),
              if (amPm != null) ...[
                const SizedBox(width: 16),
                Text(
                  amPm,
                  style: TextStyle(
                    fontFamily: family,
                    color: widget.theme.effectivePrimary,
                    fontSize: 18,
                    letterSpacing: 2,
                  ),
                ),
              ],
              if (widget.showSeconds) ...[
                const SizedBox(width: 16),
                Text(
                  ':$secStr',
                  style: TextStyle(
                    fontFamily: family,
                    color: widget.theme.effectivePrimary,
                    fontSize: 20,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PixelMatrixPainter extends CustomPainter {
  final String hourStr;
  final String minStr;
  final Color hourColor;
  final Color minColor;
  final Color unlitColor;

  const _PixelMatrixPainter({
    required this.hourStr,
    required this.minStr,
    required this.hourColor,
    required this.minColor,
    required this.unlitColor,
  });

  static const Map<String, List<String>> _glyphs = {
    '0': ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    '1': ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    '2': ['01110', '10001', '00001', '00110', '01000', '10000', '11111'],
    '3': ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    '4': ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    '5': ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    '6': ['00110', '01000', '10000', '11110', '10001', '10001', '01110'],
    '7': ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    '8': ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    '9': ['01110', '10001', '10001', '01111', '00001', '00010', '01100'],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final cellPitch = size.height / 7.0;
    final radius = cellPitch * 0.36;
    final litPaint = Paint()..style = PaintingStyle.fill;
    final unlitPaint = Paint()
      ..color = unlitColor
      ..style = PaintingStyle.fill;

    void drawDigit(String ch, double originX, Color color) {
      final rows = _glyphs[ch] ?? _glyphs['0']!;
      litPaint.color = color;
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 5; c++) {
          final lit = rows[r][c] == '1';
          final center = Offset(
            originX + (c + 0.5) * cellPitch,
            (r + 0.5) * cellPitch,
          );
          canvas.drawCircle(center, radius, lit ? litPaint : unlitPaint);
        }
      }
    }

    final digitW = 5 * cellPitch;
    const gap = 14.0;
    drawDigit(hourStr[0], 0, hourColor);
    drawDigit(hourStr[1], digitW + gap, hourColor);

    // Colon dots
    final colonX = (digitW * 2) + gap * 2 + cellPitch * 0.7;
    litPaint.color = minColor;
    canvas.drawCircle(Offset(colonX, cellPitch * 2.2), radius, litPaint);
    canvas.drawCircle(Offset(colonX, cellPitch * 4.8), radius, litPaint);

    final minStart = colonX + cellPitch * 0.7 + gap;
    drawDigit(minStr[0], minStart, minColor);
    drawDigit(minStr[1], minStart + digitW + gap, minColor);
  }

  @override
  bool shouldRepaint(covariant _PixelMatrixPainter oldDelegate) {
    return oldDelegate.hourStr != hourStr ||
        oldDelegate.minStr != minStr ||
        oldDelegate.hourColor != hourColor ||
        oldDelegate.minColor != minColor ||
        oldDelegate.unlitColor != unlitColor;
  }
}
