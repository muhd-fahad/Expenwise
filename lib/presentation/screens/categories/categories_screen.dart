import 'package:material_ui/material_ui.dart';

import '../../widgets/common/empty_state.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.category_outlined,
      title: 'No categories yet',
      description:
          'Organize your income and expenses '
          'using categories.',
    );
  }
}
