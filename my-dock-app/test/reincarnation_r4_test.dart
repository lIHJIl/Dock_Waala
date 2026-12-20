import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/features/stats/device_stats_service.dart';
import 'package:dock_waala/features/stats/performance_stats_face.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeStatsService extends DeviceStatsService {
  @override
  Future<DeviceStatsSnapshot?> fetchStats() async {
    return const DeviceStatsSnapshot(
      rxBytesPerSec: 1500000,
      txBytesPerSec: 256000,
      ramUsedBytes: 4 * 1024 * 1024 * 1024,
      ramTotalBytes: 8 * 1024 * 1024 * 1024,
      storageUsedBytes: 100 * 1024 * 1024 * 1024,
      storageTotalBytes: 256 * 1024 * 1024 * 1024,
      batteryLevel: 85,
      batteryTempC: 34.2,
      batteryVoltageMv: 4120,
      isCharging: true,
      deviceModel: 'Pixel 8',
      androidVersion: '14',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('formatBytes and formatSpeed format units accurately', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(512), '512 B');
    expect(formatBytes(2048), '2 KB');
    expect(formatBytes(5 * 1024 * 1024), '5.0 MB');
    expect(formatBytes(2 * 1024 * 1024 * 1024), '2.0 GB');

    expect(formatSpeed(0), '0 B/s');
    expect(formatSpeed(500), '500 B/s');
    expect(formatSpeed(2048), '2.0 KB/s');
    expect(formatSpeed(2 * 1024 * 1024), '2.00 MB/s');
  });

  test('DeviceStatsService computes live network speed delta from channel',
      () async {
    const channel = MethodChannel('com.dockwaala/stats');
    int callCount = 0;
    var currentNow = DateTime(2026, 12, 20, 19, 0, 0);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      callCount++;
      return <String, dynamic>{
        'rxBytes': callCount == 1 ? 1000 : 3000,
        'txBytes': callCount == 1 ? 500 : 1500,
        'ramUsedBytes': 4000,
        'ramTotalBytes': 8000,
        'storageUsedBytes': 10000,
        'storageTotalBytes': 20000,
        'batteryLevel': 80,
        'batteryTempC': 33.5,
        'batteryVoltageMv': 4100,
        'isCharging': false,
        'deviceModel': 'Test Phone',
        'androidVersion': '14',
      };
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final service = DeviceStatsService(nowProvider: () => currentNow);
    final first = await service.fetchStats();
    expect(first!.rxBytesPerSec, 0.0);

    currentNow = currentNow.add(const Duration(seconds: 2));
    final second = await service.fetchStats();
    expect(second!.rxBytesPerSec, closeTo(1000.0, 0.1));
    expect(second.txBytesPerSec, closeTo(500.0, 0.1));
  });

  testWidgets('PerformanceStatsFace renders Design 4 HUD quadrants without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AmoledTheme.canvasBlack,
          body: Center(
            child: PerformanceStatsFace(
              theme: const AmoledTheme(),
              statsService: _FakeStatsService(),
              nowProvider: () => DateTime(2026, 12, 20, 19, 5),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('85%'), findsOneWidget);
    expect(find.text('34°C'), findsOneWidget);
    expect(find.text('4.0G/8.0G'), findsOneWidget);
    expect(find.text('156.0G FREE'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text(':05'), findsOneWidget);
    expect(find.text('FPS: 60 | FT: 17ms'), findsOneWidget);
  });
}
