class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final int salesCount;
  final List<String> ingredients;
  final String category; // Nueva propiedad

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.salesCount,
    required this.ingredients,
    required this.category,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      salesCount: data['salesCount'] ?? 0,
      ingredients: List<String>.from(data['ingredients'] ?? []),
      category: data['category'] ?? 'Tradicionales',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'salesCount': salesCount,
      'ingredients': ingredients,
      'category': category,
    };
  }
}