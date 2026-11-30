import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_data_source.dart';
import '../datasources/firestore_user_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _auth;
  final FirestoreUserDataSource _users;
  AuthRepositoryImpl(this._auth, this._users);

  @override
  Future<UserEntity> login(String email, String password) async {
    final user = await _auth.signIn(email, password);
    return await _profileOrBasic(user.uid, user.email ?? email);
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String username,
    required String mobile,
  }) async {
    final user = await _auth.signUp(email, password);
    final model = UserModel(
      uid: user.uid,
      email: email,
      username: username,
      mobile: mobile,
    );
    await _users.saveUser(model);
    return model;
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _profileOrBasic(user.uid, user.email ?? '');
  }

  Future<UserEntity> _profileOrBasic(String uid, String email) async {
    try {
      final profile = await _users.getUser(uid);
      if (profile != null) return profile;
    } catch (_) {}
    return UserModel(uid: uid, email: email);
  }
}
