import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';

import 'data/datasources/firebase_auth_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';

import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth/sign_in.dart';
import 'domain/usecases/auth/sign_up.dart';
import 'domain/usecases/auth/sign_out.dart';
import 'domain/usecases/auth/reset_password.dart';
import 'domain/usecases/auth/watch_auth_state.dart';

import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/theme_provider.dart';

class ExpenwiseApp extends StatelessWidget {
  const ExpenwiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirebaseAuthDataSource>(
          create: (_) => FirebaseAuthDataSource(FirebaseAuth.instance),
        ),

        Provider<AuthRepository>(
          create: (context) =>
              AuthRepositoryImpl(context.read<FirebaseAuthDataSource>()),
        ),

        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        ChangeNotifierProvider(
          create: (context) {
            final repository = context.read<AuthRepository>();

            return AuthProvider(
              signIn: SignIn(repository),
              signUp: SignUp(repository),
              signOut: SignOut(repository),
              resetPassword: ResetPassword(repository),
              watchAuthState: WatchAuthState(repository),
            );
          },
        ),
      ],

      child: const _AppView(),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select(
      (ThemeProvider provider) => provider.themeMode,
    );

    return MaterialApp(
      title: 'Expenwise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
