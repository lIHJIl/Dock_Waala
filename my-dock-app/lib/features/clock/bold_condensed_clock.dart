import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Bold Condensed / Poster clock face using bundled BebasNeue typography.
class BoldCondensedClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const BoldCondensedClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<BoldCondensedClock> createState() => _BoldCondensedClockState();
}

class _BoldCondensedClockState extends State<BoldCondensedClock> {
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
  void didUpdateWidget(covariant BoldCondensedClock oldWidget) {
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
    final hourStr = widget.is24Hour
        ? hourVal.toString().padLeft(2, '0')
        : hourVal.toString();
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEEE, MMM d').format(_now).toUpperCase();
    final family = widget.theme.fontFamily ?? 'BebasNeue';

    return FittedBox(
      fit: BoxFit.contain,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.theme.crossAxisAlignment,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hourStr,
                style: TextStyle(
                  fontFamily: family,
                  color: widget.theme.effectivePrimary,
                  fontSize: 184,
                  height: 0.9,
                  letterSpacing: 4.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                ':$minStr${widget.showSeconds ? ':$secStr' : ''}',
                style: TextStyle(
                  fontFamily: family,
                  color: widget.theme.effectiveSecondary,
                  fontSize: 184,
                  height: 0.9,
                  letterSpacing: 4.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (amPm != null) ...[
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    amPm,
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.subtleText,
                      fontSize: 38,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dateStr,
            textAlign: widget.theme.textAlign,
            style: TextStyle(
              fontFamily: widget.theme.fontFamily,
              color: widget.theme.subtleText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 4.0,
            ),
          ),
        ],
      ),
    );
  }
}
