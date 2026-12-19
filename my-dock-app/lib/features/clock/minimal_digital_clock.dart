import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Phase 1 Ultra-Minimal Digital Clock + Date on true-black AMOLED canvas.
class MinimalDigitalClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const MinimalDigitalClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<MinimalDigitalClock> createState() => _MinimalDigitalClockState();
}

class _MinimalDigitalClockState extends State<MinimalDigitalClock> {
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
  void didUpdateWidget(covariant MinimalDigitalClock oldWidget) {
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
    final pattern = widget.is24Hour
        ? (widget.showSeconds ? 'HH:mm:ss' : 'HH:mm')
        : (widget.showSeconds ? 'h:mm:ss' : 'h:mm');
    final timeStr = DateFormat(pattern).format(_now);
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEE, MMM d').format(_now);

    return FittedBox(
      fit: BoxFit.contain,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                timeStr,
                style: TextStyle(
                  color: widget.theme.effectiveAccent,
                  fontSize: 136,
                  fontWeight: FontWeight.w200,
                  letterSpacing: -3.0,
                  height: 1.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (amPm != null) ...[
                const SizedBox(width: 10),
                Text(
                  amPm,
                  style: TextStyle(
                    color: widget.theme.subtleText,
                    fontSize: 28,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dateStr.toUpperCase(),
            style: TextStyle(
              color: widget.theme.subtleText,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              letterSpacing: 3.0,
            ),
          ),
        ],
      ),
    );
  }
}
