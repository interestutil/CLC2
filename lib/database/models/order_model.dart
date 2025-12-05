/// Order model representing an order in the database
class Order {
  final int? orderId;
  final int userId;
  final String? orderDate;
  final double orderTotal;
  final String orderStatus;
  final String? paymentMethod;
  final String paymentStatus;

  Order({
    this.orderId,
    required this.userId,
    this.orderDate,
    required this.orderTotal,
    this.orderStatus = 'pending',
    this.paymentMethod,
    this.paymentStatus = 'pending',
  });

  /// Convert Order to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'order_id': orderId,
      'user_id': userId,
      'order_date': orderDate,
      'order_total': orderTotal,
      'order_status': orderStatus,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
    };
  }

  /// Create Order from Map (database result)
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      orderId: map['order_id'] as int?,
      userId: map['user_id'] as int,
      orderDate: map['order_date'] as String?,
      orderTotal: (map['order_total'] as num).toDouble(),
      orderStatus: map['order_status'] as String? ?? 'pending',
      paymentMethod: map['payment_method'] as String?,
      paymentStatus: map['payment_status'] as String? ?? 'pending',
    );
  }

  /// Create a copy of Order with updated fields
  Order copyWith({
    int? orderId,
    int? userId,
    String? orderDate,
    double? orderTotal,
    String? orderStatus,
    String? paymentMethod,
    String? paymentStatus,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      orderDate: orderDate ?? this.orderDate,
      orderTotal: orderTotal ?? this.orderTotal,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }

  @override
  String toString() {
    return 'Order(orderId: $orderId, userId: $userId, orderTotal: $orderTotal, orderStatus: $orderStatus)';
  }
}

/// OrderItem model representing an item within an order
class OrderItem {
  final int? orderItemId;
  final int orderId;
  final int itemId;
  final int quantity;
  final double priceAtPurchase;

  OrderItem({
    this.orderItemId,
    required this.orderId,
    required this.itemId,
    required this.quantity,
    required this.priceAtPurchase,
  });

  /// Convert OrderItem to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'order_item_id': orderItemId,
      'order_id': orderId,
      'item_id': itemId,
      'quantity': quantity,
      'price_at_purchase': priceAtPurchase,
    };
  }

  /// Create OrderItem from Map (database result)
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      orderItemId: map['order_item_id'] as int?,
      orderId: map['order_id'] as int,
      itemId: map['item_id'] as int,
      quantity: map['quantity'] as int,
      priceAtPurchase: (map['price_at_purchase'] as num).toDouble(),
    );
  }

  /// Create a copy of OrderItem with updated fields
  OrderItem copyWith({
    int? orderItemId,
    int? orderId,
    int? itemId,
    int? quantity,
    double? priceAtPurchase,
  }) {
    return OrderItem(
      orderItemId: orderItemId ?? this.orderItemId,
      orderId: orderId ?? this.orderId,
      itemId: itemId ?? this.itemId,
      quantity: quantity ?? this.quantity,
      priceAtPurchase: priceAtPurchase ?? this.priceAtPurchase,
    );
  }

  @override
  String toString() {
    return 'OrderItem(orderItemId: $orderItemId, orderId: $orderId, itemId: $itemId, quantity: $quantity)';
  }
}

/// OrderWithItems model combining order and its items
class OrderWithItems {
  final Order order;
  final List<OrderItem> items;

  OrderWithItems({
    required this.order,
    required this.items,
  });

  double get totalAmount {
    return items.fold(0.0, (sum, item) => sum + (item.priceAtPurchase * item.quantity));
  }
}

