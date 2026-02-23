import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/features/product/domain/entities/product_entity.dart';
import 'package:learning_1/features/product/domain/usecases/get_products_usecase.dart';

class ProductController extends StateNotifier<AsyncValue<List<ProductEntity>>> {
  final GetProductsUseCase _useCase;

  ProductController(this._useCase) : super(const AsyncValue.loading()) {
    getProducts(); // Se dispara al instanciar el provider
  }

  Future<void> getProducts() async {
    state = const AsyncValue.loading();
    final result = await _useCase.execute();

    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (products) => AsyncValue.data(products),
    );
  }
}
