/// Product model (renamed from fillter for better naming)
class Product {
  final String name;
  final String barcode;
  double price;

  Product(this.name, this.barcode, this.price);

  @override
  String toString() => 'Product(name: $name, barcode: $barcode, price: $price)';
}

