import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/features/clock/flip_clock.dart';
import 'package:dock_waala/features/clock/minimal_digital_clock.dart';
import 'package:dock_waala/features/standby/standby_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Swiping PageView switches clock face and persists clockFaceIndex',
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

    expect(find.byType(MinimalDigitalClock), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(FlipClock), findsOneWidget);

    final saved = await DockPreferences().load();
    expect(saved.clockFaceIndex, 1);
  });
}
