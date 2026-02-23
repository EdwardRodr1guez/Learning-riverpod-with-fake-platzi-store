class AuthTokenEntity {
  final String accessToken;
  final String refreshToken;

  AuthTokenEntity({
    required this.accessToken,
    required this.refreshToken,
  });
}