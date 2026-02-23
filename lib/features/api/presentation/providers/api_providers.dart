import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/features/api/data/repositories/api_repository.dart';
import 'package:learning_1/features/api/domain/repositories/i_api_repository.dart';

// 1. El motor de red (Dio)
// Lo mantenemos como un Provider básico porque no cambia de estado.
// Lo creamos asi, desacoplado de apirepositoryProvider (implementation) para facilitar el testing.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
      connectTimeout: const Duration(
        seconds: 15,
      ), // Es el tiempo que Dio espera para establecer la conexión inicial con el servidor (el famoso TCP handshake). Si el servidor está caído o la IP no responde, salta este.
      sendTimeout: const Duration(
        seconds: 15,
      ), //Es el tiempo máximo para enviar los datos al servidor. Esto es crítico cuando subes archivos pesados (postMultipart). Si el internet de subida del usuario es muy lento y el tiempo se agota antes de terminar de enviar los bytes, salta este.
      receiveTimeout: const Duration(seconds: 15),
      //Es el tiempo que esperas desde que se establece la conexión hasta que recibes el primer paquete de respuesta, o el intervalo entre paquetes. Si el servidor se queda procesando una consulta eterna en la base de datos y no responde nada, salta este.
    ),
  );

  dio.interceptors.add(
    LogInterceptor(
      requestHeader: true, // Para ver si mandas bien los Tokens
      requestBody: true, // Para ver qué estás enviando al server
      responseBody: true, // Para ver qué te está respondiendo el server
      responseHeader: false, // Normalmente no lo necesitamos
      error: true, // Fundamental para ver qué falló
      // Este pequeño truco permite imprimir logs largos sin que se corten en consola
      logPrint: (object) => print('🌐 DIO_LOG: $object'),
    ),
  );

  return dio;
});

// 2. El Repositorio vinculado a la interfaz
// Usamos IApiRepository para que el resto de la app no dependa de la clase concreta.
final apiRepositoryProvider = Provider<IApiRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiRepository(dio);
});
