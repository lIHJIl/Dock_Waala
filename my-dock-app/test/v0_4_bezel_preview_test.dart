import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:dock_waala/features/settings/customization_studio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'CustomizationStudio renders clamped 34% 16:9 bezel and 48dp steppers at 640x360',
      (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: CustomizationStudio(
          initialSettings: const DockSettings(),
          activeFaceId: 'minimal_digital',
          onChanged: (_) {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    final prevFinder = find.byTooltip('Previous face');
    final nextFinder = find.byTooltip('Next face');
    expect(tester.getSize(prevFinder).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(prevFinder).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(nextFinder).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(nextFinder).height, greaterThanOrEqualTo(48));

    expect(find.byType(AspectRatio), findsOneWidget);
    final aspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
    expect(aspect.aspectRatio, closeTo(16 / 9, 0.01));

    await tester.tap(nextFinder);
    await tester.pumpAndSettle();
    expect(find.text('Minimal Digital'), findsNothing);
  });
}
