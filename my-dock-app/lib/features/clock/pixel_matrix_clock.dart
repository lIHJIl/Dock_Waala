import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';

/// Retro Pixel / LED-inspired clock face using bundled Silkscreen typography.
class PixelMatrixClock extends StatefulWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final DateTime Function()? nowProvider;

  const PixelMatrixClock({
    super.key,
    required this.theme,
    this.is24Hour = false,
    this.showSeconds = false,
    this.nowProvider,
  });

  @override
  State<PixelMatrixClock> createState() => _PixelMatrixClockState();
}

class _PixelMatrixClockState extends State<PixelMatrixClock> {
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
    final dateStr = DateFormat('EEE MMM d').format(_now).toUpperCase();

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
            decoration: BoxDecoration(
              color: AmoledTheme.canvasBlack,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.theme.hairlineBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    fontFamily: 'Silkscreen',
                    color: widget.theme.effectiveAccent,
                    fontSize: 84,
                    height: 1.0,
                    letterSpacing: 2.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (amPm != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    amPm,
                    style: TextStyle(
                      fontFamily: 'Silkscreen',
                      color: widget.theme.subtleText,
                      fontSize: 22,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            dateStr,
            style: TextStyle(
              fontFamily: 'Silkscreen',
              color: widget.theme.subtleText,
              fontSize: 16,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }
}
