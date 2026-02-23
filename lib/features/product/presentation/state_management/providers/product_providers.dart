// 1. El Repositorio (Capa de Data)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/features/api/presentation/providers/api_providers.dart';
import 'package:learning_1/features/product/data/repositories/product_repository.dart';
import 'package:learning_1/features/product/domain/entities/product_entity.dart';
import 'package:learning_1/features/product/domain/repositories/i_product_repository.dart';
import 'package:learning_1/features/product/domain/usecases/get_products_usecase.dart';
import 'package:learning_1/features/product/presentation/state_management/controllers/product_controller.dart';

final productRepositoryProvider = Provider<IProductRepository>((ref) {
  final apiClient = ref.watch(apiRepositoryProvider);
  return ProductRepository(apiClient);
});

// 2. El Caso de Uso (Capa de Dominio)
final getProductsUseCaseProvider = Provider<GetProductsUseCase>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return GetProductsUseCase(repository);
});

// 3. El Controlador (Capa de Presentación)
final productControllerProvider =
    StateNotifierProvider<ProductController, AsyncValue<List<ProductEntity>>>((
      ref,
    ) {
      final useCase = ref.watch(getProductsUseCaseProvider);
      return ProductController(useCase);
    });
