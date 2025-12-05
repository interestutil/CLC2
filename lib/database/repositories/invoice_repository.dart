import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/invoice_model.dart';
import '../models/order_model.dart';

/// InvoiceRepository provides CRUD operations for invoices table
/// 
/// All methods use parameterized queries to prevent SQL injection
class InvoiceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Insert a new invoice
  /// 
  /// Returns the invoice_id of the inserted invoice
  /// Throws exception if order_id already has an invoice (UNIQUE constraint)
  Future<int> insertInvoice(Invoice invoice) async {
    final db = await _dbHelper.database;
    try {
      return await db.insert(
        'invoices',
        invoice.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to insert invoice: $e');
    }
  }

  /// Get invoice by ID
  /// 
  /// Returns null if invoice not found
  Future<Invoice?> getInvoiceById(int invoiceId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Invoice.fromMap(maps.first);
  }

  /// Get invoice by order ID
  /// 
  /// Returns null if invoice not found
  /// Uses UNIQUE constraint for fast lookup
  Future<Invoice?> getInvoiceByOrderId(int orderId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      where: 'order_id = ?',
      whereArgs: [orderId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Invoice.fromMap(maps.first);
  }

  /// Get all invoices
  /// 
  /// Returns empty list if no invoices found
  /// Ordered by invoice_date descending (newest first)
  Future<List<Invoice>> getAllInvoices() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      orderBy: 'invoice_date DESC',
    );

    return List.generate(maps.length, (i) => Invoice.fromMap(maps[i]));
  }

  /// Get unsent invoices
  /// 
  /// Returns list of invoices where is_sent = 0
  Future<List<Invoice>> getUnsentInvoices() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      where: 'is_sent = ?',
      whereArgs: [0],
      orderBy: 'invoice_date DESC',
    );

    return List.generate(maps.length, (i) => Invoice.fromMap(maps[i]));
  }

  /// Get sent invoices
  /// 
  /// Returns list of invoices where is_sent = 1
  Future<List<Invoice>> getSentInvoices() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      where: 'is_sent = ?',
      whereArgs: [1],
      orderBy: 'invoice_date DESC',
    );

    return List.generate(maps.length, (i) => Invoice.fromMap(maps[i]));
  }

  /// Update invoice
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> updateInvoice(Invoice invoice) async {
    if (invoice.invoiceId == null) {
      throw Exception('Cannot update invoice without invoice_id');
    }

    final db = await _dbHelper.database;
    return await db.update(
      'invoices',
      invoice.toMap(),
      where: 'invoice_id = ?',
      whereArgs: [invoice.invoiceId],
    );
  }

  /// Delete invoice by ID
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> deleteInvoice(int invoiceId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'invoices',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
    );
  }

  /// Mark invoice as sent
  /// 
  /// Updates is_sent to 1
  /// Returns number of rows affected (should be 1)
  Future<int> markInvoiceAsSent(int invoiceId) async {
    final db = await _dbHelper.database;
    return await db.update(
      'invoices',
      {'is_sent': 1},
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
    );
  }

  /// Mark invoice as unsent
  /// 
  /// Updates is_sent to 0
  /// Returns number of rows affected (should be 1)
  Future<int> markInvoiceAsUnsent(int invoiceId) async {
    final db = await _dbHelper.database;
    return await db.update(
      'invoices',
      {'is_sent': 0},
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
    );
  }

  /// Get invoice with order details
  /// 
  /// Returns invoice with joined order information
  Future<Map<String, dynamic>?> getInvoiceWithOrderDetails(int invoiceId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        i.invoice_id,
        i.order_id,
        i.invoice_date,
        i.invoice_data,
        i.is_sent,
        o.user_id,
        o.order_date,
        o.order_total,
        o.order_status,
        o.payment_method,
        o.payment_status
      FROM invoices i
      INNER JOIN orders o ON i.order_id = o.order_id
      WHERE i.invoice_id = ?
    ''', [invoiceId]);

    if (maps.isEmpty) return null;
    return maps.first;
  }

  /// Get invoices for a user
  /// 
  /// Returns list of invoices for orders belonging to a specific user
  Future<List<Invoice>> getInvoicesByUserId(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT i.*
      FROM invoices i
      INNER JOIN orders o ON i.order_id = o.order_id
      WHERE o.user_id = ?
      ORDER BY i.invoice_date DESC
    ''', [userId]);

    return List.generate(maps.length, (i) => Invoice.fromMap(maps[i]));
  }

  /// Get invoice count
  /// 
  /// Returns total number of invoices
  Future<int> getInvoiceCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM invoices');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Check if order has invoice
  /// 
  /// Returns true if invoice exists for the order, false otherwise
  Future<bool> orderHasInvoice(int orderId) async {
    final invoice = await getInvoiceByOrderId(orderId);
    return invoice != null;
  }

  /// Create invoice from order
  /// 
  /// Creates an invoice for an order with invoice_data
  /// Returns the created invoice
  Future<Invoice> createInvoiceFromOrder(int orderId, String invoiceData) async {
    final invoice = Invoice(
      orderId: orderId,
      invoiceData: invoiceData,
      isSent: false,
    );

    final invoiceId = await insertInvoice(invoice);
    return invoice.copyWith(invoiceId: invoiceId);
  }

  /// Get invoices in date range
  /// 
  /// Returns list of invoices between startDate and endDate
  /// Dates should be in format: 'YYYY-MM-DD HH:MM:SS'
  Future<List<Invoice>> getInvoicesInDateRange(String startDate, String endDate) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'invoices',
      where: 'invoice_date >= ? AND invoice_date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'invoice_date DESC',
    );

    return List.generate(maps.length, (i) => Invoice.fromMap(maps[i]));
  }
}

