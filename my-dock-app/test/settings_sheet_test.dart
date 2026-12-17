import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Tap reveals toolbar and opens SettingsSheet to toggle 24h mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: StandbyScreen(
          initialSettings: DockSettings(burnInShiftEnabled: false),
        ),
      ),
    );

    // Tap standby screen to reveal top-right toolbar.
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Dock Waala Settings'), findsOneWidget);
    expect(find.text('24-Hour Format'), findsOneWidget);

    await tester.tap(find.text('24-Hour Format'));
    await tester.pumpAndSettle();

    final prefs = DockPreferences();
    final saved = await prefs.load();
    expect(saved.is24Hour, isTrue);
  });
}
