import 'package:dock_waala/core/display/display_mode_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.dockwaala/display');
  final modes = <String>[];

  setUp(() {
    modes.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'setRefreshMode') {
        final args = call.arguments as Map<dynamic, dynamic>;
        modes.add(args['mode'] as String);
      }
      return true;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('boost sends high and falls back to auto after cooldown', () async {
    final controller = DisplayModeController(
      enabled: true,
      cooldown: const Duration(milliseconds: 80),
    );
    addTearDown(controller.dispose);

    controller.boost();
    await Future<void>.delayed(Duration.zero);
    expect(controller.isHighRefresh, isTrue);
    expect(modes, ['high']);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(controller.isHighRefresh, isFalse);
    expect(modes, ['high', 'auto']);
  });

  test('setEnabled(false) sends auto and ignores boost', () async {
    final controller = DisplayModeController(
      enabled: true,
      cooldown: const Duration(milliseconds: 80),
    );
    addTearDown(controller.dispose);

    controller.setEnabled(false);
    await Future<void>.delayed(Duration.zero);
    expect(modes, ['auto']);

    controller.boost();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(controller.isHighRefresh, isFalse);
    expect(modes, ['auto']);
  });
}
