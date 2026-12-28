import 'package:expenwise/presentation/screens/main/main_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/profile_provider.dart';

class ProfileGate extends StatelessWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    return switch (provider.status) {
      ProfileStatus.initial || ProfileStatus.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),

      ProfileStatus.loaded => MainScreen(key: ValueKey(provider.profile!.uid)),

      ProfileStatus.error => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 16,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),

                Text(
                  provider.errorMessage ?? 'Unable to load your profile.',
                  textAlign: TextAlign.center,
                ),

                FilledButton(
                  onPressed: () {
                    provider.retry();
                  },
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      ),
    };
  }
}
