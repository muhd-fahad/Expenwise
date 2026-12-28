import '../enums/transaction_type.dart';

class Category {
  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final int colorValue;
  final bool isArchived;
  final DateTime? createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    this.isArchived = false,
    this.createdAt,
  });

  Category copyWith({
    String? name,
    TransactionType? type,
    String? iconKey,
    int? colorValue,
    bool? isArchived,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
    );
  }
}
