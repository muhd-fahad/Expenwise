import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_profile.dart';

class UserProfileModel {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final String currencyCode;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool currencyLocked;

  const UserProfileModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.currencyCode,
    required this.createdAt,
    required this.updatedAt,
    this.currencyLocked = false,
  });

  factory UserProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw const FormatException('User profile data is missing.');
    }

    return UserProfileModel(
      uid: document.id,
      displayName: data['displayName'] as String,
      email: data['email'] as String?,
      photoUrl: data['photoUrl'] as String?,
      currencyCode: data['currencyCode'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      currencyLocked: data['currencyLocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'currencyCode': currencyCode,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': updatedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
      'currencyLocked': currencyLocked,
    };
  }

  factory UserProfileModel.fromEntity(UserProfile profile) {
    return UserProfileModel(
      uid: profile.uid,
      displayName: profile.displayName,
      email: profile.email,
      photoUrl: profile.photoUrl,
      currencyCode: profile.currencyCode,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
      currencyLocked: profile.currencyLocked,
    );
  }

  UserProfile toEntity() {
    return UserProfile(
      uid: uid,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      currencyCode: currencyCode,
      createdAt: createdAt,
      updatedAt: updatedAt,
      currencyLocked: currencyLocked,
    );
  }
}
