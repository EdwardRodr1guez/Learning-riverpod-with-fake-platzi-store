import 'package:fpdart/fpdart.dart';
import 'package:learning_1/core/error/failures.dart';

/// Interfaz del repositorio de API, define los métodos para realizar solicitudes HTTP (aquí se define el qué, no el cómo).
abstract class IApiRepository {
  //El failure tenemos que crearlo nosotros, no viene con fpdart
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  });
  Future<Either<Failure, T>> post<T>(String path, {dynamic data});
  Future<Either<Failure, T>> put<T>(String path, {dynamic data});
  Future<Either<Failure, T>> delete<T>(String path);
  Future<Either<Failure, T>> patch<T>(String path, {dynamic data});
  Future<Either<Failure, T>> postMultipart<T>(
    String path, {
    required Map<String, dynamic> formData,
  });
}
