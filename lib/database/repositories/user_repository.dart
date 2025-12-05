import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/user_model.dart';

/// UserRepository provides CRUD operations for users table
/// 
/// All methods use parameterized queries to prevent SQL injection
class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Insert a new user
  /// 
  /// Returns the user_id of the inserted user
  /// Throws exception if email already exists (UNIQUE constraint)
  Future<int> insertUser(User user) async {
    final db = await _dbHelper.database;
    try {
      return await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      throw Exception('Failed to insert user: $e');
    }
  }

  /// Get user by ID
  /// 
  /// Returns null if user not found
  Future<User?> getUserById(int userId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Get user by email
  /// 
  /// Returns null if user not found
  /// Uses index for fast lookup
  Future<User?> getUserByEmail(String email) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'user_email = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Get all users
  /// 
  /// Returns empty list if no users found
  Future<List<User>> getAllUsers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('users');

    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  /// Update user
  /// 
  /// Returns number of rows affected (should be 1)
  Future<int> updateUser(User user) async {
    if (user.userId == null) {
      throw Exception('Cannot update user without user_id');
    }

    final db = await _dbHelper.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'user_id = ?',
      whereArgs: [user.userId],
    );
  }

  /// Delete user by ID
  /// 
  /// Returns number of rows affected (should be 1)
  /// CASCADE delete will also delete associated orders and invoices
  Future<int> deleteUser(int userId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'users',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Authenticate user (check email and password)
  /// 
  /// Returns User if credentials are valid, null otherwise
  Future<User?> authenticateUser(String email, String password) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'user_email = ? AND user_password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Check if email exists
  /// 
  /// Returns true if email exists, false otherwise
  Future<bool> emailExists(String email) async {
    final user = await getUserByEmail(email);
    return user != null;
  }

  /// Get user count
  /// 
  /// Returns total number of users
  Future<int> getUserCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM users');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Search users by name
  /// 
  /// Returns list of users matching the search term
  Future<List<User>> searchUsersByName(String searchTerm) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'user_name LIKE ?',
      whereArgs: ['%$searchTerm%'],
    );

    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }
}

