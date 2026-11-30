import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/firestore_product_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final FirestoreProductDataSource _firestore;
  ProductRepositoryImpl(this._firestore);

  @override
  Future<List<ProductEntity>> getUserProducts(String userId) =>
      _firestore.getUserProducts(userId);

  @override
  Future<ProductEntity?> getProduct(String userId, String productId) =>
      _firestore.getProduct(userId, productId);
}
