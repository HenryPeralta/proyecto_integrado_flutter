import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> register({
    required String email,
    required String password,
    required String username,
    required String mobile,
  });
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
}
