import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getUserProducts(String userId);
  Future<ProductEntity?> getProduct(String userId, String productId);
}
