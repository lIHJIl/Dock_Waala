import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Stacked editorial poster clock face: giant `HH` over `MM` with a `1px`
/// divider and a vertical date/seconds rail on the side.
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
    final hourStr = hourVal.toString().padLeft(2, '0');
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dayStr = DateFormat('EEE').format(_now).toUpperCase();
    final monthStr = DateFormat('MMM').format(_now).toUpperCase();
    final dateNumStr = DateFormat('dd').format(_now);
    final family = widget.theme.fontFamily ?? 'BebasNeue';
    final isBebas = family == 'BebasNeue';
    final digitHeight = isBebas ? 0.88 : 0.98;
    final dim = widget.theme.clampedDim;
    final railSecondary = widget.theme.secondaryAccent.withValues(
      alpha: (0.85 * dim).clamp(0.24, 0.85),
    );

    final stackedDigits = IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.theme.crossAxisAlignment,
        children: [
          Text(
            hourStr,
            style: TextStyle(
              fontFamily: family,
              color: widget.theme.effectivePrimary,
              fontSize: 138,
              fontWeight: FontWeight.w400,
              height: digitHeight,
              letterSpacing: 2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(height: isBebas ? 4 : 6),
          Container(
            height: 1.5,
            color: widget.theme.hairlineBorder,
          ),
          SizedBox(height: isBebas ? 6 : 8),
          Text(
            minStr,
            style: TextStyle(
              fontFamily: family,
              color: widget.theme.effectiveSecondary,
              fontSize: 138,
              fontWeight: FontWeight.w400,
              height: digitHeight,
              letterSpacing: 2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    final dateRail = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 52),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (amPm != null) ...[
            Text(
              amPm,
              style: TextStyle(
                fontFamily: family,
                color: widget.theme.effectivePrimary,
                fontSize: 22,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            dayStr,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              color: railSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            monthStr,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              color: widget.theme.effectivePrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dateNumStr,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              color: railSecondary,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (widget.showSeconds) ...[
            const SizedBox(height: 12),
            Text(
              ':$secStr',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                color: widget.theme.effectivePrimary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );

    return FittedBox(
      fit: BoxFit.contain,
      alignment: widget.theme.fittedAlignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            stackedDigits,
            const SizedBox(width: 24),
            Container(
              width: 1.5,
              height: 210,
              color: widget.theme.hairlineBorder,
            ),
            const SizedBox(width: 24),
            dateRail,
          ],
        ),
      ),
    );
  }
}
