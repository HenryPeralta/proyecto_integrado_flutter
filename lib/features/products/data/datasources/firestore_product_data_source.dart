import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product_model.dart';

class FirestoreProductDataSource {
  final FirebaseFirestore _db;
  FirestoreProductDataSource(this._db);

  CollectionReference<Map<String, dynamic>> _products(String userId) =>
      _db.collection('users').doc(userId).collection('products');

  Future<List<ProductModel>> getUserProducts(String userId) async {
    try {
      final snap = await _products(userId).get();
      return [
        for (final doc in snap.docs)
          ProductModel.fromMap({...doc.data(), 'id': doc.id}),
      ];
    } catch (e) {
      rethrow;
    }
  }

  Future<ProductModel?> getProduct(String userId, String productId) async {
    try {
      final doc = await _products(userId).doc(productId).get();
      final data = doc.data();
      return data == null
          ? null
          : ProductModel.fromMap({...data, 'id': doc.id});
    } catch (e) {
      rethrow;
    }
  }
}
