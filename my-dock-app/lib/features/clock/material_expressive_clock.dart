import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Material 3 expressive-inspired clock face adapted for #000000 AMOLED safety.
class MaterialExpressiveClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const MaterialExpressiveClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<MaterialExpressiveClock> createState() =>
      _MaterialExpressiveClockState();
}

class _MaterialExpressiveClockState extends State<MaterialExpressiveClock> {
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
  void didUpdateWidget(covariant MaterialExpressiveClock oldWidget) {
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
    final hourValue = widget.is24Hour
        ? _now.hour
        : (_now.hour % 12 == 0 ? 12 : _now.hour % 12);
    final hourStr = hourValue.toString().padLeft(2, '0');
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final dateStr = DateFormat('EEE, MMM d').format(_now);
    final family = widget.theme.fontFamily ?? 'JetBrainsMono';

    return FittedBox(
      fit: BoxFit.contain,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            decoration: BoxDecoration(
              color: widget.theme.effectivePrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: widget.theme.effectivePrimary.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Text(
              hourStr,
              style: TextStyle(
                fontFamily: family,
                color: widget.theme.effectivePrimary,
                fontSize: 108,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            decoration: BoxDecoration(
              color: widget.theme.effectiveSecondary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: widget.theme.effectiveSecondary.withValues(alpha: 0.30),
                width: 1.5,
              ),
            ),
            child: Text(
              minStr,
              style: TextStyle(
                fontFamily: family,
                color: widget.theme.effectiveSecondary,
                fontSize: 108,
                fontWeight: FontWeight.w400,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.theme.crossAxisAlignment,
            children: [
              if (!widget.is24Hour)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.theme.effectiveSecondary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    DateFormat('a').format(_now),
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.effectiveSecondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (widget.showSeconds) ...[
                const SizedBox(height: 10),
                Text(
                  secStr,
                  style: TextStyle(
                    fontFamily: family,
                    color: widget.theme.subtleText,
                    fontSize: 28,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                dateStr,
                textAlign: widget.theme.textAlign,
                style: TextStyle(
                  fontFamily: widget.theme.fontFamily,
                  color: widget.theme.subtleText,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
