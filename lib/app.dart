import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expenwise/data/datasources/firestore_category_datasource.dart';
import 'package:expenwise/data/datasources/firestore_profile_datasource.dart';
import 'package:expenwise/data/datasources/firestore_transaction_datasource.dart';
import 'package:expenwise/data/datasources/preferences_datasource.dart';
import 'package:expenwise/data/repositories/category_repository_impl.dart';
import 'package:expenwise/data/repositories/profile_repository_impl.dart';
import 'package:expenwise/data/repositories/transaction_repository_impl.dart';
import 'package:expenwise/domain/repositories/category_repository.dart';
import 'package:expenwise/domain/repositories/profile_repository.dart';
import 'package:expenwise/domain/repositories/transaction_repository.dart';
import 'package:expenwise/domain/usecases/auth/sign_in_with_google.dart';
import 'package:expenwise/domain/usecases/category/add_category.dart';
import 'package:expenwise/domain/usecases/category/archive_category.dart';
import 'package:expenwise/domain/usecases/category/ensure_default_categories.dart';
import 'package:expenwise/domain/usecases/category/update_category.dart';
import 'package:expenwise/domain/usecases/category/watch_categories.dart';
import 'package:expenwise/domain/usecases/profile/ensure_profile.dart';
import 'package:expenwise/domain/usecases/profile/update_profile.dart';
import 'package:expenwise/domain/usecases/profile/watch_profile.dart';
import 'package:expenwise/domain/usecases/transaction/add_transaction.dart';
import 'package:expenwise/domain/usecases/transaction/calculate_financial_summary.dart';
import 'package:expenwise/domain/usecases/transaction/delete_transaction.dart';
import 'package:expenwise/domain/usecases/transaction/update_transaction.dart';
import 'package:expenwise/domain/usecases/transaction/watch_transactions.dart';
import 'package:expenwise/presentation/providers/category_provider.dart';
import 'package:expenwise/presentation/providers/profile_provider.dart';
import 'package:expenwise/presentation/providers/transaction_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        // Data sources

        // Local preferences
        Provider<PreferencesDataSource>(
          create: (_) => PreferencesDataSource(SharedPreferencesAsync()),
        ),

        // Authentication data source
        Provider<FirebaseAuthDataSource>(
          create: (_) => FirebaseAuthDataSource(
            FirebaseAuth.instance,
            GoogleSignIn.instance,
          ),
        ),

        Provider<FirestoreProfileDataSource>(
          create: (_) => FirestoreProfileDataSource(FirebaseFirestore.instance),
        ),

        Provider<FirestoreCategoryDataSource>(
          create: (_) =>
              FirestoreCategoryDataSource(FirebaseFirestore.instance),
        ),

        Provider<FirestoreTransactionDataSource>(
          create: (_) =>
              FirestoreTransactionDataSource(FirebaseFirestore.instance),
        ),

        // Repositories

        // Authentication repository
        Provider<AuthRepository>(
          create: (context) =>
              AuthRepositoryImpl(context.read<FirebaseAuthDataSource>()),
        ),

        Provider<ProfileRepository>(
          create: (context) =>
              ProfileRepositoryImpl(context.read<FirestoreProfileDataSource>()),
        ),

        Provider<CategoryRepository>(
          create: (context) => CategoryRepositoryImpl(
            context.read<FirestoreCategoryDataSource>(),
          ),
        ),

        Provider<TransactionRepository>(
          create: (context) => TransactionRepositoryImpl(
            context.read<FirestoreTransactionDataSource>(),
          ),
        ),

        // State management

        // Theme state
        ChangeNotifierProvider(
          create: (context) =>
              ThemeProvider(context.read<PreferencesDataSource>())..init(),
        ),

        // Authentication state
        ChangeNotifierProvider(
          create: (context) {
            final repository = context.read<AuthRepository>();

            return AuthProvider(
              signIn: SignIn(repository),
              signUp: SignUp(repository),
              signOut: SignOut(repository),
              resetPassword: ResetPassword(repository),
              watchAuthState: WatchAuthState(repository),
              signInWithGoogle: SignInWithGoogle(repository),
            );
          },
        ),

        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (context) {
            final repository = context.read<ProfileRepository>();

            return ProfileProvider(
              ensureProfile: EnsureProfile(repository),
              watchProfile: WatchProfile(repository),
              updateProfile: UpdateProfile(repository),
            );
          },
          update: (context, auth, profile) {
            return profile!..syncUser(auth.user);
          },
        ),

        ChangeNotifierProxyProvider<ProfileProvider, CategoryProvider>(
          create: (context) {
            final repository = context.read<CategoryRepository>();

            return CategoryProvider(
              ensureDefaultCategories: EnsureDefaultCategories(repository),

              watchCategories: WatchCategories(repository),

              addCategory: AddCategory(repository),

              updateCategory: UpdateCategory(repository),

              archiveCategory: ArchiveCategory(repository),
            );
          },

          update: (context, profile, category) {
            final uid = profile.status == ProfileStatus.loaded
                ? profile.profile?.uid
                : null;

            return category!..syncUser(uid);
          },
        ),

        ChangeNotifierProxyProvider<ProfileProvider, TransactionProvider>(
          create: (context) {
            final repository = context.read<TransactionRepository>();

            return TransactionProvider(
              watchTransactions: WatchTransactions(repository),

              addTransaction: AddTransaction(repository),

              updateTransaction: UpdateTransaction(repository),

              deleteTransaction: DeleteTransaction(repository),

              calculateSummary: const CalculateFinancialSummary(),
            );
          },

          update: (context, profile, transactions) {
            final user = profile.status == ProfileStatus.loaded
                ? profile.profile
                : null;

            return transactions!
              ..syncUser(uid: user?.uid, currencyCode: user?.currencyCode);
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
