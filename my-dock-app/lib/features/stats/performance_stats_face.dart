import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import '../clock/clock_tick_scheduler.dart';
import 'device_stats_service.dart';

/// Design 4: "The HUD" — Symbol-driven AMOLED heads-up display with a central
/// hero clock surrounded by 4 low-reflow telemetry quadrants and a bottom FPS bar.
class PerformanceStatsFace extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DeviceStatsService? statsService;
  final DateTime Function()? nowProvider;

  const PerformanceStatsFace({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.statsService,
    this.nowProvider,
  });

  @override
  State<PerformanceStatsFace> createState() => _PerformanceStatsFaceState();
}

class _PerformanceStatsFaceState extends State<PerformanceStatsFace> {
  late final ClockTickScheduler _clockScheduler;
  late final DeviceStatsService _statsService;
  Timer? _statsPoller;
  DeviceStatsSnapshot? _stats;
  late DateTime _now;

  double _fps = 60.0;
  double _frameMs = 16.6;
  bool _timingsRegistered = false;

  DateTime _getNow() => widget.nowProvider?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _now = _getNow();
    _statsService = widget.statsService ?? DeviceStatsService();
    _clockScheduler = ClockTickScheduler(
      showSeconds: widget.showSeconds,
      nowProvider: _getNow,
      onTick: (now) {
        if (!mounted) return;
        setState(() => _now = now);
      },
    );
    _pollStats();
    _statsPoller = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _pollStats(),
    );
    try {
      SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
      _timingsRegistered = true;
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant PerformanceStatsFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSeconds != widget.showSeconds) {
      _clockScheduler.updateConfig(showSeconds: widget.showSeconds);
    }
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (!mounted || timings.isEmpty) return;
    final last = timings.last;
    final totalUs = last.totalSpan.inMicroseconds;
    if (totalUs <= 0) return;
    _frameMs = totalUs / 1000.0;
    _fps = (1000000.0 / totalUs).clamp(1.0, 144.0);
  }

  Future<void> _pollStats() async {
    final snap = await _statsService.fetchStats();
    if (!mounted || snap == null) return;
    setState(() => _stats = snap);
  }

  @override
  void dispose() {
    _clockScheduler.dispose();
    _statsPoller?.cancel();
    if (_timingsRegistered) {
      try {
        SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
      } catch (_) {}
    }
    super.dispose();
  }

  String _formatGig(int bytes) {
    if (bytes <= 0) return '0G';
    const gb = 1024 * 1024 * 1024;
    return '${(bytes / gb).toStringAsFixed(1)}G';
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
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now).toLowerCase();
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(_now).toUpperCase();

    final primary = widget.theme.effectivePrimary;
    final secondary = widget.theme.effectiveSecondary;
    final muted = widget.theme.subtleText;
    final mono = widget.theme.fontFamily ?? 'JetBrainsMono';

    final s = _stats;
    final ramFrac = s?.ramUsageFraction ?? 0.0;
    final storageFrac = s?.storageUsageFraction ?? 0.0;

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 720,
        height: 320,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              // Top Quadrants: Battery (Left) & Network Speed (Right)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top-Left: Battery % + Temp
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s != null ? '${s.batteryLevel}%' : '--%',
                            style: TextStyle(
                              fontFamily: mono,
                              color: primary,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            s?.isCharging == true
                                ? Icons.bolt_rounded
                                : Icons.battery_std_rounded,
                            color: secondary,
                            size: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s != null
                            ? '${s.batteryTempC.toStringAsFixed(0)}°C'
                            : '--°C',
                        style: TextStyle(
                          fontFamily: mono,
                          color: muted,
                          fontSize: 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  // Top-Right: Network Up/Down
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.swap_vert_rounded, color: secondary, size: 17),
                          const SizedBox(width: 6),
                          Text(
                            '${s != null ? formatSpeed(s.rxBytesPerSec) : '0 B/s'} ↓',
                            style: TextStyle(
                              fontFamily: mono,
                              color: primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${s != null ? formatSpeed(s.txBytesPerSec) : '0 B/s'} ↑',
                        style: TextStyle(
                          fontFamily: mono,
                          color: muted,
                          fontSize: 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Center Hero: Expanded Clock + Tracked Date (fills space to ~8dp gap)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              hourStr,
                              style: TextStyle(
                                fontFamily: mono,
                                color: primary,
                                fontSize: 132,
                                fontWeight: FontWeight.w500,
                                height: 0.95,
                                letterSpacing: -3.0,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              ':$minStr${widget.showSeconds ? ':$secStr' : ''}',
                              style: TextStyle(
                                fontFamily: mono,
                                color: secondary,
                                fontSize: 132,
                                fontWeight: FontWeight.w400,
                                height: 0.95,
                                letterSpacing: -3.0,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (amPm != null) ...[
                              const SizedBox(width: 12),
                              Text(
                                amPm,
                                style: TextStyle(
                                  fontFamily: mono,
                                  color: muted,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dateStr,
                          style: TextStyle(
                            fontFamily: widget.theme.fontFamily,
                            color: muted,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 3.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Quadrants: RAM (Left) & Storage Ring (Right)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Bottom-Left: RAM
                  SizedBox(
                    width: 210,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.memory_rounded, color: secondary, size: 17),
                            const SizedBox(width: 6),
                            Text(
                              s != null
                                  ? '${_formatGig(s.ramUsedBytes)}/${_formatGig(s.ramTotalBytes)}'
                                  : '--/--',
                              style: TextStyle(
                                fontFamily: mono,
                                color: primary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: ramFrac,
                                  minHeight: 5,
                                  backgroundColor: widget.theme.hairlineBorder,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    secondary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(ramFrac * 100).round()}%',
                              style: TextStyle(
                                fontFamily: mono,
                                color: muted,
                                fontSize: 13,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Bottom-Right: Storage Free + Donut Ring
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.storage_rounded,
                                  color: secondary, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                s != null
                                    ? '${_formatGig(s.storageFreeBytes)} FREE'
                                    : '-- FREE',
                                style: TextStyle(
                                  fontFamily: mono,
                                  color: primary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s != null
                                ? 'of ${_formatGig(s.storageTotalBytes)}'
                                : 'of --',
                            style: TextStyle(
                              fontFamily: mono,
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(46, 46),
                              painter: _StorageDonutPainter(
                                progress: storageFrac,
                                arcColor: primary,
                                trackColor: widget.theme.hairlineBorder,
                              ),
                            ),
                            Text(
                              '${(storageFrac * 100).round()}%',
                              style: TextStyle(
                                fontFamily: mono,
                                color: primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 4),
              // Bottom Center Strip: FPS & Frame Time
              Text(
                'FPS: ${_fps.round()} | FT: ${_frameMs.round()}ms',
                style: TextStyle(
                  fontFamily: mono,
                  color: muted,
                  fontSize: 12,
                  letterSpacing: 1.4,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StorageDonutPainter extends CustomPainter {
  final double progress;
  final Color arcColor;
  final Color trackColor;

  _StorageDonutPainter({
    required this.progress,
    required this.arcColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    const stroke = 4.5;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _StorageDonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arcColor != arcColor ||
        oldDelegate.trackColor != trackColor;
  }
}
