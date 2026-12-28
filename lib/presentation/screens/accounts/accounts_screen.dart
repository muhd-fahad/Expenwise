import 'package:material_ui/material_ui.dart';

import '../../widgets/common/empty_state.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.account_balance_wallet_outlined,
      title: 'No accounts yet',
      description:
          'Create a financial account to start '
          'managing your money.',
    );
  }
}
