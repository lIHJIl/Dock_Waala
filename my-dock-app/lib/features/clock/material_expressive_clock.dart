import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Material 3 Expressive-inspired AMOLED clock: asymmetric stadium capsule
/// for `HH` paired with a slightly rotated soft squircle for `MM`.
/// Uses thin dim-scaled outlines on pure `#000000` for burn-in safety.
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
    final hourVal = widget.is24Hour
        ? _now.hour
        : (_now.hour % 12 == 0 ? 12 : _now.hour % 12);
    final hourStr = hourVal.toString().padLeft(2, '0');
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEE · d MMM').format(_now).toUpperCase();
    final family = widget.theme.fontFamily ?? 'JetBrainsMono';
    final dim = widget.theme.clampedDim;
    final primaryBorder = widget.theme.accentColor.withValues(
      alpha: (0.34 * dim).clamp(0.12, 0.38),
    );
    final secondaryBorder = widget.theme.secondaryAccent.withValues(
      alpha: (0.34 * dim).clamp(0.12, 0.38),
    );
    final badgeText = widget.theme.secondaryAccent.withValues(
      alpha: (0.85 * dim).clamp(0.25, 0.85),
    );

    return FittedBox(
      fit: BoxFit.contain,
      alignment: widget.theme.fittedAlignment,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.theme.crossAxisAlignment,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Stadium capsule for Hours
              ConstrainedBox(
                constraints:
                    const BoxConstraints(minWidth: 164, minHeight: 156),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: AmoledTheme.canvasBlack,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: primaryBorder, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    hourStr,
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.effectivePrimary,
                      fontSize: 102,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Rotated soft squircle for Minutes
              Padding(
                padding: const EdgeInsets.all(8),
                child: Transform.rotate(
                  angle: 0.04,
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(minWidth: 164, minHeight: 156),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: AmoledTheme.canvasBlack,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: secondaryBorder, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        minStr,
                        style: TextStyle(
                          fontFamily: family,
                          color: widget.theme.effectiveSecondary,
                          fontSize: 102,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: AmoledTheme.canvasBlack,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: widget.theme.hairlineBorder, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dateStr,
                  style: TextStyle(
                    fontFamily: family,
                    color: badgeText,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.2,
                  ),
                ),
                if (amPm != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    amPm,
                    style: TextStyle(
                      fontFamily: family,
                      color: widget.theme.effectivePrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
                if (widget.showSeconds) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 44),
                    child: Text(
                      ':$secStr',
                      style: TextStyle(
                        fontFamily: family,
                        color: widget.theme.effectivePrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
