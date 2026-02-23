import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

// Importa tu repositorio y tus failures
import 'package:learning_1/features/api/data/repositories/api_repository.dart';
import 'package:learning_1/core/error/failures.dart';

// Esta línea le dice a build_runner que genere el Mock de Dio
@GenerateMocks([Dio])
import 'api_repository_test.mocks.dart'; 

void main() {
  // Aquí declaramos lo que vamos a usar
  late MockDio mockDio;
  late ApiRepository repository;

  // El setUp inicializa los objetos antes de cada test individual
  setUp(() {
    mockDio = MockDio();
    repository = ApiRepository(mockDio);
  });

  // Un grupo para organizar todos los tests del método GET
 
 
 group('Método GET -', () {
    const tPath = 'https://api.test.com/data';
    const tData = {'id': 1, 'name': 'Item de prueba'};

    test('debe retornar Right con los datos cuando el servidor responde 200', () async {
      // 1. ARRANGE (Preparar el escenario)
      // Configuramos el mock para que cuando llamen a 'get', devuelva un 200 OK
      when(mockDio.get(any, queryParameters: anyNamed('queryParameters')))
          .thenAnswer((_) async => Response(
                data: tData,
                statusCode: 200,
                requestOptions: RequestOptions(path: tPath),
              ));

      // 2. ACT (Ejecutar la acción)
      // Aquí es donde usamos el repositorio que decía que no se usaba
      final result = await repository.get<Map<String, dynamic>>(tPath);

      // 3. ASSERT (Verificar)
      // Verificamos que el resultado sea un Right (éxito)
      expect(result, isA<Right<Failure, Map<String, dynamic>>>());
      
      // Verificamos que los datos internos sean los que mandó el "servidor"
      result.fold(
        (failure) => fail('No debería devolver un Failure'),
        (data) => expect(data, tData),
      );

      // Verificamos que realmente se llamó a Dio una vez con ese path
      verify(mockDio.get(tPath)).called(1);
    });
  });
 
 }