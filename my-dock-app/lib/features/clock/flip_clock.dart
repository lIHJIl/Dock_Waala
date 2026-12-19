import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Pure-Flutter 3D split-flap Retro Flip Clock on an AMOLED-safe dark palette.
class FlipClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const FlipClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<FlipClock> createState() => _FlipClockState();
}

class _FlipClockState extends State<FlipClock> {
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
  void didUpdateWidget(covariant FlipClock oldWidget) {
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
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEE, MMM d').format(_now).toUpperCase();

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
              FlipPanel(
                value: hourStr,
                theme: widget.theme,
                badge: amPm,
                textColor: widget.theme.effectivePrimary,
              ),
              const SizedBox(width: 16),
              FlipPanel(
                value: minStr,
                theme: widget.theme,
                textColor: widget.theme.effectiveSecondary,
              ),
              if (widget.showSeconds) ...[
                const SizedBox(width: 16),
                FlipPanel(
                  value: secStr,
                  theme: widget.theme,
                  textColor: widget.theme.effectiveSecondary,
                  width: 108,
                  height: 124,
                  fontSize: 78,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            dateStr,
            style: TextStyle(
              color: widget.theme.subtleText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 3.0,
            ),
          ),
        ],
      ),
    );
  }
}

/// Single split-flap card displaying a two-digit segment with a 3D fold on change.
class FlipPanel extends StatefulWidget {
  final String value;
  final AmoledTheme theme;
  final String? badge;
  final Color? textColor;
  final double width;
  final double height;
  final double fontSize;

  const FlipPanel({
    super.key,
    required this.value,
    required this.theme,
    this.badge,
    this.textColor,
    this.width = 160,
    this.height = 176,
    this.fontSize = 122,
  });

  @override
  State<FlipPanel> createState() => _FlipPanelState();
}

class _FlipPanelState extends State<FlipPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late String _current;
  late String _previous;

  @override
  void initState() {
    super.initState();
    _current = widget.value;
    _previous = widget.value;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didUpdateWidget(covariant FlipPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _current) {
      _previous = _current;
      _current = widget.value;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildHalf(String text, {required bool isTop}) {
    return ClipRect(
      child: Align(
        alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: isTop ? const Color(0xFF0E0E0E) : const Color(0xFF090909),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.theme.hairlineBorder,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              fontFamily: widget.theme.fontFamily ?? 'BebasNeue',
              color: widget.textColor ?? widget.theme.effectivePrimary,
              fontSize: widget.fontSize,
              height: 1.0,
              letterSpacing: 2.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height + 2,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final isAnimating = _controller.isAnimating;
          final firstHalf = t < 0.5;

          return Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHalf(_current, isTop: true),
                  const SizedBox(height: 1.5),
                  _buildHalf(
                    isAnimating && firstHalf ? _previous : _current,
                    isTop: false,
                  ),
                ],
              ),
              if (isAnimating && firstHalf)
                Positioned(
                  top: 0,
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateX(-t * math.pi),
                    child: _buildHalf(_previous, isTop: true),
                  ),
                ),
              if (isAnimating && !firstHalf)
                Positioned(
                  bottom: 0,
                  child: Transform(
                    alignment: Alignment.topCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateX((1.0 - t) * math.pi),
                    child: _buildHalf(_current, isTop: false),
                  ),
                ),
              if (widget.badge != null)
                Positioned(
                  top: 10,
                  left: 12,
                  child: Text(
                    widget.badge!,
                    style: TextStyle(
                      color: widget.theme.subtleText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
