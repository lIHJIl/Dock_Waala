import 'dart:async';
import 'package:material_ui/material_ui.dart';

/// Subtle true-black pixel-masking grid overlay that flips phase every minute
/// to give AMOLED subpixels regular rest and reduce burn-in risk.
class OledBurnInGrid extends StatefulWidget {
  final bool enabled;
  final Duration flipInterval;
  final double spacing;
  final double lineWidth;

  const OledBurnInGrid({
    super.key,
    this.enabled = true,
    this.flipInterval = const Duration(minutes: 1),
    this.spacing = 4.0,
    this.lineWidth = 1.0,
  });

  @override
  State<OledBurnInGrid> createState() => _OledBurnInGridState();
}

class _OledBurnInGridState extends State<OledBurnInGrid> {
  Timer? _timer;
  int _phase = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant OledBurnInGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.flipInterval != widget.flipInterval) {
      _timer?.cancel();
      _syncTimer();
    }
  }

  void _syncTimer() {
    if (!widget.enabled) return;
    _timer = Timer.periodic(widget.flipInterval, (_) {
      if (!mounted) return;
      setState(() => _phase = (_phase + 1) % 2);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final effectiveDpr = dpr > 0 ? dpr : 1.0;
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          key: ValueKey<int>(_phase),
          painter: _BurnInGridPainter(
            phase: _phase,
            spacing: widget.spacing / effectiveDpr,
            lineWidth: widget.lineWidth / effectiveDpr,
          ),
        ),
      ),
    );
  }
}

class _BurnInGridPainter extends CustomPainter {
  final int phase;
  final double spacing;
  final double lineWidth;

  const _BurnInGridPainter({
    required this.phase,
    required this.spacing,
    required this.lineWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x8A000000)
      ..strokeWidth = lineWidth;

    final offset = phase == 0 ? 0.0 : spacing / 2.0;

    for (double x = offset; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = offset; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurnInGridPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.spacing != spacing ||
        oldDelegate.lineWidth != lineWidth;
  }
}
