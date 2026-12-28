import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile_model.dart';

class FirestoreProfileDataSource {
  final FirebaseFirestore _firestore;

  const FirestoreProfileDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  DocumentReference<Map<String, dynamic>> _userDocument(String uid) {
    return _usersCollection.doc(uid);
  }

  // Create profile only if it does not exist.
  Future<void> ensureProfile(UserProfileModel profile) async {
    final document = _userDocument(profile.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);

      if (snapshot.exists) return;

      transaction.set(document, {
        ...profile.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Read profile once.
  Future<UserProfileModel?> getProfile(String uid) async {
    final snapshot = await _userDocument(uid).get();

    if (!snapshot.exists) return null;

    return UserProfileModel.fromFirestore(snapshot);
  }

  // Observe real-time profile changes.
  Stream<UserProfileModel?> watchProfile(String uid) {
    return _userDocument(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;

      return UserProfileModel.fromFirestore(snapshot);
    });
  }

  // Update editable profile fields.

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String currencyCode,
  }) async {
    await _userDocument(uid).update({
      'displayName': displayName,
      'currencyCode': currencyCode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
