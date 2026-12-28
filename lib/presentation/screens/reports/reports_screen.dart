import 'package:material_ui/material_ui.dart';

import '../../widgets/common/empty_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.bar_chart_outlined,
      title: 'No financial insights yet',
      description:
          'Record your transactions to discover '
          'your spending habits.',
    );
  }
}
