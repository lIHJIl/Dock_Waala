import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'clock_tick_scheduler.dart';

/// Phase R5 Revamp: Arcade Pac-Man Marquee Pill clock face.
///
/// - Fixed classic arcade neon-blue (`#1E3AFF`) double-line maze + `#FFB897`
///   pellets on pure `#000000` AMOLED black (no ghosts), independent of theme.
/// - Centered AMOLED-safe marquee pill (`#E50000` + `#FF7A00` double border)
///   with `Crackman` digits and date in pellet color (`#FFB897`).
/// - Screen-space `#FFD600` Pac-Man enters from off-screen top, turns right to
///   chomp changed digit(s) into crumbs while popping new `#FFB897` digits
///   with a radial pellet burst, then turns down and exits off-screen bottom.
class PacManClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final VoidCallback? onAnimate;
  final DateTime Function()? nowProvider;

  const PacManClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.onAnimate,
    this.nowProvider,
  });

  static const Color mazeBlue = Color(0xFF1E3AFF);
  static const Color pelletPeach = Color(0xFFFFB897);
  static const Color pillRed = Color(0xFFE50000);
  static const Color pillOrange = Color(0xFFFF7A00);
  static const Color pacYellow = Color(0xFFFFD600);
  static const Color arcadeShadow = Color(0xFF2B0B4E);

  @override
  State<PacManClock> createState() => _PacManClockState();
}

