import 'package:fpdart/fpdart.dart';
import 'package:learning_1/features/api/domain/repositories/i_api_repository.dart';
import 'package:learning_1/features/auth/domain/repository/i_auth_repository.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_token_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../models/auth_token_model.dart';
import '../models/user_model.dart';

class AuthRepository implements IAuthRepository {
  final IApiRepository _api;

  AuthRepository(this._api);

  @override
  Future<Either<Failure, AuthTokenEntity>> login(
    String email,
    String password,
  ) async {
    // 1. VALIDACIONES LOCALES (El "muro" antes de la API)
    // Centralizamos aquí para no "pajarear" buscando en Use Cases
    if (email.isEmpty || password.isEmpty) {
      return const Left(
        ValidationFailure(message: 'No olvides rellenar todos los campos.'),
      );
    }

    if (!email.contains('@')) {
      // Validación simple para el ejemplo
      return const Left(
        ValidationFailure(message: 'Ese correo no parece muy real, revísalo.'),
      );
    }

    if (password.length < 6) {
      return const Left(
        ValidationFailure(
          message: 'La contraseña es demasiado corta (mínimo 6).',
        ),
      );
    }

    // 2. LLAMADA A LA API
    final result = await _api.post<Map<String, dynamic>>(
      'https://api.escuelajs.co/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );

    // ===========================================================================
    // ESTRATEGIA 1: El Optimista (.map)
    // Pros: Código limpio y corto.
    // Contras: Si el JSON cambia (ej: 'id' pasa de int a String), lanza TypeError
    // y hace crash en la app porque .map no maneja excepciones del callback.
    // ===========================================================================
    // return result.map((data) => AuthTokenModel.fromJson(data));

    // ===========================================================================
    // ESTRATEGIA 2: El Controlador (.fold manual)
    // Pros: Permite personalizar el error (Left) y el éxito (Right) por separado.
    // Contras: Verboso. Si el .fromJson falla, sigue lanzando excepción no controlada.
    // ===========================================================================
    /*
  return result.fold(
    (failure) => Left(failure), 
    (data) => Right(AuthTokenModel.fromJson(data))
  );
  */

    // ===========================================================================
    // ESTRATEGIA 3: El Seguro (flatMap + try/catch manual)
    // Pros: Blindado. Si el parseo falla, devuelve un Left(Failure) en lugar de crash.
    // Contras: Estéticamente ruidoso debido a las llaves y el bloque catch.
    // ===========================================================================
    /*
  return result.flatMap((data) {
    try {
      return Right(AuthTokenModel.fromJson(data));
    } catch (e) {
      return const Left(ServerFailure('Error inesperado al procesar datos'));
    }
  });
  */

    // ===========================================================================
    // ESTRATEGIA 4: El Elegante (flatMap + Either.tryCatch) - RECOMENDADA
    // Pros: Máxima seguridad funcional. Captura excepciones de parseo y las
    // convierte en Left automáticamente. Mantiene el flujo de "tubería" (pipeline).
    // Contras: Requiere entender bien la firma de tryCatch de fpdart.
    // ===========================================================================
    return result.flatMap(
      (data) => Either.tryCatch(
        () => AuthTokenModel.fromJson(data),
        (error, stackTrace) =>
            ServerFailure(message: 'Error de parseo: ${error.toString()}'),
      ),
    );
  }

  /*
  @override
  Future<Either<Failure, AuthTokenEntity>> login(
    String email,
    String password,
  ) async {
    final result = await _api.post<Map<String, dynamic>>(
      'https://api.escuelajs.co/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );

    // .map transforma el contenido del Right si la petición fue exitosa
    //return result.map((data) => AuthTokenModel.fromJson(data));
    return result.fold((failure) {
      // Aquí personalizas según el tipo de fallo
      if (failure is UnauthorizedFailure) {
        return const Left(
          UnauthorizedFailure(
            message:
                'El correo o la contraseña no son válidos. Inténtalo de nuevo.',
          ),
        );
      }
      return const Left(
        ServerFailure(
          message: 'Tenemos problemas con el servidor. Inténtalo más tarde.',
        ),
      );
    }, (data) => Right(AuthTokenModel.fromJson(data)));
  }
  */

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    final result = await _api.get<Map<String, dynamic>>(
      'https://api.escuelajs.co/api/v1/auth/profile',
    );

    return result.map((data) => UserModel.fromJson(data));
  }

  @override
  Future<Either<Failure, AuthTokenEntity>> refreshToken(String token) async {
    final result = await _api.post<Map<String, dynamic>>(
      'https://api.escuelajs.co/api/v1/auth/refresh-token',
      data: {'refreshToken': token},
    );

    return result.map((data) => AuthTokenModel.fromJson(data));
  }

  @override
  Future<Either<Failure, void>> logout() async {
    // Aquí más adelante limpiaremos el SecureStorage o caché local
    return const Right(null);
  }
}
