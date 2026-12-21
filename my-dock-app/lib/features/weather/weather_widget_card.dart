import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import 'weather_service.dart';

/// AMOLED-safe Open-Meteo weather card for the StandBy split-screen view.
class WeatherWidgetCard extends StatefulWidget {
  final AmoledTheme theme;
  final bool enabled;
  final String city;
  final String tempUnit;
  final WeatherService? service;
  final VoidCallback? onOpenSettings;

  const WeatherWidgetCard({
    super.key,
    required this.theme,
    required this.enabled,
    required this.city,
    this.tempUnit = 'C',
    this.service,
    this.onOpenSettings,
  });

  @override
  State<WeatherWidgetCard> createState() => _WeatherWidgetCardState();
}

class _WeatherWidgetCardState extends State<WeatherWidgetCard> {
  late final WeatherService _service;
  Timer? _poller;
  WeatherSnapshot? _snapshot;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? WeatherService();
    if (widget.enabled) {
      _refresh();
      _poller = Timer.periodic(
        const Duration(minutes: 30),
        (_) => _refresh(),
      );
    }
  }

  @override
  void didUpdateWidget(covariant WeatherWidgetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled || oldWidget.city != widget.city) {
      _poller?.cancel();
      if (widget.enabled) {
        _refresh();
        _poller = Timer.periodic(
          const Duration(minutes: 30),
          (_) => _refresh(),
        );
      } else {
        setState(() => _snapshot = null);
      }
    }
  }

  Future<void> _refresh() async {
    if (!widget.enabled || _loading) return;
    setState(() => _loading = true);
    try {
      final result = await _service.fetchByCity(widget.city);
      if (!mounted) return;
      setState(() {
        _snapshot = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  IconData _weatherIcon(int? code) {
    if (code == null) return Icons.cloud_outlined;
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.cloud_outlined;
    if (code <= 67) return Icons.grain_rounded;
    return Icons.thunderstorm_outlined;
  }

  String _formatTemp(double tempC) {
    if (widget.tempUnit == 'F') {
      return '${(tempC * 9 / 5 + 32).round()}°F';
    }
    return '${tempC.round()}°C';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.theme.hairlineBorder),
      ),
      child: !widget.enabled
          ? InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onOpenSettings,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      color: widget.theme.subtleText,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Weather Off (Enable in Settings)',
                        style: TextStyle(
                          color: widget.theme.subtleText,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (widget.onOpenSettings != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: widget.theme.subtleText,
                      ),
                  ],
                ),
              ),
            )
          : InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _snapshot == null && !_loading ? _refresh : null,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      _weatherIcon(_snapshot?.weatherCode),
                      color: widget.theme.effectiveAccent,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _snapshot?.city ?? widget.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.theme.effectiveAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _snapshot?.conditionLabel ??
                                (_loading ? 'Updating...' : 'Tap to retry'),
                            style: TextStyle(
                              color: widget.theme.subtleText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _snapshot != null
                          ? _formatTemp(_snapshot!.temperatureC)
                          : '--°${widget.tempUnit}',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        color: widget.theme.effectiveAccent,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
