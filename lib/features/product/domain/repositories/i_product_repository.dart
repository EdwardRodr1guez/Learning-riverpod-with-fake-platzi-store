import 'package:fpdart/fpdart.dart';
import 'package:learning_1/core/error/failures.dart';
import 'package:learning_1/features/product/domain/entities/product_entity.dart';

abstract class IProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getProducts();
}
