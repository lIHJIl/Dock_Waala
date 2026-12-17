import 'package:material_ui/material_ui.dart';
import 'core/theme/amoled_theme.dart';
import 'features/standby/standby_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DockWaalaApp());
}

class DockWaalaApp extends StatelessWidget {
  const DockWaalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dock Waala',
      debugShowCheckedModeBanner: false,
      theme: AmoledTheme.materialTheme(),
      home: const StandbyScreen(),
    );
  }
}
