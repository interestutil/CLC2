# SQLite Database Files - Quick Reference

This document lists all the database-related files that have been added to your project.

## File Structure

```
CLC2/
├── lib/
│   └── database/
│       ├── database_helper.dart          # Database connection and initialization
│       ├── models/
│       │   ├── user_model.dart          # User data model
│       │   ├── item_model.dart          # Item/Product data model
│       │   ├── order_model.dart         # Order and OrderItem data models
│       │   └── invoice_model.dart       # Invoice data model
│       └── repositories/
│           ├── user_repository.dart     # User CRUD operations
│           ├── item_repository.dart     # Item CRUD operations
│           ├── order_repository.dart    # Order CRUD operations
│           └── invoice_repository.dart  # Invoice CRUD operations
├── database_schema.sql                   # Complete SQL schema definition
├── sample_data.sql                       # Sample data for testing
├── integration_guide.md                  # Detailed usage guide
└── DATABASE_FILES_README.md             # This file

```

## Quick Start

1. **Add dependencies** to `pubspec.yaml`:
   ```yaml
   dependencies:
     sqflite: ^2.3.0
     path: ^1.8.3
   ```

2. **Initialize database** in your `main.dart`:
   ```dart
   import 'package:clc/database/database_helper.dart';
   
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await DatabaseHelper.instance.database;
     runApp(MyApp());
   }
   ```

3. **Use repositories** in your code:
   ```dart
   import 'package:clc/database/repositories/item_repository.dart';
   
   final itemRepo = ItemRepository();
   final item = await itemRepo.getItemByBarcode('6221134009613');
   ```

## Key Features

✅ **Complete CRUD operations** for all tables  
✅ **Foreign key constraints** enabled  
✅ **Transaction support** for multi-table operations  
✅ **Parameterized queries** to prevent SQL injection  
✅ **Indexes** for performance optimization  
✅ **Error handling** with proper exception messages  
✅ **Type-safe models** with fromMap/toMap methods  
✅ **Sample data** for testing  

## Database Tables

1. **users** - User accounts and authentication
2. **items** - Product catalog with barcode support
3. **orders** - Customer orders with status tracking
4. **order_items** - Items within orders (many-to-many)
5. **invoices** - Digital invoices linked to orders

## Next Steps

1. Read `integration_guide.md` for detailed usage examples
2. Review `database_schema.sql` to understand the schema
3. Load `sample_data.sql` for testing (optional)
4. Start integrating database calls into your existing code

## Important Notes

- **No existing code was modified** - all files are new additions
- The database is **local-only** (no server required)
- Foreign keys are **enabled by default**
- All queries use **parameterized statements** for security
- The database file is stored in the app's documents directory

## Support

For detailed usage instructions, see `integration_guide.md`.

