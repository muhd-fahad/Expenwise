import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/category.dart';

class CategoryIcon extends StatelessWidget {
  final Category category;
  final double size;

  const CategoryIcon({super.key, required this.category, this.size = 44});

  static const Map<String, IconData> icons = {
    'restaurant': Icons.restaurant,
    'transport': Icons.directions_bus_outlined,
    'shopping': Icons.shopping_bag_outlined,
    'groceries': Icons.shopping_cart_outlined,
    'bills': Icons.receipt_long_outlined,
    'healthcare': Icons.medical_services_outlined,
    'entertainment': Icons.sports_esports_outlined,
    'education': Icons.school_outlined,
    'travel': Icons.flight_outlined,
    'housing': Icons.home_outlined,
    'salary': Icons.work_outline,
    'freelance': Icons.laptop_mac_outlined,
    'business': Icons.storefront_outlined,
    'gift': Icons.card_giftcard_outlined,
    'other': Icons.more_horiz,
  };

  static IconData resolveIcon(String key) {
    return icons[key] ?? Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorValue);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      alignment: Alignment.center,
      child: Icon(
        resolveIcon(category.iconKey),
        color: color,
        size: size * 0.52,
      ),
    );
  }
}
