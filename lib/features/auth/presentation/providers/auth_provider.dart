import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_entity.dart';
import 'dependency_injection.dart';

class AuthState {
  final bool isLoading;
  final UserEntity? user;
  final String? error;

  const AuthState({this.isLoading = false, this.user, this.error});
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  AuthNotifier(this._ref) : super(const AuthState());

  Future<bool> login(String email, String password) =>
      _run(() => _ref.read(loginUserProvider)(email.trim(), password));

  Future<bool> register({
    required String email,
    required String password,
    required String username,
    required String mobile,
  }) => _run(
    () => _ref.read(registerUserProvider)(
      email: email.trim(),
      password: password,
      username: username.trim(),
      mobile: mobile.trim(),
    ),
  );

  Future<void> logout() async {
    await _ref.read(logoutUserProvider)();
    state = const AuthState();
  }

  void clearError() => state = AuthState(user: state.user);

  Future<bool> _run(Future<UserEntity> Function() action) async {
    state = const AuthState(isLoading: true);
    try {
      final user = await action();
      state = AuthState(user: user);
      return true;
    } on FirebaseAuthException catch (e) {
      state = AuthState(error: _message(e.code));
    } catch (_) {
      state = const AuthState(error: 'Something went wrong. Try again.');
    }
    return false;
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid e-mail address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect e-mail or password.';
      case 'email-already-in-use':
        return 'This e-mail is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try later.';
      default:
        return 'Authentication error ($code).';
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);
