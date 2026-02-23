import 'package:fpdart/fpdart.dart';
import 'package:learning_1/core/error/failures.dart';
import 'package:learning_1/features/api/domain/repositories/i_api_repository.dart';
import 'package:learning_1/features/product/data/models/product_model.dart';
import 'package:learning_1/features/product/domain/entities/product_entity.dart';
import 'package:learning_1/features/product/domain/repositories/i_product_repository.dart';

class ProductRepository implements IProductRepository {
  final IApiRepository _api;
  ProductRepository(this._api);

  @override //devuelve entity y no model porque el case use se ensuciaria ...
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    final result = await _api.get('https://api.escuelajs.co/api/v1/products');

    return result.flatMap(
      (data) => Either.tryCatch(
        () => List<ProductEntity>.from(
          (data as List).map((item) => ProductModel.fromJson(item)),
        ),
        (error, stackTrace) =>
            ServerFailure(message: 'Error de parseo: ${error.toString()}'),
      ),
    );
  }
}
