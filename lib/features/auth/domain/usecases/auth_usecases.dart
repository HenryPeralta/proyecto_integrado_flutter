import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUser {
  final AuthRepository _repository;
  const LoginUser(this._repository);

  Future<UserEntity> call(String email, String password) =>
      _repository.login(email, password);
}

class RegisterUser {
  final AuthRepository _repository;
  const RegisterUser(this._repository);

  Future<UserEntity> call({
    required String email,
    required String password,
    required String username,
    required String mobile,
  }) => _repository.register(
    email: email,
    password: password,
    username: username,
    mobile: mobile,
  );
}

class LogoutUser {
  final AuthRepository _repository;
  const LogoutUser(this._repository);

  Future<void> call() => _repository.logout();
}

class GetCurrentUser {
  final AuthRepository _repository;
  const GetCurrentUser(this._repository);

  Future<UserEntity?> call() => _repository.getCurrentUser();
}
