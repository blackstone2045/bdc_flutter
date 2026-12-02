

import 'package:consumer_trendz/features/products/domain/entites/product.dart';
import 'package:consumer_trendz/features/products/domain/entites/product_request.dart';
import 'package:consumer_trendz/features/products/domain/repositories/porduct_repository.dart';

class UpdateProduct {
  final ProductRepository repository;

  UpdateProduct(this.repository);

  Future<Product> call(
      String id,
      ProductRequest request,
      ) {
    return repository.updateProduct(id, request);
  }
}
