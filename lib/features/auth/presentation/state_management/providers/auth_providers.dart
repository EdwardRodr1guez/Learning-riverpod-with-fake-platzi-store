import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/core/services/storage_service.dart';
import 'package:learning_1/features/api/presentation/providers/api_providers.dart';
import 'package:learning_1/features/auth/data/repositories/auth_repository.dart';
import 'package:learning_1/features/auth/domain/entities/auth_token_entity.dart';
import 'package:learning_1/features/auth/domain/repository/i_auth_repository.dart';
import 'package:learning_1/features/auth/domain/usecases/login_usecase.dart';
import 'package:learning_1/features/auth/presentation/state_management/controllers/auth_controller.dart';

// 1. El Repositorio
// Necesita el apiRepositoryProvider que creamos anteriormente
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final api = ref.watch(apiRepositoryProvider);
  return AuthRepository(api);
});

// 2. El Caso de Uso
// Solo depende de la interfaz del repositorio
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUseCase(repository);
});

// 3. El Controlador de Estado (StateNotifier)
// Es el que la UI va a escuchar para reaccionar
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthTokenEntity?>>((ref) {
      final storageService = ref.watch(storageServiceProvider);
      final loginUseCase = ref.watch(loginUseCaseProvider);
      return AuthController(loginUseCase, storageService);
    });

// 4. Un provider adicional para revisar si el usuario ya tiene un token guardado
// Este provider lee el token al abrir la app
final authCheckProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  final tokens = await storage.getTokens();

  // Si hay access token, asumimos que está logueado (por ahora)
  return tokens['access'] != null;
});
