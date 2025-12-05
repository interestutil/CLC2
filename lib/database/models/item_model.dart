/// Item model representing a product/item in the database
class Item {
  final int? itemId;
  final String itemName;
  final double itemPrice;
  final String? itemBarcode;
  final String? itemDescription;
  final String? itemImageUrl;
  final String? itemCategory;
  final int stockQuantity;

  Item({
    this.itemId,
    required this.itemName,
    required this.itemPrice,
    this.itemBarcode,
    this.itemDescription,
    this.itemImageUrl,
    this.itemCategory,
    this.stockQuantity = 0,
  });

  /// Convert Item to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'item_id': itemId,
      'item_name': itemName,
      'item_price': itemPrice,
      'item_barcode': itemBarcode,
      'item_description': itemDescription,
      'item_image_url': itemImageUrl,
      'item_category': itemCategory,
      'stock_quantity': stockQuantity,
    };
  }

  /// Create Item from Map (database result)
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      itemId: map['item_id'] as int?,
      itemName: map['item_name'] as String,
      itemPrice: (map['item_price'] as num).toDouble(),
      itemBarcode: map['item_barcode'] as String?,
      itemDescription: map['item_description'] as String?,
      itemImageUrl: map['item_image_url'] as String?,
      itemCategory: map['item_category'] as String?,
      stockQuantity: map['stock_quantity'] as int? ?? 0,
    );
  }

  /// Create a copy of Item with updated fields
  Item copyWith({
    int? itemId,
    String? itemName,
    double? itemPrice,
    String? itemBarcode,
    String? itemDescription,
    String? itemImageUrl,
    String? itemCategory,
    int? stockQuantity,
  }) {
    return Item(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemPrice: itemPrice ?? this.itemPrice,
      itemBarcode: itemBarcode ?? this.itemBarcode,
      itemDescription: itemDescription ?? this.itemDescription,
      itemImageUrl: itemImageUrl ?? this.itemImageUrl,
      itemCategory: itemCategory ?? this.itemCategory,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  @override
  String toString() {
    return 'Item(itemId: $itemId, itemName: $itemName, itemPrice: $itemPrice, itemBarcode: $itemBarcode)';
  }
}

