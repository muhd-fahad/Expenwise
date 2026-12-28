import 'package:expenwise/core/routes/app_routes.dart';
import 'package:expenwise/presentation/widgets/profile/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select(
      (ProfileProvider provider) => provider.profile,
    );

    final authLoading = context.select(
      (AuthProvider provider) => provider.isLoading,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenwise'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
            icon: ProfileAvatar(
              displayName: profile?.displayName ?? '',
              photoUrl: profile?.photoUrl,
              radius: 17,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Sign out',
            onPressed: authLoading
                ? null
                : () async {
                    final auth = context.read<AuthProvider>();

                    final success = await auth.signOut();

                    if (!context.mounted) return;

                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            auth.errorMessage ?? 'Unable to sign out.',
                          ),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 36,
                child: Icon(Icons.person_outline, size: 36),
              ),

              const SizedBox(height: 16),

              Text(
                profile?.displayName ?? 'User',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 8),

              Text(profile?.email ?? 'No email'),

              const SizedBox(height: 8),

              Text('Currency: ${profile?.currencyCode ?? 'INR'}'),
            ],
          ),
        ),
      ),
    );
  }
}
