import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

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
      body: Center(child: Text('Welcome, ${auth.user?.email ?? 'User'}')),
    );
  }
}
