import 'package:material_ui/material_ui.dart';
import '../../core/theme/amoled_theme.dart';
import '../clock/minimal_digital_clock.dart';
import '../media/media_controller.dart';
import '../media/media_widget_card.dart';
import '../pomodoro/pomodoro_controller.dart';
import '../weather/weather_service.dart';
import '../weather/weather_widget_card.dart';

/// Apple StandBy-inspired 2-column split-screen layout on #000000 AMOLED.
class StandBySplitScreen extends StatelessWidget {
  final AmoledTheme theme;
  final bool is24Hour;
  final bool showSeconds;
  final bool weatherEnabled;
  final String weatherCity;
  final String tempUnit;
  final PomodoroController pomodoroController;
  final MediaControllerBridge? mediaBridge;
  final WeatherService? weatherService;
  final DateTime Function()? nowProvider;

  const StandBySplitScreen({
    super.key,
    required this.theme,
    required this.is24Hour,
    required this.showSeconds,
    required this.weatherEnabled,
    required this.weatherCity,
    this.tempUnit = 'C',
    required this.pomodoroController,
    this.mediaBridge,
    this.weatherService,
    this.nowProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Center(
            child: MinimalDigitalClock(
              theme: theme,
              is24Hour: is24Hour,
              showSeconds: showSeconds,
              nowProvider: nowProvider,
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 5,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MediaWidgetCard(
                    theme: theme,
                    bridge: mediaBridge,
                  ),
                  const SizedBox(height: 12),
                  WeatherWidgetCard(
                    theme: theme,
                    enabled: weatherEnabled,
                    city: weatherCity,
                    tempUnit: tempUnit,
                    service: weatherService,
                  ),
                  const SizedBox(height: 12),
                  ListenableBuilder(
                    listenable: pomodoroController,
                    builder: (context, _) {
                      final mins = pomodoroController.remaining.inMinutes
                          .toString()
                          .padLeft(2, '0');
                      final secs = (pomodoroController.remaining.inSeconds % 60)
                          .toString()
                          .padLeft(2, '0');
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A0A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.hairlineBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              color: theme.subtleText,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${pomodoroController.phaseLabel} · $mins:$secs',
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  color: theme.effectiveAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Toggle Focus',
                              icon: Icon(
                                pomodoroController.isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: theme.effectiveAccent,
                                size: 20,
                              ),
                              onPressed: pomodoroController.toggle,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
