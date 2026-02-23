# learning_1

Failures:

Podría convenir crear features globales dentro de /core y errores locales en /feature/<nombre de la feature>

- global failure: Viven en core/error/. Son los "clásicos" que ocurren en cualquier lado: ServerFailure, NoInternetFailure, CacheFailure, UnknownFailure.

- Feature Failures (Específicos): Solo los creas si el error significa algo especial para el negocio, como credenciales inválidas, usuario bloqueado, etc.

