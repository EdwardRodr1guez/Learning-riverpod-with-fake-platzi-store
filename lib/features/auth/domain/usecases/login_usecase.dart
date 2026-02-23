import 'package:fpdart/fpdart.dart';
import 'package:learning_1/features/auth/domain/repository/i_auth_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/auth_token_entity.dart';

class LoginUseCase {
  final IAuthRepository _repository;

  LoginUseCase(this._repository);

  Future<Either<Failure, AuthTokenEntity>> execute(
    String email,
    String password,
  ) {
    // Aquí podrías añadir lógica de negocio, como validar
    // que el email tenga un formato correcto antes de llamar al repo
    return _repository.login(email, password);
  }
}
