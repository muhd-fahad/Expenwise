import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select(
          (ThemeProvider provider) => provider.themeMode,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenwise'),
      ),
      body: Center(
        child: SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(
              value: ThemeMode.light,
              icon: Icon(Icons.light_mode),
            ),
            ButtonSegment(
              value: ThemeMode.system,
              icon: Icon(Icons.settings_suggest),
            ),
            ButtonSegment(
              value: ThemeMode.dark,
              icon: Icon(Icons.dark_mode),
            ),
          ],
          selected: {themeMode},
          onSelectionChanged: (selection) {
            context.read<ThemeProvider>().setThemeMode(
              selection.first,
            );
          },
        ),
      ),
    );
  }
}