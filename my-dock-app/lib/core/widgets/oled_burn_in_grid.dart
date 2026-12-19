import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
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
  ui.Image? _tileImage;
  double? _cachedTileSize;
  double? _cachedLineWidth;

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
    if (oldWidget.spacing != widget.spacing ||
        oldWidget.lineWidth != widget.lineWidth) {
      _tileImage?.dispose();
      _tileImage = null;
    }
  }

  void _syncTimer() {
    if (!widget.enabled) return;
    _timer = Timer.periodic(widget.flipInterval, (_) {
      if (!mounted) return;
      setState(() => _phase = (_phase + 1) % 2);
    });
  }

  ui.Image _ensureTile(double tilePx, double linePx) {
    final existing = _tileImage;
    if (existing != null &&
        _cachedTileSize == tilePx &&
        _cachedLineWidth == linePx) {
      return existing;
    }
    existing?.dispose();

    final sizeInt = tilePx.round().clamp(2, 64);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..color = const Color(0x8A000000)
      ..strokeWidth = linePx;

    canvas.drawLine(
      Offset(0, linePx / 2),
      Offset(sizeInt.toDouble(), linePx / 2),
      paint,
    );
    canvas.drawLine(
      Offset(linePx / 2, 0),
      Offset(linePx / 2, sizeInt.toDouble()),
      paint,
    );

    final picture = recorder.endRecording();
    final image = picture.toImageSync(sizeInt, sizeInt);
    picture.dispose();

    _tileImage = image;
    _cachedTileSize = tilePx;
    _cachedLineWidth = linePx;
    return image;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tileImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final effectiveDpr = dpr > 0 ? dpr : 1.0;
    final tileImage = _ensureTile(widget.spacing, widget.lineWidth);
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: CustomPaint(
            key: ValueKey<int>(_phase),
            isComplex: true,
            willChange: false,
            painter: _BurnInGridPainter(
              phase: _phase,
              tileImage: tileImage,
              spacing: widget.spacing / effectiveDpr,
              effectiveDpr: effectiveDpr,
            ),
          ),
        ),
      ),
    );
  }
}

class _BurnInGridPainter extends CustomPainter {
  final int phase;
  final ui.Image tileImage;
  final double spacing;
  final double effectiveDpr;

  const _BurnInGridPainter({
    required this.phase,
    required this.tileImage,
    required this.spacing,
    required this.effectiveDpr,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shift = phase == 0 ? 0.0 : spacing / 2.0;
    final invScale = 1.0 / effectiveDpr;
    final matrix = Float64List.fromList([
      invScale, 0, 0, 0,
      0, invScale, 0, 0,
      0, 0, 1, 0,
      shift, shift, 0, 1,
    ]);
    final shader = ui.ImageShader(
      tileImage,
      ui.TileMode.repeated,
      ui.TileMode.repeated,
      matrix,
    );
    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _BurnInGridPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.tileImage != tileImage ||
        oldDelegate.spacing != spacing ||
        oldDelegate.effectiveDpr != effectiveDpr;
  }
}
