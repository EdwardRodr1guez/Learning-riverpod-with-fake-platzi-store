import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning_1/core/services/storage_service.dart';
import 'package:learning_1/features/auth/presentation/state_management/providers/auth_providers.dart';
import '../state_management/providers/product_providers.dart'; // Ajusta tu ruta

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchamos el controlador de productos
    final productsState = ref.watch(productControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platzi Store'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Limpiamos tokens y reseteamos el guardián de auth
              await ref.read(storageServiceProvider).clearAll();
              ref.invalidate(authCheckProvider);
            },
          ),
        ],
      ),
      body: productsState.when(
        // 1. ESTADO: DATOS LISTOS
        data: (products) => RefreshIndicator(
          onRefresh: () => ref.read(productControllerProvider.notifier).getProducts(),
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,           // Dos columnas
              childAspectRatio: 0.75,      // Altura del card
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Imagen del producto
                    Expanded(
                      child: Image.network(
                        product.images.first,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        // Manejo de error de imagen por si Platzi tiene links rotos
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 50),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${product.price}',
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        
        // 2. ESTADO: CARGANDO
        loading: () => const Center(child: CircularProgressIndicator()),
        
        // 3. ESTADO: ERROR
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 10),
              Text('¡Ups! $err'),
              ElevatedButton(
                onPressed: () => ref.read(productControllerProvider.notifier).getProducts(),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}