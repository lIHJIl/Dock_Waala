import 'package:dock_waala/core/widgets/oled_burn_in_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('OledBurnInGrid renders grid and flips phase every minute',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OledBurnInGrid(
            enabled: true,
            flipInterval: Duration(minutes: 1),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey<int>(0)), findsOneWidget);

    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const ValueKey<int>(1)), findsOneWidget);

    await tester.pump(const Duration(minutes: 1));
    expect(find.byKey(const ValueKey<int>(0)), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OledBurnInGrid(enabled: false),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(OledBurnInGrid),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });
}
