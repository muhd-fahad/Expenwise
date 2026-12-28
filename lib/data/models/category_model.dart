import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/category.dart';
import '../../domain/enums/transaction_type.dart';

class CategoryModel {
  final String id;
  final String name;
  final TransactionType type;
  final String iconKey;
  final int colorValue;
  final bool isArchived;
  final DateTime? createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    this.isArchived = false,
    this.createdAt,
  });

  factory CategoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw const FormatException('Category data is missing.');
    }

    return CategoryModel(
      id: document.id,
      name: data['name'] as String,
      type: TransactionType.values.byName(data['type'] as String),
      iconKey: data['iconKey'] as String,
      colorValue: data['colorValue'] as int,
      isArchived: data['isArchived'] as bool,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'type': type.name,
      'iconKey': iconKey,
      'colorValue': colorValue,
      'isArchived': isArchived,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory CategoryModel.fromEntity(Category category) {
    return CategoryModel(
      id: category.id,
      name: category.name,
      type: category.type,
      iconKey: category.iconKey,
      colorValue: category.colorValue,
      isArchived: category.isArchived,
      createdAt: category.createdAt,
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      type: type,
      iconKey: iconKey,
      colorValue: colorValue,
      isArchived: isArchived,
      createdAt: createdAt,
    );
  }
}
