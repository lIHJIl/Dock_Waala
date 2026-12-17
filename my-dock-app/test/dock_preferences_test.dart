import 'package:dock_waala/core/storage/dock_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('DockPreferences loads defaults and persists updates offline', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = DockPreferences();

    final defaults = await prefs.load();
    expect(defaults.is24Hour, isFalse);
    expect(defaults.showSeconds, isFalse);
    expect(defaults.clockFaceIndex, 0);
    expect(defaults.accentName, 'Pure White');
    expect(defaults.burnInShiftEnabled, isTrue);
    expect(defaults.burnInIntervalSec, 60);
    expect(defaults.dimOpacity, 1.0);

    final updated = defaults.copyWith(
      is24Hour: true,
      showSeconds: true,
      clockFaceIndex: 1,
      accentName: 'Warm Amber',
      burnInShiftEnabled: false,
      burnInIntervalSec: 30,
      dimOpacity: 0.5,
    );
    await prefs.save(updated);

    final reloaded = await prefs.load();
    expect(reloaded.is24Hour, isTrue);
    expect(reloaded.showSeconds, isTrue);
    expect(reloaded.clockFaceIndex, 1);
    expect(reloaded.accentName, 'Warm Amber');
    expect(reloaded.burnInShiftEnabled, isFalse);
    expect(reloaded.burnInIntervalSec, 30);
    expect(reloaded.dimOpacity, 0.5);
  });
}
