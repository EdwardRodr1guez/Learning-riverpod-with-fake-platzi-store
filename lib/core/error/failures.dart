import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int?
  code; // Opcional: para manejar errores HTTP específicos (404, 500, etc)

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

// Error cuando el servidor responde pero con algo mal (500, 404, etc)
class ServerFailure extends Failure {
  const ServerFailure({required String message, int? code})
    : super(message, code: code);
}

// Error de red (No internet, timeout)
class ConnectionFailure extends Failure {
  const ConnectionFailure({String message = 'Sin conexión a internet'})
    : super(message);
}

// Error de autenticación (401, 403)
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({String message = 'No autorizado'})
    : super(message);
}

// Error genérico (el "por si acaso")
class UnknownFailure extends Failure {
  const UnknownFailure({String message = 'Ha ocurrido un error inesperado'})
    : super(message);
}

// Error genérico de validación (email mal formado, password muy corta, etc)
class ValidationFailure extends Failure {
  const ValidationFailure({required String message}) : super(message);
}
