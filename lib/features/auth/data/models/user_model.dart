import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    super.username,
    super.mobile,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    uid: map['uid'] as String? ?? '',
    email: map['email'] as String? ?? '',
    username: map['username'] as String? ?? '',
    mobile: map['mobile'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'username': username,
    'mobile': mobile,
    'role': 'user',
    'createdAt': FieldValue.serverTimestamp(),
  };
}
