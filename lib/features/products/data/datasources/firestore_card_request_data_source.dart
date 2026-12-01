import 'package:cloud_firestore/cloud_firestore.dart';

enum CardRequestSubmissionResult { submitted, alreadyPending }

class FirestoreCardRequestDataSource {
  final FirebaseFirestore _db;
  final String _userId;

  FirestoreCardRequestDataSource(this._db, this._userId);

  CollectionReference<Map<String, dynamic>> get _requestsRef =>
      _db.collection('users').doc(_userId).collection('cardRequests');

  Future<CardRequestSubmissionResult> submitRequest({
    required String productId,
    required String productName,
    required String productType,
    required String cardholderName,
    required String deliveryAddress,
    double? monthlyIncome,
  }) async {
    if (_userId.isEmpty) {
      throw StateError('Debes iniciar sesión para solicitar una tarjeta.');
    }

    final existingRequests = await _requestsRef
        .where('productId', isEqualTo: productId)
        .get();
    final hasPendingRequest = existingRequests.docs.any((doc) {
      final data = doc.data();
      return data['status'] == 'pending' && data['productType'] == productType;
    });

    if (hasPendingRequest) {
      return CardRequestSubmissionResult.alreadyPending;
    }

    final requestRef = _requestsRef.doc();
    await requestRef.set({
      'id': requestRef.id,
      'userId': _userId,
      'productId': productId,
      'productName': productName,
      'productType': productType,
      'cardholderName': cardholderName,
      'deliveryAddress': deliveryAddress,
      'monthlyIncome': monthlyIncome,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return CardRequestSubmissionResult.submitted;
  }
}
