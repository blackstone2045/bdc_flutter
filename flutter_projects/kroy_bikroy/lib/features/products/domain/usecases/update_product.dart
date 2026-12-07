import '../entites/product.dart';
import '../entites/product_request.dart';
import '../repositories/porduct_repository.dart';

class UpdateProduct {
  final ProductRepository repository;

  UpdateProduct(this.repository);

  Future<Product> call(String id, ProductRequest request) {
    return repository.updateProduct(id, request);
  }
}
