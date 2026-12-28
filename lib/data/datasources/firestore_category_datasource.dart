import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';

class FirestoreCategoryDataSource {
  final FirebaseFirestore _firestore;

  const FirestoreCategoryDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> _categoriesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('categories');
  }

  DocumentReference<Map<String, dynamic>> _categoryDocument(
    String uid,
    String categoryId,
  ) {
    return _categoriesCollection(uid).doc(categoryId);
  }

  // Create missing default categories.

  Future<void> ensureDefaultCategories({
    required String uid,
    required List<CategoryModel> categories,
  }) async {
    final collection = _categoriesCollection(uid);

    await _firestore.runTransaction((transaction) async {
      final missingCategories = <CategoryModel>[];

      // Complete all reads before performing writes.

      for (final category in categories) {
        final document = collection.doc(category.id);

        final snapshot = await transaction.get(document);

        if (!snapshot.exists) {
          missingCategories.add(category);
        }
      }

      for (final category in missingCategories) {
        final document = collection.doc(category.id);

        transaction.set(document, {
          ...category.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  // Observe all categories, including archived ones.

  Stream<List<CategoryModel>> watchCategories(String uid) {
    return _categoriesCollection(uid)
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(CategoryModel.fromFirestore).toList(),
        );
  }

  // Add a custom category.

  Future<void> addCategory({
    required String uid,
    required CategoryModel category,
  }) async {
    await _categoriesCollection(uid).add({
      ...category.toFirestore(),
      'isArchived': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Update editable fields.

  Future<void> updateCategory({
    required String uid,
    required CategoryModel category,
  }) async {
    await _categoryDocument(uid, category.id).update({
      'name': category.name,
      'iconKey': category.iconKey,
      'colorValue': category.colorValue,
    });
  }

  // Archive an existing category.

  Future<void> archiveCategory({
    required String uid,
    required String categoryId,
  }) async {
    await _categoryDocument(uid, categoryId).update({'isArchived': true});
  }
}
