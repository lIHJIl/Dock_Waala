import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';

/// Compact AMOLED-safe battery level & charging status indicator pill.
class BatteryPill extends StatefulWidget {
  final AmoledTheme theme;
  final Battery? batteryOverride;

  const BatteryPill({
    super.key,
    required this.theme,
    this.batteryOverride,
  });

  @override
  State<BatteryPill> createState() => _BatteryPillState();
}

class _BatteryPillState extends State<BatteryPill> {
  late final Battery _battery;
  StreamSubscription<BatteryState>? _stateSub;
  Timer? _levelPoller;
  int? _level;
  BatteryState _state = BatteryState.unknown;

  @override
  void initState() {
    super.initState();
    _battery = widget.batteryOverride ?? Battery();
    _refreshBattery();
    _stateSub = _battery.onBatteryStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _state = state);
      _refreshLevelOnly();
    });
    _levelPoller = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshLevelOnly(),
    );
  }

  Future<void> _refreshBattery() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (!mounted) return;
      setState(() {
        _level = level;
        _state = state;
      });
    } catch (_) {
      // Ignore on platforms/tests where battery channel is unavailable.
    }
  }

  Future<void> _refreshLevelOnly() async {
    try {
      final level = await _battery.batteryLevel;
      if (!mounted || level == _level) return;
      setState(() => _level = level);
    } catch (_) {}
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _levelPoller?.cancel();
    super.dispose();
  }

  bool get _isCharging =>
      _state == BatteryState.charging || _state == BatteryState.full;

  IconData _batteryIcon() {
    if (_isCharging) return Icons.bolt_rounded;
    final lvl = _level ?? 100;
    if (lvl <= 15) return Icons.battery_alert_rounded;
    if (lvl <= 40) return Icons.battery_3_bar_rounded;
    if (lvl <= 75) return Icons.battery_5_bar_rounded;
    return Icons.battery_full_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final label = _level != null ? '$_level%' : '--%';
    final semanticLabel = _level != null
        ? 'Battery $_level percent${_isCharging ? ', charging' : ''}'
        : 'Battery level unknown';
    final color = _isCharging
        ? widget.theme.effectivePrimary
        : widget.theme.subtleText;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AmoledTheme.canvasBlack,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.theme.hairlineBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_batteryIcon(), size: 16, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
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
