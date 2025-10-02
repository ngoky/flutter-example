class CartItem {
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  int quantity;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.quantity = 1,
  });

  // Calculate total price for this item
  double get totalPrice => price * quantity;

  // Create CartItem from Product
  factory CartItem.fromProduct(dynamic product) {
    return CartItem(
      productId: product.apiId,
      name: product.name,
      price: product.price,
      imageUrl: product.imageUrl ?? '',
      category: product.category,
      quantity: 1,
    );
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'quantity': quantity,
    };
  }

  // Create from JSON
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
      quantity: json['quantity'] ?? 1,
    );
  }

  // Copy with updated quantity
  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      name: name,
      price: price,
      imageUrl: imageUrl,
      category: category,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.productId == productId;
  }

  @override
  int get hashCode => productId.hashCode;

  @override
  String toString() {
    return 'CartItem(productId: $productId, name: $name, quantity: $quantity, price: $price)';
  }
}
