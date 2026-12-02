

import 'package:consumer_trendz/features/products/domain/repositories/porduct_repository.dart';
import 'package:consumer_trendz/features/products/presentation/pages/product_page.dart';

class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  Future<ProductPage> call({
    required int page,
    required int limit,
  }) {
    return repository.getProducts(
      page: page,
      limit: limit,
    );
  }
}
