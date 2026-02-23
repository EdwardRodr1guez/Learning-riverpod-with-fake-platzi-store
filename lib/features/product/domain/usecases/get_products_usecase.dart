import 'package:fpdart/fpdart.dart';
import 'package:learning_1/core/error/failures.dart';
import 'package:learning_1/features/product/domain/repositories/i_product_repository.dart';
import '../entities/product_entity.dart';

class GetProductsUseCase {
  final IProductRepository _repository;
  GetProductsUseCase(this._repository);

  Future<Either<Failure, List<ProductEntity>>> execute() async {
    return await _repository.getProducts();
  }
}
