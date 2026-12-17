import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'pomodoro_controller.dart';

/// AMOLED-safe circular Pomodoro focus timer with CustomPainter progress ring.
class PomodoroRing extends StatelessWidget {
  final PomodoroController controller;
  final AmoledTheme theme;

  const PomodoroRing({
    super.key,
    required this.controller,
    required this.theme,
  });

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.toString().padLeft(2, '0');
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isBreak = controller.phase != PomodoroPhase.work;
        final ringColor = isBreak
            ? const Color(0xFF00E676).withValues(alpha: theme.dimOpacity)
            : theme.effectiveAccent;

        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(240, 240),
                      painter: _PomodoroRingPainter(
                        progress: controller.progress,
                        trackColor: theme.hairlineBorder,
                        progressColor: ringColor,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.phaseLabel,
                          style: TextStyle(
                            color: theme.subtleText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDuration(controller.remaining),
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            color: theme.effectiveAccent,
                            fontSize: 48,
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${controller.completedToday} / ${controller.dailyTarget} SESSIONS',
                          style: TextStyle(
                            color: theme.subtleText,
                            fontSize: 11,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 36),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ringColor,
                      side: BorderSide(color: ringColor, width: 1.4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    icon: Icon(
                      controller.isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(controller.isRunning ? 'PAUSE' : 'START'),
                    onPressed: controller.toggle,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Reset Timer',
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: theme.subtleText,
                        ),
                        onPressed: controller.reset,
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Skip Phase',
                        icon: Icon(
                          Icons.skip_next_rounded,
                          color: theme.subtleText,
                        ),
                        onPressed: controller.skip,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PomodoroRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  _PomodoroRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;
    const strokeWidth = 6.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PomodoroRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.trackColor != trackColor;
  }
}
