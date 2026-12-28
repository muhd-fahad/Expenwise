import 'package:expenwise/domain/entities/category.dart';
import 'package:expenwise/domain/entities/financial_transaction.dart';
import 'package:expenwise/domain/enums/transaction_type.dart';
import 'package:expenwise/presentation/screens/categories/category_form_screen.dart';
import 'package:expenwise/presentation/screens/profile/edit_profile_screen.dart';
import 'package:expenwise/presentation/screens/profile/profile_screen.dart';
import 'package:expenwise/presentation/screens/transactions/transaction_details_screen.dart';
import 'package:expenwise/presentation/screens/transactions/transaction_form_screen.dart';
import 'package:expenwise/presentation/widgets/auth/protected_route.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/screens/auth/auth_gate.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';

import 'app_routes.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget screen = switch (settings.name) {
      AppRoutes.home => const AuthGate(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.profile => const ProtectedRoute(child: ProfileScreen()),
      AppRoutes.editProfile => const ProtectedRoute(child: EditProfileScreen()),
      AppRoutes.categoryForm => ProtectedRoute(
        child: switch (settings.arguments) {
          Category category => CategoryFormScreen(category: category),
          TransactionType type => CategoryFormScreen(initialType: type),
          _ => const CategoryFormScreen(),
        },
      ),
      AppRoutes.transactionForm => ProtectedRoute(
        child: switch (settings.arguments) {
          FinancialTransaction transaction => TransactionFormScreen(
            transaction: transaction,
          ),

          TransactionType type => TransactionFormScreen(initialType: type),

          _ => const TransactionFormScreen(),
        },
      ),

      AppRoutes.transactionDetails => ProtectedRoute(
        child: switch (settings.arguments) {
          String id when id.isNotEmpty => TransactionDetailsScreen(
            transactionId: id,
          ),

          _ => const Scaffold(body: Center(child: Text('Invalid transaction'))),
        },
      ),

      _ => const Scaffold(body: Center(child: Text('Page not found'))),
    };

    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }
}
