import 'package:material_ui/material_ui.dart';

import '../../widgets/common/empty_state.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'No transactions yet',
      description:
          'Your income, expenses and transfers '
          'will appear here.',
    );
  }
}
