import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Playful Tilted-Overlapping Bold Digital face inspired by Focus Dock.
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

  Widget _tiltedChar(
    String ch,
    double angleRad,
    Color color,
    String family, {
    double fontSize = 148,
  }) {
    return Transform.rotate(
      angle: angleRad,
      child: Text(
        ch,
        style: TextStyle(
          fontFamily: family,
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          height: 0.9,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hourVal = widget.is24Hour
        ? _now.hour
        : (_now.hour % 12 == 0 ? 12 : _now.hour % 12);
    final hourStr = hourVal.toString().padLeft(2, '0');
    final minStr = _now.minute.toString().padLeft(2, '0');
    final secStr = _now.second.toString().padLeft(2, '0');
    final dateStr = DateFormat('EEE, MMM d').format(_now).toUpperCase();
    final family = widget.theme.fontFamily ?? 'SpaceGrotesk';

    final primary = widget.theme.effectivePrimary;
    final secondary = widget.theme.effectiveSecondary;

    return FittedBox(
      fit: BoxFit.contain,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: widget.theme.crossAxisAlignment,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _tiltedChar(hourStr[0], -0.05, primary, family),
              Transform.translate(
                offset: const Offset(-6, 4),
                child: _tiltedChar(hourStr[1], 0.04, primary, family),
              ),
              Transform.translate(
                offset: const Offset(-4, -2),
                child: _tiltedChar(':', -0.03, secondary.withValues(alpha: 0.8), family),
              ),
              Transform.translate(
                offset: const Offset(-6, -4),
                child: _tiltedChar(minStr[0], 0.06, secondary, family),
              ),
              Transform.translate(
                offset: const Offset(-8, 3),
                child: _tiltedChar(minStr[1], -0.05, secondary, family),
              ),
              if (widget.showSeconds) ...[
                const SizedBox(width: 8),
                _tiltedChar(
                  secStr,
                  0.04,
                  widget.theme.subtleText,
                  family,
                  fontSize: 42,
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
              fontWeight: FontWeight.w600,
              letterSpacing: 3.0,
            ),
          ),
        ],
      ),
    );
  }
}
