import '../entites/product_page.dart';
import '../repositories/porduct_repository.dart';

class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  Future<ProductPage> call({required int page, required int limit}) {
    return repository.getProducts(page: page, limit: limit);
  }
}