class _PacManClockState extends State<PacManClock>
    with SingleTickerProviderStateMixin {
  static const Duration _journeyDuration = Duration(milliseconds: 1350);

  late final ClockTickScheduler _scheduler;
  late final AnimationController _controller;
  late DateTime _now;

  final GlobalKey _stageKey = GlobalKey();
  final List<GlobalKey> _slotKeys = List.generate(6, (_) => GlobalKey());

  List<String> _displayDigits = const [];
  List<String> _prevDigits = const [];
  List<bool> _changedMask = const [];
  List<Rect?> _slotRects = const [];
  Size _stageSize = Size.zero;

  DateTime _getNow() => widget.nowProvider?.call() ?? DateTime.now();

  List<String> _extractDigits(DateTime dt, bool is24h, bool showSeconds) {
    final hourVal = is24h ? dt.hour : (dt.hour % 12 == 0 ? 12 : dt.hour % 12);
    final h = hourVal.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    if (!showSeconds) {
      return [h[0], h[1], m[0], m[1]];
    }
    final s = dt.second.toString().padLeft(2, '0');
    return [h[0], h[1], m[0], m[1], s[0], s[1]];
  }

  @override
  void initState() {
    super.initState();
    _now = _getNow();
    _displayDigits = _extractDigits(_now, widget.is24Hour, widget.showSeconds);
    _prevDigits = List<String>.from(_displayDigits);
    _changedMask = List<bool>.filled(_displayDigits.length, false);

    _controller = AnimationController(vsync: this, duration: _journeyDuration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _prevDigits = List<String>.from(_displayDigits);
            _changedMask = List<bool>.filled(_displayDigits.length, false);
          });
        }
      });

    _scheduler = ClockTickScheduler(
      showSeconds: widget.showSeconds,
      nowProvider: _getNow,
      onTick: _handleTick,
    );
  }

  void _handleTick(DateTime nextNow) {
    if (!mounted) return;
    final nextDigits =
        _extractDigits(nextNow, widget.is24Hour, widget.showSeconds);
    final prevDigits = _displayDigits;

    final changed = List<bool>.generate(
      nextDigits.length,
      (i) => i < prevDigits.length && prevDigits[i] != nextDigits[i],
    );
    final anyChanged = changed.any((c) => c);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    setState(() {
      _now = nextNow;
      _displayDigits = nextDigits;
      if (anyChanged && !reduceMotion) {
        _prevDigits = prevDigits;
        _changedMask = changed;
        _captureSlotGeometry();
      } else {
        _prevDigits = List<String>.from(nextDigits);
        _changedMask = List<bool>.filled(nextDigits.length, false);
      }
    });

    if (anyChanged && !reduceMotion) {
      widget.onAnimate?.call();
      _controller.forward(from: 0);
    }
  }

  void _captureSlotGeometry() {
    final stageBox =
        _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (stageBox == null || !stageBox.hasSize) {
      _slotRects = List<Rect?>.filled(_displayDigits.length, null);
      return;
    }
    _stageSize = stageBox.size;
    _slotRects = List<Rect?>.generate(_displayDigits.length, (i) {
      final box =
          _slotKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return null;
      final topLeft = box.localToGlobal(Offset.zero, ancestor: stageBox);
      return topLeft & box.size;
    });
  }

  @override
  void didUpdateWidget(covariant PacManClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSeconds != widget.showSeconds ||
        oldWidget.is24Hour != widget.is24Hour) {
      _scheduler.updateConfig(showSeconds: widget.showSeconds);
      _displayDigits =
          _extractDigits(_now, widget.is24Hour, widget.showSeconds);
      _prevDigits = List<String>.from(_displayDigits);
      _changedMask = List<bool>.filled(_displayDigits.length, false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scheduler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEE · MMM d').format(_now).toUpperCase();

    return ClipRect(
      child: Container(
        key: _stageKey,
        color: AmoledTheme.canvasBlack,
        width: double.infinity,
        height: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            final isAnimating =
                _controller.isAnimating && _changedMask.any((c) => c);
            final journey = isAnimating
                ? _PacManJourney.compute(
                    t: t,
                    stageSize: _stageSize,
                    slotRects: _slotRects,
                    changedMask: _changedMask,
                  )
                : null;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Fixed Blue Maze Background (no ghosts, theme-independent)
                const RepaintBoundary(
                  child: CustomPaint(
                    painter: _PacManMazePainter(),
                  ),
                ),

                // 2. Centered Marquee Pill with Crackman Time & Date (~40% larger)
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xF0000000),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: PacManClock.pillRed,
                            width: 4.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xCC000000),
                              blurRadius: 22,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: PacManClock.pillOrange,
                              width: 2.5,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 42,
                            vertical: 22,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _buildDigitSlot(0, 124, 84, 140, journey),
                                  _buildDigitSlot(1, 124, 84, 140, journey),
                                  const _ColonGlyph(fontSize: 110),
                                  _buildDigitSlot(2, 124, 84, 140, journey),
                                  _buildDigitSlot(3, 124, 84, 140, journey),
                                  if (widget.showSeconds) ...[
                                    const _ColonGlyph(fontSize: 66),
                                    _buildDigitSlot(4, 72, 54, 90, journey),
                                    _buildDigitSlot(5, 72, 54, 90, journey),
                                  ],
                                  if (amPm != null) ...[
                                    const SizedBox(width: 16),
                                    Text(
                                      amPm,
                                      style: const TextStyle(
                                        fontFamily: 'Crackman',
                                        color: PacManClock.pelletPeach,
                                        fontSize: 36,
                                        letterSpacing: 2.0,
                                        shadows: [
                                          Shadow(
                                            color: PacManClock.arcadeShadow,
                                            offset: Offset(2, 2),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                dateStr,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  color: PacManClock.pelletPeach
                                      .withValues(alpha: 0.82),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 4.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Screen-Space Pac-Man Overlay (enters top -> chomps -> exits bottom)
                if (journey != null)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _PacManOverlayPainter(journey: journey),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDigitSlot(
    int index,
    double fontSize,
    double width,
    double height,
    _PacManJourney? journey,
  ) {
    final newDigit = index < _displayDigits.length ? _displayDigits[index] : '0';
    final oldDigit = index < _prevDigits.length ? _prevDigits[index] : newDigit;
    final isChanged = index < _changedMask.length && _changedMask[index];

    double chompProgress = 1.0;
    if (journey != null && isChanged) {
      final rect = index < _slotRects.length ? _slotRects[index] : null;
      if (rect != null) {
        final raw =
            (journey.chompSweepX - rect.left) / math.max(1.0, rect.width);
        chompProgress = raw.clamp(0.0, 1.0);
      } else {
        chompProgress = ((journey.t - 0.22) / 0.50).clamp(0.0, 1.0);
      }
    }

    return SizedBox(
      key: _slotKeys[index],
      width: width,
      height: height,
      child: _AnimatedDigitSlot(
        oldDigit: oldDigit,
        newDigit: newDigit,
        isChanged: isChanged && journey != null,
        chompProgress: chompProgress,
        fontSize: fontSize,
      ),
    );
  }
}

class _ColonGlyph extends StatelessWidget {
  final double fontSize;
  const _ColonGlyph({required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: TextStyle(
          fontFamily: 'Crackman',
          color: PacManClock.pelletPeach,
          fontSize: fontSize,
          height: 1.0,
          shadows: const [
            Shadow(
              color: PacManClock.arcadeShadow,
              offset: Offset(2, 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDigitSlot extends StatelessWidget {
  final String oldDigit;
  final String newDigit;
  final bool isChanged;
  final double chompProgress;
  final double fontSize;

  const _AnimatedDigitSlot({
    required this.oldDigit,
    required this.newDigit,
    required this.isChanged,
    required this.chompProgress,
    required this.fontSize,
  });

  TextStyle _style(Color color) => TextStyle(
        fontFamily: 'Crackman',
        color: color,
        fontSize: fontSize,
        height: 1.0,
        shadows: const [
          Shadow(
            color: PacManClock.arcadeShadow,
            offset: Offset(3, 3),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (!isChanged) {
      return Center(
        child: Text(
          newDigit,
          style: _style(PacManClock.pelletPeach),
        ),
      );
    }

    final showOld = chompProgress < 0.72;
    final popT = ((chompProgress - 0.50) / 0.50).clamp(0.0, 1.0);
    final popScale =
        popT <= 0 ? 0.0 : (0.68 + 0.32 * Curves.elasticOut.transform(popT));

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (showOld)
          ClipRect(
            clipper: _LeftSweepClipper(
              eatFraction: (chompProgress / 0.72).clamp(0.0, 1.0),
            ),
            child: Opacity(
              opacity: (1.0 - chompProgress * 0.4).clamp(0.0, 1.0),
              child: Text(
                oldDigit,
                style: _style(PacManClock.pelletPeach),
              ),
            ),
          ),
        if (popT > 0)
          Transform.scale(
            scale: popScale,
            child: Opacity(
              opacity: (popT * 2.2).clamp(0.0, 1.0),
              child: Text(
                newDigit,
                style: _style(PacManClock.pelletPeach),
              ),
            ),
          ),
        if (chompProgress > 0.05 && chompProgress < 0.98)
          Positioned.fill(
            child: CustomPaint(
              painter: _DigitCrumbsAndBurstPainter(progress: chompProgress),
            ),
          ),
      ],
    );
  }
}

class _LeftSweepClipper extends CustomClipper<Rect> {
  final double eatFraction;
  const _LeftSweepClipper({required this.eatFraction});

  @override
  Rect getClip(Size size) {
    final left = (size.width * eatFraction).clamp(0.0, size.width);
    return Rect.fromLTRB(left, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(covariant _LeftSweepClipper oldClipper) =>
      oldClipper.eatFraction != eatFraction;
}

class _DigitCrumbsAndBurstPainter extends CustomPainter {
  final double progress;
  const _DigitCrumbsAndBurstPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final pelletPaint = Paint()..style = PaintingStyle.fill;

    // Fading crumbs behind Pac-Man's bite
    if (progress < 0.75) {
      final biteX = size.width * (progress / 0.75);
      final crumbAlpha = (1.0 - progress / 0.75).clamp(0.0, 1.0);
      pelletPaint.color = PacManClock.pelletPeach.withValues(alpha: crumbAlpha);
      for (int i = 0; i < 4; i++) {
        final cx = (biteX - 8 - i * 9).clamp(0.0, size.width);
        final cy = center.dy + math.sin(i * 2.1 + progress * 10) * 14;
        canvas.drawCircle(Offset(cx, cy), 2.5 - i * 0.35, pelletPaint);
      }
    }

    // Radial pellet burst when new digit pops
    if (progress > 0.50) {
      final burstT = ((progress - 0.50) / 0.50).clamp(0.0, 1.0);
      final burstAlpha = (1.0 - burstT).clamp(0.0, 1.0);
      pelletPaint.color = PacManClock.pelletPeach.withValues(alpha: burstAlpha);
      const count = 8;
      for (int i = 0; i < count; i++) {
        final angle = (2 * math.pi / count) * i + 0.3;
        final dist = 10.0 + burstT * 36.0;
        final p = center + Offset(math.cos(angle), math.sin(angle)) * dist;
        canvas.drawCircle(p, 3.2 * (1.0 - burstT * 0.65), pelletPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DigitCrumbsAndBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PacManJourney {
  final double t;
  final Offset position;
  final double angle;
  final double radius;
  final double mouthAngle;
  final double chompSweepX;

  const _PacManJourney({
    required this.t,
    required this.position,
    required this.angle,
    required this.radius,
    required this.mouthAngle,
    required this.chompSweepX,
  });

  static _PacManJourney compute({
    required double t,
    required Size stageSize,
    required List<Rect?> slotRects,
    required List<bool> changedMask,
  }) {
    final w = stageSize.width > 0 ? stageSize.width : 800.0;
    final h = stageSize.height > 0 ? stageSize.height : 360.0;

    Rect? firstRect;
    Rect? lastRect;
    for (int i = 0; i < changedMask.length; i++) {
      if (!changedMask[i]) continue;
      final r = i < slotRects.length ? slotRects[i] : null;
      if (r != null) {
        firstRect ??= r;
        lastRect = r;
      }
    }

    final radius = firstRect != null
        ? (firstRect.height * 0.34).clamp(18.0, 48.0)
        : 34.0;
    final startX = firstRect != null
        ? firstRect.left - radius * 0.35
        : w * 0.42;
    final endX = lastRect != null
        ? lastRect.right + radius * 0.35
        : w * 0.58;
    final rowY = firstRect != null ? firstRect.center.dy : h * 0.46;

    const enterEnd = 0.22;
    const chompEnd = 0.72;

    final mouthAngle =
        0.08 + 0.42 * (0.5 + 0.5 * math.sin(t * math.pi * 16)).abs();

    late final Offset pos;
    late final double angle;
    double sweepX = startX;

    if (t < enterEnd) {
      final p = Curves.easeOutCubic.transform((t / enterEnd).clamp(0.0, 1.0));
      pos = Offset(startX, -radius * 1.4 + (rowY + radius * 1.4) * p);
      angle = math.pi / 2;
    } else if (t < chompEnd) {
      final p = ((t - enterEnd) / (chompEnd - enterEnd)).clamp(0.0, 1.0);
      final turnT = Curves.easeOut.transform((p / 0.16).clamp(0.0, 1.0));
      angle = (math.pi / 2) * (1.0 - turnT);
      sweepX = startX + (endX - startX) * p;
      pos = Offset(sweepX, rowY);
    } else {
      final p = ((t - chompEnd) / (1.0 - chompEnd)).clamp(0.0, 1.0);
      final turnT = Curves.easeOut.transform((p / 0.20).clamp(0.0, 1.0));
      angle = (math.pi / 2) * turnT;
      final exitCurve = Curves.easeInCubic.transform(p);
      sweepX = endX;
      pos = Offset(endX, rowY + (h + radius * 1.6 - rowY) * exitCurve);
    }

    return _PacManJourney(
      t: t,
      position: pos,
      angle: angle,
      radius: radius,
      mouthAngle: mouthAngle,
      chompSweepX: sweepX,
    );
  }
}

class _PacManOverlayPainter extends CustomPainter {
  final _PacManJourney journey;
  const _PacManOverlayPainter({required this.journey});

  @override
  void paint(Canvas canvas, Size size) {
    final center = journey.position;
    final r = journey.radius;

    // Soft glow for arcade presence
    final glowPaint = Paint()
      ..color = PacManClock.pacYellow.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, r * 1.08, glowPaint);

    final pacPaint = Paint()
      ..color = PacManClock.pacYellow
      ..style = PaintingStyle.fill;

    final startAngle = journey.angle + journey.mouthAngle;
    final sweepAngle = 2 * math.pi - 2 * journey.mouthAngle;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      startAngle,
      sweepAngle,
      true,
      pacPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PacManOverlayPainter oldDelegate) =>
      oldDelegate.journey.t != journey.t;
}

/// Fixed classic arcade neon-blue double-line maze + peach pellets (no ghosts).
class _PacManMazePainter extends CustomPainter {
  const _PacManMazePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final wallPaint = Paint()
      ..color = PacManClock.mazeBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final innerWallPaint = Paint()
      ..color = PacManClock.mazeBlue.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Outer double-line arcade border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 10, w - 20, h - 20),
        const Radius.circular(12),
      ),
      wallPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(17, 17, w - 34, h - 34),
        const Radius.circular(8),
      ),
      innerWallPaint,
    );

    // Symmetric maze wall blocks around perimeter
    final blocks = <Rect>[
      // Top row
      Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.15, h * 0.11),
      Rect.fromLTWH(w * 0.28, h * 0.14, w * 0.17, h * 0.11),
      Rect.fromLTWH(w * 0.55, h * 0.14, w * 0.17, h * 0.11),
      Rect.fromLTWH(w * 0.77, h * 0.14, w * 0.15, h * 0.11),
      // Bottom row
      Rect.fromLTWH(w * 0.08, h * 0.75, w * 0.15, h * 0.11),
      Rect.fromLTWH(w * 0.28, h * 0.75, w * 0.17, h * 0.11),
      Rect.fromLTWH(w * 0.55, h * 0.75, w * 0.17, h * 0.11),
      Rect.fromLTWH(w * 0.77, h * 0.75, w * 0.15, h * 0.11),
      // Side blocks
      Rect.fromLTWH(w * 0.08, h * 0.37, w * 0.07, h * 0.26),
      Rect.fromLTWH(w * 0.85, h * 0.37, w * 0.07, h * 0.26),
    ];

    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        wallPaint,
      );
      if (rect.width > 16 && rect.height > 16) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(4)),
          innerWallPaint,
        );
      }
    }

    // Center top/bottom T-dividers
    canvas.drawLine(
      Offset(w * 0.50, 17),
      Offset(w * 0.50, h * 0.24),
      wallPaint,
    );
    canvas.drawLine(
      Offset(w * 0.50, h - 17),
      Offset(w * 0.50, h * 0.76),
      wallPaint,
    );

    // Classic peach pellets along top, bottom, and side lanes
    final pelletPaint = Paint()
      ..color = PacManClock.pelletPeach.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;

    const cols = 14;
    for (int i = 1; i < cols; i++) {
      final px = w * (i / cols);
      if ((px - w * 0.50).abs() > 12) {
        canvas.drawCircle(Offset(px, h * 0.095), 2.5, pelletPaint);
        canvas.drawCircle(Offset(px, h * 0.905), 2.5, pelletPaint);
      }
      if (i <= 2 || i >= cols - 2) {
        canvas.drawCircle(Offset(px, h * 0.31), 2.5, pelletPaint);
        canvas.drawCircle(Offset(px, h * 0.69), 2.5, pelletPaint);
      }
    }

    // 4 Corner Power Pellets
    final powerPaint = Paint()
      ..color = PacManClock.pelletPeach
      ..style = PaintingStyle.fill;
    for (final pt in [
      Offset(w * 0.05, h * 0.20),
      Offset(w * 0.95, h * 0.20),
      Offset(w * 0.05, h * 0.80),
      Offset(w * 0.95, h * 0.80),
    ]) {
      canvas.drawCircle(pt, 5.5, powerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PacManMazePainter oldDelegate) => false;
}
