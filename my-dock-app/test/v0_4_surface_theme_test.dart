import 'dart:math' as math;
import 'package:dock_waala/core/theme/amoled_theme.dart';
import 'package:dock_waala/core/theme/studio_surface_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  testWidgets(
      'StudioSurfaceTheme is memoized, dimOpacity-immune, and WCAG AA across edge seeds',
      (tester) async {
    late StudioSurfaceTheme whiteFull;
    late StudioSurfaceTheme whiteRepeat;
    late StudioSurfaceTheme whiteDimmed;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            whiteFull = StudioSurfaceTheme.fromAmoled(
              const AmoledTheme(accentColor: Color(0xFFFFFFFF), dimOpacity: 1.0),
              context,
            );
            whiteRepeat = StudioSurfaceTheme.fromAmoled(
              const AmoledTheme(accentColor: Color(0xFFFFFFFF), dimOpacity: 1.0),
              context,
            );
            whiteDimmed = StudioSurfaceTheme.fromAmoled(
              const AmoledTheme(
                accentColor: Color(0xFFFFFFFF),
                dimOpacity: 0.25,
              ),
              context,
            );

            for (final seed in const [
              Color(0xFFFFFFFF),
              Color(0xFFFFEA00),
              Color(0xFF673AB7),
              Color(0xFF00E5FF),
              Color(0xFFFFB300),
            ]) {
              final s = StudioSurfaceTheme.fromAmoled(
                AmoledTheme(accentColor: seed),
                context,
              );
              expect(_contrastRatio(s.textPrimary, s.card), greaterThan(4.5));
              expect(
                _contrastRatio(s.activeForeground, s.activeFill),
                greaterThan(4.5),
              );
              expect(s.swatchWell, const Color(0xFF121214));
              expect(s.previewBezel, AmoledTheme.canvasBlack);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(identical(whiteFull, whiteRepeat), isTrue);
    expect(identical(whiteFull, whiteDimmed), isTrue);
  });
}
