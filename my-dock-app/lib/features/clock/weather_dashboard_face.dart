import 'dart:async';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import '../weather/weather_service.dart';
import 'clock_tick_scheduler.dart';

/// Sun/Moon Phase Arc & Detailed Weather Dashboard inspired by Focus Dock.
/// Works offline with local Moon Phase + Clock, and adds Open-Meteo metrics
/// when [weatherEnabled] is true.
class WeatherDashboardFace extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final bool weatherEnabled;
  final String weatherCity;
  final String tempUnit;
  final WeatherService? service;
  final DateTime Function()? nowProvider;

  const WeatherDashboardFace({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.weatherEnabled = false,
    this.weatherCity = 'New Delhi',
    this.tempUnit = 'C',
    this.service,
    this.nowProvider,
  });

  /// Returns moon illumination age fraction in [0, 1) and human-readable phase name.
  static (double fraction, String name) calculateMoonPhase(DateTime date) {
    // Reference known New Moon: 2000-01-06 18:14 UTC
    final ref = DateTime.utc(2000, 1, 6, 18, 14);
    final diffDays = date.toUtc().difference(ref).inMinutes / 1440.0;
    const synodicMonth = 29.53058867;
    final fraction = ((diffDays % synodicMonth) + synodicMonth) % synodicMonth / synodicMonth;

    final String name;
    if (fraction < 0.0625 || fraction >= 0.9375) {
      name = 'New Moon';
    } else if (fraction < 0.1875) {
      name = 'Waxing Crescent';
    } else if (fraction < 0.3125) {
      name = 'First Quarter';
    } else if (fraction < 0.4375) {
      name = 'Waxing Gibbous';
    } else if (fraction < 0.5625) {
      name = 'Full Moon';
    } else if (fraction < 0.6875) {
      name = 'Waning Gibbous';
    } else if (fraction < 0.8125) {
      name = 'Last Quarter';
    } else {
      name = 'Waning Crescent';
    }
    return (fraction, name);
  }

  @override
  State<WeatherDashboardFace> createState() => _WeatherDashboardFaceState();
}

class _WeatherDashboardFaceState extends State<WeatherDashboardFace> {
  late final ClockTickScheduler _scheduler;
  late final WeatherService _service;
  Timer? _weatherPoller;
  WeatherSnapshot? _snapshot;
  late DateTime _now;

