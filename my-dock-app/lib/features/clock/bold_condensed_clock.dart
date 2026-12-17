import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';

/// Bold Condensed / Poster clock face using bundled BebasNeue typography.
class BoldCondensedClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const BoldCondensedClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<BoldCondensedClock> createState() => _BoldCondensedClockState();
}

class _BoldCondensedClockState extends State<BoldCondensedClock> {
  Timer? _tickTimer;
  late DateTime _now;

  DateTime _getNow() => widget.nowProvider?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _now = _getNow();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = _getNow());
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pattern = widget.is24Hour
        ? (widget.showSeconds ? 'HH:mm:ss' : 'HH:mm')
        : (widget.showSeconds ? 'h:mm:ss' : 'h:mm');
    final timeStr = DateFormat(pattern).format(_now);
    final amPm = widget.is24Hour ? null : DateFormat('a').format(_now);
    final dateStr = DateFormat('EEEE, MMM d').format(_now).toUpperCase();

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                timeStr,
                style: TextStyle(
                  fontFamily: 'BebasNeue',
                  color: widget.theme.effectiveAccent,
                  fontSize: 184,
                  height: 0.9,
                  letterSpacing: 4.0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (amPm != null) ...[
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    amPm,
                    style: TextStyle(
                      fontFamily: 'BebasNeue',
                      color: widget.theme.subtleText,
                      fontSize: 38,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dateStr,
            style: TextStyle(
              color: widget.theme.subtleText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 4.0,
            ),
          ),
        ],
      ),
    );
  }
}
