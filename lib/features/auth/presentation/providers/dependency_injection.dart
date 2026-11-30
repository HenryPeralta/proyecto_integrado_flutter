import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firebase_auth_data_source.dart';
import '../../data/datasources/firestore_user_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    FirebaseAuthDataSource(FirebaseAuth.instance),
    FirestoreUserDataSource(FirebaseFirestore.instance),
  ),
);

final loginUserProvider = Provider(
  (ref) => LoginUser(ref.watch(authRepositoryProvider)),
);
final registerUserProvider = Provider(
  (ref) => RegisterUser(ref.watch(authRepositoryProvider)),
);
final logoutUserProvider = Provider(
  (ref) => LogoutUser(ref.watch(authRepositoryProvider)),
);
final getCurrentUserProvider = Provider(
  (ref) => GetCurrentUser(ref.watch(authRepositoryProvider)),
);
