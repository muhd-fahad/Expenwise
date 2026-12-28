import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_currencies.dart';
import '../../../core/routes/app_routes.dart';

import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/profile/profile_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text(
            'You can sign in again to access your '
            'financial records.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final auth = context.read<AuthProvider>();

    final success = await auth.signOut();

    if (!context.mounted) return;

    if (success) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Unable to sign out.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final profile = context.select(
      (ProfileProvider provider) => provider.profile,
    );

    final isSigningOut = context.select(
      (AuthProvider provider) => provider.isLoading,
    );

    if (profile == null) {
      return const Scaffold(body: Center(child: Text('Profile unavailable')));
    }

    final memberSince = profile.createdAt == null
        ? 'Unavailable'
        : DateFormat.yMMMM().format(profile.createdAt!.toLocal());

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ProfileAvatar(
                displayName: profile.displayName,
                photoUrl: profile.photoUrl,
                radius: 44,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              profile.displayName,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),

            const SizedBox(height: 4),

            Text(
              profile.email ?? 'No email address',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 16),

            Center(
              child: OutlinedButton(
                onPressed: isSigningOut
                    ? null
                    : () => Navigator.pushNamed(context, AppRoutes.editProfile),
                child: const Text('Edit profile'),
              ),
            ),

            const SizedBox(height: 32),

            Text('Account information', style: theme.textTheme.titleMedium),

            const SizedBox(height: 12),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email address'),
                    subtitle: Text(profile.email ?? 'Unavailable'),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.currency_exchange),
                    title: const Text('Base currency'),
                    subtitle: Text(
                      '${profile.currencyCode} — '
                      '${AppCurrencies.label(profile.currencyCode)}',
                    ),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Member since'),
                    subtitle: Text(memberSince),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: isSigningOut ? null : () => _confirmSignOut(context),
              icon: const Icon(Icons.logout),
              label: Text(isSigningOut ? 'Signing out...' : 'Sign out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
