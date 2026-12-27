import 'package:material_ui/material_ui.dart';

import '../../presentation/screens/auth/auth_gate.dart';
import 'app_routes.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return switch (settings.name) {
      AppRoutes.home => MaterialPageRoute(
        builder: (_) => const AuthGate(),
        settings: settings,
      ),

      _ => MaterialPageRoute(
        builder: (_) =>
            const Scaffold(body: Center(child: Text('Page not found'))),
        settings: settings,
      ),
    };
  }
}
