import 'package:expenwise/presentation/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeMode = context.select(
      (ThemeProvider provider) => provider.themeMode,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenwise'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: auth.isLoading
                ? null
                : () async {
                    final success = await auth.signOut();

                    if (!context.mounted) return;

                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            auth.errorMessage ?? 'Unable to sign out',
                          ),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          Center(child: Text('Welcome, ${auth.user?.email ?? 'User'}')),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.settings_outlined),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
                label: Text('Dark'),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) {
              context.read<ThemeProvider>().setThemeMode(selection.first);
            },
          ),
        ],
      ),
    );
  }
}
