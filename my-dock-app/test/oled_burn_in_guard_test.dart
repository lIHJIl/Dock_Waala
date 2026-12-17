import 'package:dock_waala/core/widgets/oled_burn_in_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('OledBurnInGuard shifts child within bounded offset', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: OledBurnInGuard(
              shiftInterval: Duration(seconds: 10),
              maxOffsetDp: 12.0,
              animationDuration: Duration(milliseconds: 200),
              child: Text('CLOCK'),
            ),
          ),
        ),
      ),
    );

    final initialPos = tester.getTopLeft(find.text('CLOCK'));

    // Advance past one shift interval + animation duration.
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(milliseconds: 250));

    final shiftedPos = tester.getTopLeft(find.text('CLOCK'));
    final dx = shiftedPos.dx - initialPos.dx;
    final dy = shiftedPos.dy - initialPos.dy;

    expect(dx != 0.0 || dy != 0.0, isTrue);
    expect(dx.abs(), lessThanOrEqualTo(12.0));
    expect(dy.abs(), lessThanOrEqualTo(12.0));
  });
}
