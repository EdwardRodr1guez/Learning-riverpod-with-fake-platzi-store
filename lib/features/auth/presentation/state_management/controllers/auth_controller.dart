import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/core/services/storage_service.dart';
import 'package:learning_1/features/auth/domain/entities/auth_token_entity.dart';
import 'package:learning_1/features/auth/domain/usecases/login_usecase.dart';

/*class AuthController extends StateNotifier<AsyncValue<AuthTokenEntity?>> {
  final LoginUseCase _loginUseCase;

  // Empezamos con estado "data null" (nadie logueado)
  AuthController(this._loginUseCase) : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    // Ponemos la UI en modo "Cargando"
    state = const AsyncValue.loading();

    final result = await _loginUseCase.execute(email, password);

    // Mapeamos el Either de fpdart al estado de Riverpod
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (token) => AsyncValue.data(token),
    );
  }
}*/

class AuthController extends StateNotifier<AsyncValue<AuthTokenEntity?>> {
  final LoginUseCase _loginUseCase;
  final LocalStorageService _storageService; // inyectamos el servicio ... no necesariamente use case porque no es necesario una feature, con interfaz con implementacion... es demasiado

  AuthController(this._loginUseCase, this._storageService)
    : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();

    final result = await _loginUseCase.execute(email, password);

    // Aquí usamos el await delante del fold para que nos deje guardar en el disco
    await result.fold(
      (failure) async {
        state = AsyncValue.error(failure.message, StackTrace.current);
      },
      (token) async {
        // 1. Guardamos AMBOS tokens en el Secure Storage
        // Asegúrate de que tu entidad tenga estos nombres de campos
        await _storageService.saveTokens(
          access: token.accessToken,
          refresh: token.refreshToken,
        );

        // 2. Actualizamos el estado para que la UI sepa que lo logramos
        state = AsyncValue.data(token);
      },
    );
  }
}