  DateTime _getNow() => widget.nowProvider?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _now = _getNow();
    _service = widget.service ?? WeatherService();
    _scheduler = ClockTickScheduler(
      showSeconds: widget.showSeconds,
      nowProvider: _getNow,
      onTick: (now) {
        if (!mounted) return;
        setState(() => _now = now);
      },
    );
    if (widget.weatherEnabled) {
      _refreshWeather();
      _weatherPoller = Timer.periodic(
        const Duration(minutes: 30),
        (_) => _refreshWeather(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant WeatherDashboardFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSeconds != widget.showSeconds) {
      _scheduler.updateConfig(showSeconds: widget.showSeconds);
    }
    if (oldWidget.weatherEnabled != widget.weatherEnabled ||
        oldWidget.weatherCity != widget.weatherCity) {
      _weatherPoller?.cancel();
      if (widget.weatherEnabled) {
        _refreshWeather();
        _weatherPoller = Timer.periodic(
          const Duration(minutes: 30),
          (_) => _refreshWeather(),
        );
      } else {
        setState(() => _snapshot = null);
      }
    }
  }

  Future<void> _refreshWeather() async {
    if (!widget.weatherEnabled) return;
    try {
      final res = await _service.fetchByCity(widget.weatherCity);
      if (!mounted) return;
      setState(() => _snapshot = res);
    } catch (_) {}
  }

  @override
  void dispose() {
    _scheduler.dispose();
    _weatherPoller?.cancel();
    super.dispose();
  }

  String _formatTemp(double tempC) {
    if (widget.tempUnit == 'F') {
      return '${(tempC * 9 / 5 + 32).round()}°F';
    }
    return '${tempC.round()}°C';
  }

  double _sunProgress(DateTime? sunrise, DateTime? sunset) {
    if (sunrise == null || sunset == null) {
      // Fallback daytime curve 06:00 -> 18:00
      final mins = _now.hour * 60 + _now.minute;
      return ((mins - 360) / 720.0).clamp(0.0, 1.0);
    }
    final total = sunset.difference(sunrise).inMinutes;
    if (total <= 0) return 0.5;
    return (_now.difference(sunrise).inMinutes / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final (moonFraction, moonName) = WeatherDashboardFace.calculateMoonPhase(_now);
    final pattern = widget.is24Hour
        ? (widget.showSeconds ? 'HH:mm:ss' : 'HH:mm')
        : (widget.showSeconds ? 'h:mm:ss a' : 'h:mm a');
    final timeStr = DateFormat(pattern).format(_now);
    final sunProgress = _sunProgress(_snapshot?.sunrise, _snapshot?.sunset);
    final sunriseStr = _snapshot?.sunrise != null
        ? DateFormat('HH:mm').format(_snapshot!.sunrise!)
        : '06:00';
    final sunsetStr = _snapshot?.sunset != null
        ? DateFormat('HH:mm').format(_snapshot!.sunset!)
        : '18:00';

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 720,
        height: 260,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF070707),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: widget.theme.hairlineBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 42,
                          height: 42,
                          child: CustomPaint(
                            painter: _MoonPainter(
                              fraction: moonFraction,
                              litColor: widget.theme.effectivePrimary,
                              shadowColor: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                moonName,
                                style: TextStyle(
                                  fontFamily: widget.theme.fontFamily,
                                  color: widget.theme.effectivePrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                DateFormat('EEE, MMM d').format(_now),
                                style: TextStyle(
                                  color: widget.theme.subtleText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 82,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _SunArcPainter(
                          progress: sunProgress,
                          arcColor: widget.theme.effectiveSecondary.withValues(alpha: 0.5),
                          sunColor: widget.theme.effectivePrimary,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sunrise $sunriseStr',
                          style: TextStyle(
                            color: widget.theme.subtleText,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Sunset $sunsetStr',
                          style: TextStyle(
                            color: widget.theme.subtleText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF070707),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: widget.theme.hairlineBorder),
                ),
                child: Column(
                  crossAxisAlignment: widget.theme.crossAxisAlignment,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontFamily: widget.theme.fontFamily,
                        color: widget.theme.effectivePrimary,
                        fontSize: 44,
                        fontWeight: FontWeight.w300,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (!widget.weatherEnabled) ...[
                      Text(
                        'Weather off · Enable in Settings',
                        style: TextStyle(
                          color: widget.theme.subtleText,
                          fontSize: 14,
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _snapshot?.city ?? widget.weatherCity,
                                style: TextStyle(
                                  color: widget.theme.effectiveSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _snapshot?.conditionLabel ?? 'Updating...',
                                style: TextStyle(
                                  color: widget.theme.subtleText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _snapshot != null
                                ? _formatTemp(_snapshot!.temperatureC)
                                : '--°${widget.tempUnit}',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              color: widget.theme.effectivePrimary,
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _metric(
                            'Humidity',
                            _snapshot?.humidity != null
                                ? '${_snapshot!.humidity}%'
                                : '--',
                          ),
                          _metric(
                            'Wind',
                            _snapshot?.windSpeedKmh != null
                                ? '${_snapshot!.windSpeedKmh!.round()} km/h'
                                : '--',
                          ),
                          _metric(
                            'Pressure',
                            _snapshot?.pressureHpa != null
                                ? '${_snapshot!.pressureHpa!.round()} mb'
                                : '--',
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: widget.theme.subtleText, fontSize: 11),
        ),
        Text(
          value,
          style: TextStyle(
            color: widget.theme.effectiveSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MoonPainter extends CustomPainter {
  final double fraction;
  final Color litColor;
  final Color shadowColor;

  _MoonPainter({
    required this.fraction,
    required this.litColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;
    canvas.drawCircle(center, radius, Paint()..color = shadowColor);

    final illumination = (1 - math.cos(2 * math.pi * fraction)) / 2;
    final waxing = fraction < 0.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final path = Path()
      ..addArc(
        rect,
        waxing ? -math.pi / 2 : math.pi / 2,
        math.pi,
      )
      ..close();
    if (illumination > 0.05) {
      canvas.drawPath(path, Paint()..color = litColor.withValues(alpha: 0.9));
    }
    if (illumination > 0.55) {
      canvas.drawCircle(
        center,
        radius * (illumination - 0.35).clamp(0.2, 1.0),
        Paint()..color = litColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MoonPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.litColor != litColor;
}

class _SunArcPainter extends CustomPainter {
  final double progress;
  final Color arcColor;
  final Color sunColor;

  _SunArcPainter({
    required this.progress,
    required this.arcColor,
    required this.sunColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radiusX = size.width / 2 - 12;
    final radiusY = size.height - 16;

    final path = Path();
    for (int i = 0; i <= 40; i++) {
      final t = i / 40.0;
      final angle = math.pi * (1.0 - t);
      final x = center.dx + radiusX * math.cos(angle);
      final y = center.dy - radiusY * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = arcColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final sunAngle = math.pi * (1.0 - progress.clamp(0.0, 1.0));
    final sunOffset = Offset(
      center.dx + radiusX * math.cos(sunAngle),
      center.dy - radiusY * math.sin(sunAngle),
    );
    canvas.drawCircle(sunOffset, 6.0, Paint()..color = sunColor);
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.sunColor != sunColor;
}
