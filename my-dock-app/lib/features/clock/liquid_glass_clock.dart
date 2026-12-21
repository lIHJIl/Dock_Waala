import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Specular Liquid-Glass AMOLED clock: dim-scaled top rim highlight + subtle
/// diagonal sheen on `#000000` with a floating translucent date capsule.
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
    final dateStr = DateFormat('EEEE, MMM d').format(_now);
    final family = widget.theme.fontFamily;
    final dim = widget.theme.clampedDim;
    final compactFont =
        family == null || family == 'SpaceGrotesk' || family == 'Fraunces';
    final letterGap = compactFont ? -2.0 : 1.0;
    final weight = (family == 'Silkscreen' || family == 'BebasNeue')
        ? FontWeight.w400
        : FontWeight.w400;

    final rimColor = Colors.white.withValues(
      alpha: (0.28 * dim).clamp(0.08, 0.28),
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
            padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: rimColor, width: 1.4),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.05 * dim),
                  AmoledTheme.canvasBlack,
                  widget.theme.accentColor.withValues(alpha: 0.04 * dim),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: widget.theme.crossAxisAlignment,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      hourStr,
                      style: TextStyle(
                        fontFamily: family,
                        color: widget.theme.effectivePrimary,
                        fontSize: 118,
                        fontWeight: weight,
                        letterSpacing: letterGap,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      ':$minStr',
                      style: TextStyle(
                        fontFamily: family,
                        color: widget.theme.effectiveSecondary,
                        fontSize: 118,
                        fontWeight: weight,
                        letterSpacing: letterGap,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (widget.showSeconds) ...[
                      const SizedBox(width: 8),
                      Text(
                        ':$secStr',
                        style: TextStyle(
                          fontFamily: family,
                          color: dateColor,
                          fontSize: 46,
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                    if (amPm != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        amPm,
                        style: TextStyle(
                          fontFamily: family,
                          color: dateColor,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: (0.18 * dim).clamp(0.06, 0.18),
                ),
              ),
              color: Colors.white.withValues(alpha: 0.03 * dim),
            ),
            child: Text(
              dateStr,
              style: TextStyle(
                fontFamily: family,
                color: dateColor,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
