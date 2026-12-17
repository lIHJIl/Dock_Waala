import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Wraps the standby stage and periodically shifts its position within a bounded
/// offset range to protect AMOLED/OLED displays from static pixel burn-in.
class OledBurnInGuard extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Duration shiftInterval;
  final double maxOffsetDp;
  final Duration animationDuration;

  const OledBurnInGuard({
    super.key,
    required this.child,
    this.enabled = true,
    this.shiftInterval = const Duration(seconds: 60),
    this.maxOffsetDp = 12.0,
    this.animationDuration = const Duration(milliseconds: 1200),
  });

  @override
  State<OledBurnInGuard> createState() => _OledBurnInGuardState();
}

class _OledBurnInGuardState extends State<OledBurnInGuard> {
  // Deterministic 8-point perimeter + center cycle so pixels never dwell.
  static const List<Offset> _pattern = [
    Offset(0.0, 0.0),
    Offset(0.6, -0.5),
    Offset(1.0, 0.0),
    Offset(0.6, 0.6),
    Offset(0.0, 1.0),
    Offset(-0.6, 0.6),
    Offset(-1.0, 0.0),
    Offset(-0.6, -0.6),
    Offset(0.0, -1.0),
  ];

  Timer? _timer;
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTimerIfNeeded();
  }

  @override
  void didUpdateWidget(covariant OledBurnInGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.shiftInterval != widget.shiftInterval) {
      _timer?.cancel();
      _startTimerIfNeeded();
    }
  }

  void _startTimerIfNeeded() {
    if (!widget.enabled) {
      if (_stepIndex != 0) {
        setState(() => _stepIndex = 0);
      }
      return;
    }
    _timer = Timer.periodic(widget.shiftInterval, (_) {
      if (!mounted) return;
      setState(() {
        _stepIndex = (_stepIndex + 1) % _pattern.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Offset get currentOffset {
    if (!widget.enabled) return Offset.zero;
    final unit = _pattern[_stepIndex];
    return Offset(unit.dx * widget.maxOffsetDp, unit.dy * widget.maxOffsetDp);
  }

  @override
  Widget build(BuildContext context) {
    final offset = currentOffset;
    return TweenAnimationBuilder<Offset>(
      tween: Tween<Offset>(begin: Offset.zero, end: offset),
      duration: widget.animationDuration,
      curve: Curves.easeInOut,
      builder: (context, animatedOffset, child) {
        return Transform.translate(
          offset: animatedOffset,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
