import '../../domain/entities/auth_token_entity.dart';

class AuthTokenModel extends AuthTokenEntity {
  AuthTokenModel({
    required super.accessToken,
    required super.refreshToken,
  });

  // Platzi devuelve: {"access_token": "...", "refresh_token": "..."}
  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );
  }

  // Por si necesitamos enviarlo de vuelta o guardarlo en local
  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
    };
  }
}