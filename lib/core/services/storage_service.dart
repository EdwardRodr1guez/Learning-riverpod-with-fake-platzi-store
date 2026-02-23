// lib/core/services/storage_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorageService {
  final FlutterSecureStorage _storage;
  LocalStorageService(this._storage);

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  // Guardamos ambos de golpe
  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  // Recuperar tokens (podemos devolver un Map o un Record)
  Future<Map<String, String?>> getTokens() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    return {'access': access, 'refresh': refresh};
  }

  Future<void> clearAll() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

// Este es el "enchufe" para el servicio de almacenamiento
final storageServiceProvider = Provider<LocalStorageService>((ref) {
  // Instanciamos el plugin de Flutter
  const secureStorage = FlutterSecureStorage();
  // Se lo pasamos a nuestra clase servicio
  return LocalStorageService(secureStorage);
});
