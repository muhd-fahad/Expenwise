import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../home/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select((AuthProvider provider) => provider.status);

    return switch (status) {
      AuthStatus.initial => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),

      AuthStatus.authenticated => const HomeScreen(),

      AuthStatus.unauthenticated => const Scaffold(
        body: Center(child: Text('Login screen')),
      ),

      AuthStatus.error => Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () {
              context.read<AuthProvider>().retryAuthState();
            },
            child: const Text('Retry'),
          ),
        ),
      ),
    };
  }
}
