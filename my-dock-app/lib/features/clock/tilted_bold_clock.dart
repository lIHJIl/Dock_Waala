import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Kinetic tilted-bold clock: solid filled `HH` paired with dual-layer
/// stroked+subtle-filled `MM` at ±0.10 rad for high desk-distance contrast.
class TiltedBoldClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const TiltedBoldClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<TiltedBoldClock> createState() => _TiltedBoldClockState();
}

class _TiltedBoldClockState extends State<TiltedBoldClock> {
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
  void didUpdateWidget(covariant TiltedBoldClock oldWidget) {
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
    final dateStr = DateFormat('EEE, MMM d').format(_now).toUpperCase();
    final family = widget.theme.fontFamily ?? 'SpaceGrotesk';
    final singleWeight = family == 'BebasNeue' || family == 'Silkscreen';
    final digitWeight = singleWeight ? FontWeight.w400 : FontWeight.w700;
    final dim = widget.theme.clampedDim;
    final secondaryStroke = widget.theme.effectiveSecondary;
    final secondaryInner = widget.theme.secondaryAccent.withValues(
      alpha: (0.22 * dim).clamp(0.08, 0.25),
    );
    final dateColor = widget.theme.secondaryAccent.withValues(
      alpha: (0.85 * dim).clamp(0.24, 0.85),
    );

    return FittedBox(
      fit: BoxFit.contain,
      alignment: widget.theme.fittedAlignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.theme.crossAxisAlignment,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Transform.rotate(
                  angle: -0.10,
                  child: Text(
                    hourStr,
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.effectivePrimary,
                      fontSize: 146,
                      fontWeight: digitWeight,
                      height: 0.95,
                      letterSpacing: -3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Transform.translate(
                  offset: const Offset(0, 10),
                  child: Transform.rotate(
                    angle: 0.10,
                    child: Stack(
                      children: [
                        Text(
                          minStr,
                          style: TextStyle(
                            fontFamily: family,
                            color: secondaryInner,
                            fontSize: 146,
                            fontWeight: digitWeight,
                            height: 0.95,
                            letterSpacing: -3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          minStr,
                          style: TextStyle(
                            fontFamily: family,
                            fontSize: 146,
                            fontWeight: digitWeight,
                            height: 0.95,
                            letterSpacing: -3,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 6.0
                              ..strokeJoin = StrokeJoin.round
                              ..color = secondaryStroke,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Transform.rotate(
              angle: -0.03,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: family,
                      color: dateColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3.5,
                    ),
                  ),
                  if (amPm != null) ...[
                    const SizedBox(width: 14),
                    Text(
                      amPm,
                      style: TextStyle(
                        fontFamily: family,
                        color: widget.theme.effectivePrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                  if (widget.showSeconds) ...[
                    const SizedBox(width: 14),
                    Text(
                      ':$secStr',
                      style: TextStyle(
                        fontFamily: family,
                        color: widget.theme.effectivePrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
