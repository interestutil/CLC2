import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// DatabaseHelper manages SQLite database connection and initialization
/// 
/// This class provides:
/// - Singleton database instance
/// - Database creation and schema initialization
/// - Foreign key constraint enforcement
/// - Index creation for performance
/// - Transaction management
class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const String _databaseName = 'shopping_app.db';
  static const int _databaseVersion = 1;

  /// Get database instance (creates if doesn't exist)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database with schema and indexes
  Future<Database> _initDatabase() async {
    // Get database path
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);

    // Open/create database
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  /// Configure database settings (enable foreign keys)
  Future<void> _onConfigure(Database db) async {
    // Enable foreign key constraints
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Create database schema
  Future<void> _onCreate(Database db, int version) async {
    // Enable foreign keys
    await db.execute('PRAGMA foreign_keys = ON');

    // Create users table
    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_name TEXT NOT NULL,
        user_email TEXT UNIQUE NOT NULL,
        user_phone TEXT,
        user_password TEXT NOT NULL,
        registration_date TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create items table
    await db.execute('''
      CREATE TABLE items (
        item_id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_name TEXT NOT NULL,
        item_price REAL NOT NULL,
        item_barcode TEXT UNIQUE,
        item_description TEXT,
        item_image_url TEXT,
        item_category TEXT,
        stock_quantity INTEGER DEFAULT 0
      )
    ''');

    // Create orders table
    await db.execute('''
      CREATE TABLE orders (
        order_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        order_date TEXT DEFAULT CURRENT_TIMESTAMP,
        order_total REAL NOT NULL,
        order_status TEXT DEFAULT 'pending',
        payment_method TEXT,
        payment_status TEXT DEFAULT 'pending',
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');

    // Create order_items table
    await db.execute('''
      CREATE TABLE order_items (
        order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price_at_purchase REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
        FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE RESTRICT
      )
    ''');

    // Create invoices table
    await db.execute('''
      CREATE TABLE invoices (
        invoice_id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER UNIQUE NOT NULL,
        invoice_date TEXT DEFAULT CURRENT_TIMESTAMP,
        invoice_data TEXT,
        is_sent INTEGER DEFAULT 0,
        FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for performance
    await _createIndexes(db);
  }

  /// Create database indexes
  Future<void> _createIndexes(Database db) async {
    // Index on user_email for fast lookups
    await db.execute('''
      CREATE INDEX idx_users_email ON users(user_email)
    ''');

    // Index on item_barcode for fast product lookups
    await db.execute('''
      CREATE INDEX idx_items_barcode ON items(item_barcode)
    ''');

    // Index on order_date for fast order queries
    await db.execute('''
      CREATE INDEX idx_orders_date ON orders(order_date)
    ''');

    // Index on order_id in order_items for fast joins
    await db.execute('''
      CREATE INDEX idx_order_items_order_id ON order_items(order_id)
    ''');

    // Index on item_id in order_items for fast joins
    await db.execute('''
      CREATE INDEX idx_order_items_item_id ON order_items(item_id)
    ''');

    // Index on user_id in orders for fast user order queries
    await db.execute('''
      CREATE INDEX idx_orders_user_id ON orders(user_id)
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future schema migrations here
    // For now, drop and recreate (not recommended for production)
    if (oldVersion < newVersion) {
      // In production, use ALTER TABLE statements instead
      await db.execute('DROP TABLE IF EXISTS invoices');
      await db.execute('DROP TABLE IF EXISTS order_items');
      await db.execute('DROP TABLE IF EXISTS orders');
      await db.execute('DROP TABLE IF EXISTS items');
      await db.execute('DROP TABLE IF EXISTS users');
      await _onCreate(db, newVersion);
    }
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Execute a transaction
  /// 
  /// Example:
  /// ```dart
  /// await DatabaseHelper.instance.transaction((db) async {
  ///   await db.insert('orders', orderData);
  ///   await db.insert('order_items', itemData);
  /// });
  /// ```
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return await db.transaction(action);
  }

  /// Execute raw SQL query
  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return await db.rawQuery(sql, arguments);
  }

  /// Execute raw SQL statement
  Future<int> rawUpdate(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return await db.rawUpdate(sql, arguments);
  }

  /// Delete database file (useful for testing/reset)
  Future<void> deleteDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    await sqflite.deleteDatabase(path);
  }
}

