import 'package:expenwise/domain/enums/transaction_type.dart';
import 'package:expenwise/presentation/providers/category_provider.dart';
import 'package:expenwise/presentation/providers/transaction_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';

import '../../providers/profile_provider.dart';
import '../../widgets/profile/profile_avatar.dart';

import '../home/home_screen.dart';
import '../transactions/transactions_screen.dart';
import '../categories/categories_screen.dart';
import '../reports/reports_screen.dart';

enum MainTab { home, transactions, categories, reports }

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  MainTab _selectedTab = MainTab.home;
  bool get _showTransactionAction =>
      _selectedTab == MainTab.home || _selectedTab == MainTab.transactions;

  void _changeTab(MainTab tab) {
    if (_selectedTab == tab) return;

    setState(() {
      _selectedTab = tab;
    });
  }

  String get _title => switch (_selectedTab) {
    MainTab.home => 'Expenwise',
    MainTab.transactions => 'Transactions',
    MainTab.categories => 'Categories',
    MainTab.reports => 'Reports',
  };

  Future<void> _openTransactionForm() async {
    final created = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.transactionForm,
      arguments: TransactionType.expense,
    );

    if (!mounted || created != true) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction created')));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.select(
      (ProfileProvider provider) => provider.profile,
    );

    final transactionsReady = context.select(
      (TransactionProvider provider) =>
          provider.status == TransactionStatus.loaded && !provider.isSaving,
    );

    final categoriesReady = context.select(
      (CategoryProvider provider) => provider.status == CategoryStatus.loaded,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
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
        ],
      ),

      body: IndexedStack(
        index: _selectedTab.index,
        children: [
          HomeScreen(
            onViewTransactions: () {
              _changeTab(MainTab.transactions);
            },
          ),
          const TransactionsScreen(),
          const CategoriesScreen(),
          const ReportsScreen(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab.index,
        onDestinationSelected: (index) {
          _changeTab(MainTab.values[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),

      floatingActionButton:
          _showTransactionAction && transactionsReady && categoriesReady
          ? FloatingActionButton.extended(
              onPressed: _openTransactionForm,
              icon: const Icon(Icons.add),
              label: const Text('Transaction'),
            )
          : null,
    );
  }
}
