import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/item_model.dart';

/// ItemRepository provides CRUD operations for items table
/// 
/// All methods use parameterized queries to prevent SQL injection
class ItemRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Insert a new item
  /// 
  /// Returns the item_id of the inserted item
  /// Throws exception if barcode already exists (UNIQUE constraint)
  Future<int> insertItem(Item item) async {
    final db = await _dbHelper.database;
    try {
      return await db.insert(
        'items',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to insert item: $e');
    }
  }

  /// Get item by ID
  /// 
  /// Returns null if item not found
  Future<Item?> getItemById(int itemId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'item_id = ?',
      whereArgs: [itemId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Item.fromMap(maps.first);
  }

  /// Get item by barcode
  /// 
  /// Returns null if item not found
  /// Uses index for fast lookup
  Future<Item?> getItemByBarcode(String barcode) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'item_barcode = ?',
      whereArgs: [barcode],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Item.fromMap(maps.first);
  }

  /// Get all items
  /// 
  /// Returns empty list if no items found
  Future<List<Item>> getAllItems() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('items');

    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  /// Get items by category
  /// 
  /// Returns list of items in the specified category
  Future<List<Item>> getItemsByCategory(String category) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'item_category = ?',
      whereArgs: [category],
    );

    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  /// Search items by name
  /// 
  /// Returns list of items matching the search term
  Future<List<Item>> searchItemsByName(String searchTerm) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'item_name LIKE ?',
      whereArgs: ['%$searchTerm%'],
    );

    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  /// Update item
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> updateItem(Item item) async {
    if (item.itemId == null) {
      throw Exception('Cannot update item without item_id');
    }

    final db = await _dbHelper.database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'item_id = ?',
      whereArgs: [item.itemId],
    );
  }

  /// Delete item by ID
  /// 
  /// Returns number of rows affected (should be 1)
  /// Will fail if item is referenced in order_items (DELETE RESTRICT)
  Future<int> deleteItem(int itemId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'items',
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }

  /// Update stock quantity
  /// 
  /// Updates stock_quantity for an item
  /// Returns number of rows affected (should be 1)
  Future<int> updateStockQuantity(int itemId, int quantity) async {
    final db = await _dbHelper.database;
    return await db.update(
      'items',
      {'stock_quantity': quantity},
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
  }

  /// Decrease stock quantity
  /// 
  /// Decreases stock_quantity by the specified amount
  /// Returns number of rows affected (should be 1)
  Future<int> decreaseStockQuantity(int itemId, int quantity) async {
    final db = await _dbHelper.database;
    return await db.rawUpdate(
      'UPDATE items SET stock_quantity = stock_quantity - ? WHERE item_id = ?',
      [quantity, itemId],
    );
  }

  /// Increase stock quantity
  /// 
  /// Increases stock_quantity by the specified amount
  /// Returns number of rows affected (should be 1)
  Future<int> increaseStockQuantity(int itemId, int quantity) async {
    final db = await _dbHelper.database;
    return await db.rawUpdate(
      'UPDATE items SET stock_quantity = stock_quantity + ? WHERE item_id = ?',
      [quantity, itemId],
    );
  }

  /// Get items with low stock
  /// 
  /// Returns list of items where stock_quantity is less than or equal to threshold
  Future<List<Item>> getItemsWithLowStock(int threshold) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'stock_quantity <= ?',
      whereArgs: [threshold],
    );

    return List.generate(maps.length, (i) => Item.fromMap(maps[i]));
  }

  /// Get item count
  /// 
  /// Returns total number of items
  Future<int> getItemCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM items');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Check if barcode exists
  /// 
  /// Returns true if barcode exists, false otherwise
  Future<bool> barcodeExists(String barcode) async {
    final item = await getItemByBarcode(barcode);
    return item != null;
  }

  /// Bulk insert items
  /// 
  /// Inserts multiple items in a transaction
  /// Returns list of inserted item_ids
  Future<List<int>> insertItems(List<Item> items) async {
    return await _dbHelper.transaction((txn) async {
      final List<int> ids = [];
      for (var item in items) {
        final id = await txn.insert('items', item.toMap());
        ids.add(id);
      }
      return ids;
    });
  }
}

