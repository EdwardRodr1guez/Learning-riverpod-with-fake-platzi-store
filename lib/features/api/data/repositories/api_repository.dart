import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:learning_1/core/error/failures.dart';
import '../../domain/repositories/i_api_repository.dart';

class ApiRepository implements IApiRepository {
  final Dio _dio;

  ApiRepository(this._dio);

  @override
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _handleRequest(
      () => _dio.get(path, queryParameters: queryParameters),
    );
  }

  @override
  Future<Either<Failure, T>> post<T>(String path, {dynamic data}) async {
    return _handleRequest(() => _dio.post(path, data: data));
  }

  @override
  Future<Either<Failure, T>> put<T>(String path, {dynamic data}) async {
    return _handleRequest(() => _dio.put(path, data: data));
  }

  @override
  Future<Either<Failure, T>> patch<T>(String path, {dynamic data}) async {
    return _handleRequest(() => _dio.patch(path, data: data));
  }

  @override
  Future<Either<Failure, T>> delete<T>(String path) async {
    return _handleRequest(() => _dio.delete(path));
  }

  @override
  Future<Either<Failure, T>> postMultipart<T>(
    String path, {
    required Map<String, dynamic> formData,
  }) async {
    // Convertimos el mapa a FormData, que es lo que Dio espera para multiparts
    final data = FormData.fromMap(formData);
    return _handleRequest(() => _dio.post(path, data: data));
  }

  // --- El "Cerebro" que procesa todo ---
  Future<Either<Failure, T>> _handleRequest<T>(
    Future<Response> Function() request,
  ) async {
    try {
      final response = await request();

      // En Dio, si no hay excepción, el status está en el rango 200-299
      // Hacemos el cast a T (que suele ser Map<String, dynamic> o List<dynamic>)
      return Right(response.data as T);
    } on DioException catch (e, stack) {
      // AQUÍ: Es donde enviarías a Sentry el error original y el stack
      // Sentry.captureException(e, stackTrace: stack);

      return Left(_mapDioExceptionToFailure(e));
    } catch (e) {
      // Errores inesperados (ej. error de casting de tipos)
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Failure _mapDioExceptionToFailure(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ConnectionFailure(
          message: 'Error de conexión con el servidor',
        );

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final errorMessage = e.response?.data is Map
            ? e.response?.data['message'] ?? 'Error del servidor'
            : 'Error inesperado del servidor';

        if (statusCode == 401 || statusCode == 403) {
          return UnauthorizedFailure(message: errorMessage);
        }

        return ServerFailure(message: errorMessage, code: statusCode);

      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'La petición fue cancelada');

      case DioExceptionType.badCertificate:
        return const ServerFailure(
          message: 'Certificado de seguridad no válido',
        );
      default:
        return const UnknownFailure();
    }
  }
}
