import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';

class ProtectedRoute extends StatelessWidget {
  final Widget child;

  const ProtectedRoute({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authenticated = context.select(
      (AuthProvider provider) => provider.isAuthenticated,
    );

    final profileReady = context.select(
      (ProfileProvider provider) =>
          provider.status == ProfileStatus.loaded && provider.profile != null,
    );

    if (!authenticated || !profileReady) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Return to start'),
          ),
        ),
      );
    }

    return child;
  }
}
