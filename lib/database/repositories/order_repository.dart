import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/order_model.dart';
import '../models/item_model.dart';

/// OrderRepository provides CRUD operations for orders and order_items tables
/// 
/// All methods use parameterized queries to prevent SQL injection
/// Includes transaction support for multi-table operations
class OrderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Insert a new order
  /// 
  /// Returns the order_id of the inserted order
  Future<int> insertOrder(Order order) async {
    final db = await _dbHelper.database;
    try {
      return await db.insert(
        'orders',
        order.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to insert order: $e');
    }
  }

  /// Get order by ID
  /// 
  /// Returns null if order not found
  Future<Order?> getOrderById(int orderId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'order_id = ?',
      whereArgs: [orderId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Order.fromMap(maps.first);
  }

  /// Get all orders
  /// 
  /// Returns empty list if no orders found
  /// Ordered by order_date descending (newest first)
  Future<List<Order>> getAllOrders() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      orderBy: 'order_date DESC',
    );

    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }

  /// Get orders by user ID
  /// 
  /// Returns list of orders for a specific user
  /// Ordered by order_date descending (newest first)
  /// Uses index for fast lookup
  Future<List<Order>> getOrdersByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'order_date DESC',
    );

    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }

  /// Get orders by status
  /// 
  /// Returns list of orders with the specified status
  Future<List<Order>> getOrdersByStatus(String status) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'order_status = ?',
      whereArgs: [status],
      orderBy: 'order_date DESC',
    );

    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }

  /// Update order
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> updateOrder(Order order) async {
    if (order.orderId == null) {
      throw Exception('Cannot update order without order_id');
    }

    final db = await _dbHelper.database;
    return await db.update(
      'orders',
      order.toMap(),
      where: 'order_id = ?',
      whereArgs: [order.orderId],
    );
  }

  /// Delete order by ID
  /// 
  /// Returns number of rows affected (should be 1)
  /// CASCADE delete will also delete associated order_items and invoices
  Future<int> deleteOrder(int orderId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'orders',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  // ========== Order Items Methods ==========

  /// Insert an order item
  /// 
  /// Returns the order_item_id of the inserted order item
  Future<int> insertOrderItem(OrderItem orderItem) async {
    final db = await _dbHelper.database;
    try {
      return await db.insert(
        'order_items',
        orderItem.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to insert order item: $e');
    }
  }

  /// Get order item by ID
  /// 
  /// Returns null if order item not found
  Future<OrderItem?> getOrderItemById(int orderItemId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'order_items',
      where: 'order_item_id = ?',
      whereArgs: [orderItemId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return OrderItem.fromMap(maps.first);
  }

  /// Get all order items for an order
  /// 
  /// Returns list of order items for the specified order
  /// Uses index for fast lookup
  Future<List<OrderItem>> getOrderItemsByOrderId(int orderId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    return List.generate(maps.length, (i) => OrderItem.fromMap(maps[i]));
  }

  /// Get order items with item details
  /// 
  /// Returns list of order items with joined item information
  Future<List<Map<String, dynamic>>> getOrderItemsWithDetails(int orderId) async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT 
        oi.order_item_id,
        oi.order_id,
        oi.item_id,
        oi.quantity,
        oi.price_at_purchase,
        i.item_name,
        i.item_barcode,
        i.item_description,
        i.item_image_url,
        i.item_category
      FROM order_items oi
      INNER JOIN items i ON oi.item_id = i.item_id
      WHERE oi.order_id = ?
    ''', [orderId]);
  }

  /// Update order item
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> updateOrderItem(OrderItem orderItem) async {
    if (orderItem.orderItemId == null) {
      throw Exception('Cannot update order item without order_item_id');
    }

    final db = await _dbHelper.database;
    return await db.update(
      'order_items',
      orderItem.toMap(),
      where: 'order_item_id = ?',
      whereArgs: [orderItem.orderItemId],
    );
  }

  /// Delete order item by ID
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> deleteOrderItem(int orderItemId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'order_items',
      where: 'order_item_id = ?',
      whereArgs: [orderItemId],
    );
  }

  // ========== Transaction Methods ==========

  /// Create order with items in a transaction
  /// 
  /// Creates an order and all its items atomically
  /// If any operation fails, the entire transaction is rolled back
  /// Returns the created order with its items
  Future<OrderWithItems> createOrderWithItems({
    required int userId,
    required List<OrderItem> items,
    String? paymentMethod,
    String orderStatus = 'pending',
    String paymentStatus = 'pending',
  }) async {
    // Calculate total
    double total = 0.0;
    for (var item in items) {
      total += item.priceAtPurchase * item.quantity;
    }

    return await _dbHelper.transaction((txn) async {
      // Insert order
      final orderMap = {
        'user_id': userId,
        'order_total': total,
        'order_status': orderStatus,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
      };
      final orderId = await txn.insert('orders', orderMap);

      // Insert order items
      final List<OrderItem> insertedItems = [];
      for (var item in items) {
        final itemMap = item.toMap();
        itemMap['order_id'] = orderId;
        final itemId = await txn.insert('order_items', itemMap);
        insertedItems.add(item.copyWith(orderItemId: itemId, orderId: orderId));
      }

      // Create order object
      final order = Order(
        orderId: orderId,
        userId: userId,
        orderTotal: total,
        orderStatus: orderStatus,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
      );

      return OrderWithItems(order: order, items: insertedItems);
    });
  }

  /// Get order with items
  /// 
  /// Returns order with all its items
  Future<OrderWithItems?> getOrderWithItems(int orderId) async {
    final order = await getOrderById(orderId);
    if (order == null) return null;

    final items = await getOrderItemsByOrderId(orderId);
    return OrderWithItems(order: order, items: items);
  }

  /// Get user orders with items
  /// 
  /// Returns list of orders with their items for a specific user
  Future<List<OrderWithItems>> getUserOrdersWithItems(int userId) async {
    final orders = await getOrdersByUserId(userId);
    final List<OrderWithItems> ordersWithItems = [];

    for (var order in orders) {
      final items = await getOrderItemsByOrderId(order.orderId!);
      ordersWithItems.add(OrderWithItems(order: order, items: items));
    }

    return ordersWithItems;
  }

  /// Get order count
  /// 
  /// Returns total number of orders
  Future<int> getOrderCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM orders');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get total sales amount
  /// 
  /// Returns sum of all order totals
  Future<double> getTotalSales() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT SUM(order_total) as total FROM orders');
    final value = result.first['total'];
    return value != null ? (value as num).toDouble() : 0.0;
  }

  /// Get orders in date range
  /// 
  /// Returns list of orders between startDate and endDate
  /// Dates should be in format: 'YYYY-MM-DD HH:MM:SS'
  Future<List<Order>> getOrdersInDateRange(String startDate, String endDate) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'order_date >= ? AND order_date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'order_date DESC',
    );

    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }
}

