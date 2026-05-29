class CartItem {
  final String id;
  final String productName;
  final double productPrice;
  final String imageUrl;
  int quantity;
  // Complementos
  bool palillos;
  bool tenedor;
  bool servilletas;
  bool wasabi;
  bool jengibre;

  CartItem({
    required this.id,
    required this.productName,
    required this.productPrice,
    required this.imageUrl,
    this.quantity = 1,
    this.palillos = false,
    this.tenedor = false,
    this.servilletas = false,
    this.wasabi = false,
    this.jengibre = false,
  });
}