import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// iOS Liquid Glass-inspired clock face adapted for #000000 AMOLED safety.
class LiquidGlassClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const LiquidGlassClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<LiquidGlassClock> createState() => _LiquidGlassClockState();
}

class _LiquidGlassClockState extends State<LiquidGlassClock> {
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
  void didUpdateWidget(covariant LiquidGlassClock oldWidget) {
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
    final dateStr = DateFormat('EEEE, MMMM d').format(_now);

    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.theme.effectivePrimary.withValues(alpha: 0.12),
              const Color(0xFF070707),
              widget.theme.effectiveSecondary.withValues(alpha: 0.08),
            ],
          ),
          border: Border.all(
            color: widget.theme.effectivePrimary.withValues(alpha: 0.30),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.theme.crossAxisAlignment,
          children: [
            Text(
              dateStr,
              textAlign: widget.theme.textAlign,
              style: TextStyle(
                fontFamily: widget.theme.fontFamily,
                color: widget.theme.subtleText,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  hourStr,
                  style: TextStyle(
                    fontFamily: widget.theme.fontFamily,
                    color: widget.theme.effectivePrimary,
                    fontSize: 120,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -2.5,
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  ':$minStr${widget.showSeconds ? ':$secStr' : ''}',
                  style: TextStyle(
                    fontFamily: widget.theme.fontFamily,
                    color: widget.theme.effectiveSecondary,
                    fontSize: 120,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -2.5,
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (amPm != null) ...[
                  const SizedBox(width: 10),
                  Text(
                    amPm,
                    style: TextStyle(
                      fontFamily: widget.theme.fontFamily,
                      color: widget.theme.subtleText,
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
