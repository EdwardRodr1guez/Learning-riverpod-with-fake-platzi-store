import 'package:fpdart/fpdart.dart';
import 'package:learning_1/features/auth/domain/entities/auth_token_entity.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class IAuthRepository {
  Future<Either<Failure, AuthTokenEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> getProfile();
  Future<Either<Failure, AuthTokenEntity>> refreshToken(String token);
  Future<Either<Failure, void>> logout();
}
