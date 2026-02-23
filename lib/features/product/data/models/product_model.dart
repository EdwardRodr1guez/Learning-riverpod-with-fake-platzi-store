import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.description,
    required super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      price: json['price'],
      description: json['description'],
      // A veces las imágenes vienen con caracteres extraños en esta API, las limpiamos
      images: List<String>.from(
        json['images'],
      ).map((e) => e.replaceAll(RegExp(r'[\[\]"]'), '')).toList(),
    );
  }
}
