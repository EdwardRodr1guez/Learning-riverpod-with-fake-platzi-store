import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/features/auth/presentation/state_management/providers/auth_providers.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. EL "OÍDO" MÁGICO: Escucha cambios para disparar acciones (navegación)
    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (token) {
          if (token != null) {
            // Despertamos al guardián para que nos mande a la Home - es decir, le decimos vaya y refresque de nuevo y valide...
            ref.invalidate(authCheckProvider);
          }
        },
        error: (err, stack) {
          // Opcional: podrías mostrar un SnackBar aquí también
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $err'), backgroundColor: Colors.red),
          );
        },
      );
    });

    final authState = ref.watch(authControllerProvider);

    // NOTA: En un proyecto real, estos controllers deberían estar en un StateProvider
    // o la clase ser StatefulWidget para no perder el texto al redibujar.
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Login Platzi Store')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'john@mail.com', // Ejemplo para la API de Platzi
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),

            // 2. LA UI REACTIVA: Solo se encarga de mostrar botones o loaders
            authState.maybeWhen(
              loading: () => const CircularProgressIndicator(),
              orElse: () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  ref
                      .read(authControllerProvider.notifier)
                      .login(
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );
                },
                child: const Text('Entrar'),
              ),
            ),

            // Mostramos el error si existe, pero sin quitar el botón
            if (authState is AsyncError)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '${authState.error}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
