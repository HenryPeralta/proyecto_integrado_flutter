import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class FirestoreUserDataSource {
  final FirebaseFirestore _db;
  FirestoreUserDataSource(this._db);

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> saveUser(UserModel user) =>
      _doc(user.uid).set(user.toMap(), SetOptions(merge: true));

  Future<UserModel?> getUser(String uid) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    return data == null ? null : UserModel.fromMap(data);
  }
}
