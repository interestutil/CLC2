import 'product_model.dart';

/// Cart item model representing a product in the shopping cart
class CartItem {
  final Product product;
  int quantity;

  CartItem(this.product, this.quantity);

  /// Get total price for this cart item
  double get totalPrice => product.price * quantity;

  @override
  String toString() => 'CartItem(product: ${product.name}, quantity: $quantity)';
}

