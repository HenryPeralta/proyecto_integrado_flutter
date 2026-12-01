import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/movement_model.dart';

class FirestoreMovementDataSource {
  final FirebaseFirestore _db;
  final String _userId;

  FirestoreMovementDataSource(this._db, this._userId);

  CollectionReference<Map<String, dynamic>> get _movementsRef =>
      _db.collection('users').doc(_userId).collection('transactions');

  /// Obtener todos los movimientos del usuario
  Future<List<MovementModel>> getMovements() async {
    try {
      print('Getting movements for user: $_userId');
      final snapshot = await _movementsRef.limit(100).get();
      print('Got ${snapshot.docs.length} movements');

      final movements = snapshot.docs
          .map((doc) {
            try {
              return MovementModel.fromMap(doc.data());
            } catch (e) {
              print('Error mapping doc: $e');
              return null;
            }
          })
          .whereType<MovementModel>()
          .toList();

      movements.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return movements;
    } catch (e) {
      print('Error getting movements: $e');
      return [];
    }
  }

  /// Escuchar movimientos en tiempo real
  Stream<List<MovementModel>> watchMovements({int? limit = 100}) {
    print('Starting to watch movements for user: $_userId');

    final snapshots = limit == null
        ? _movementsRef.snapshots()
        : _movementsRef.limit(limit).snapshots();

    return snapshots.map<List<MovementModel>>((snapshot) {
      print('Received snapshot with ${snapshot.docs.length} docs');
      final models = snapshot.docs
          .map((doc) {
            try {
              return MovementModel.fromMap(doc.data());
            } catch (e) {
              print('Error mapping movement: $e');
              return null;
            }
          })
          .whereType<MovementModel>()
          .toList();
      models.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      print('Returning ${models.length} movements');
      return models;
    });
  }
}
