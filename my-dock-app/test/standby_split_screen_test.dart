import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/media/media_controller.dart';
import 'package:dock_waala/features/pomodoro/pomodoro_controller.dart';
import 'package:dock_waala/features/standby/standby_split_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeMediaBridge extends MediaControllerBridge {
  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<MediaPlaybackInfo?> getPlaybackState() async =>
      const MediaPlaybackInfo(
        title: 'Midnight Focus',
        artist: 'Lo-Fi Beats',
        isPlaying: true,
      );
}

void main() {
  testWidgets('StandBySplitScreen renders clock, media, weather, and focus card',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final pomodoro = PomodoroController(workMin: 25);
    addTearDown(pomodoro.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: StandBySplitScreen(
              theme: const AmoledTheme(),
              is24Hour: false,
              showSeconds: false,
              weatherEnabled: false,
              weatherCity: 'New Delhi',
              pomodoroController: pomodoro,
              mediaBridge: _FakeMediaBridge(),
              nowProvider: () => DateTime(2026, 12, 17, 19, 40),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('7'), findsOneWidget);
    expect(find.text(':40'), findsOneWidget);
    expect(find.text('Midnight Focus'), findsOneWidget);
    expect(find.text('Weather Off (Enable in Settings)'), findsOneWidget);
    expect(find.text('FOCUS · 25:00'), findsOneWidget);
  });
}
