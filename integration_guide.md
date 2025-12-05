# SQLite Database Integration Guide

This guide explains how to integrate and use the SQLite database layer in your Flutter shopping application.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Installation](#installation)
3. [Database Structure](#database-structure)
4. [Usage Examples](#usage-examples)
5. [Repository Classes](#repository-classes)
6. [Best Practices](#best-practices)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

Before using the database layer, ensure you have:

- Flutter SDK installed
- `sqflite` package (will be added to `pubspec.yaml`)
- `path` package (usually included with Flutter)
- `path_provider` package (already in your project)

## Installation

### Step 1: Add Dependencies

Add the following dependency to your `pubspec.yaml` file:

```yaml
dependencies:
  sqflite: ^2.3.0
  path: ^1.8.3
```

Then run:
```bash
flutter pub get
```

### Step 2: Initialize Database

The database is automatically initialized when you first access it. However, you may want to initialize it explicitly in your app startup:

```dart
import 'package:clc/database/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await DatabaseHelper.instance.database;
  
  runApp(MyApp());
}
```

## Database Structure

The database consists of 5 main tables:

1. **users** - User accounts
2. **items** - Product catalog
3. **orders** - Customer orders
4. **order_items** - Items within orders
5. **invoices** - Digital invoices

All tables have foreign key relationships with CASCADE or RESTRICT delete behaviors.

## Usage Examples

### User Operations

```dart
import 'package:clc/database/repositories/user_repository.dart';
import 'package:clc/database/models/user_model.dart';

final userRepo = UserRepository();

// Create a new user
final newUser = User(
  userName: 'Ahmed Mohamed',
  userEmail: 'ahmed@example.com',
  userPhone: '+201234567890',
  userPassword: 'secure_password',
);

final userId = await userRepo.insertUser(newUser);
print('User created with ID: $userId');

// Get user by email
final user = await userRepo.getUserByEmail('ahmed@example.com');
if (user != null) {
  print('Found user: ${user.userName}');
}

// Authenticate user
final authenticatedUser = await userRepo.authenticateUser(
  'ahmed@example.com',
  'secure_password',
);
if (authenticatedUser != null) {
  print('Login successful!');
}
```

### Item Operations

```dart
import 'package:clc/database/repositories/item_repository.dart';
import 'package:clc/database/models/item_model.dart';

final itemRepo = ItemRepository();

// Create a new item
final newItem = Item(
  itemName: 'جلاكسي ميلك',
  itemPrice: 11.00,
  itemBarcode: '6221134009613',
  itemDescription: 'جلاكسي ميلك',
  itemCategory: 'شيكولاته',
  stockQuantity: 50,
);

final itemId = await itemRepo.insertItem(newItem);

// Get item by barcode (useful for barcode scanning)
final item = await itemRepo.getItemByBarcode('6221134009613');
if (item != null) {
  print('Found item: ${item.itemName}, Price: ${item.itemPrice}');
}

// Search items by name
final searchResults = await itemRepo.searchItemsByName('جلاكسي');
for (var item in searchResults) {
  print('${item.itemName} - ${item.itemPrice}');
}

// Update stock quantity
await itemRepo.decreaseStockQuantity(itemId, 5);
```

### Order Operations

```dart
import 'package:clc/database/repositories/order_repository.dart';
import 'package:clc/database/models/order_model.dart';

final orderRepo = OrderRepository();

// Create order with items (transaction)
final orderWithItems = await orderRepo.createOrderWithItems(
  userId: 1,
  items: [
    OrderItem(
      orderId: 0, // Will be set automatically
      itemId: 1,
      quantity: 2,
      priceAtPurchase: 6.25,
    ),
    OrderItem(
      orderId: 0,
      itemId: 3,
      quantity: 1,
      priceAtPurchase: 6.00,
    ),
  ],
  paymentMethod: 'cash',
  orderStatus: 'pending',
  paymentStatus: 'pending',
);

print('Order created: ${orderWithItems.order.orderId}');
print('Total: ${orderWithItems.order.orderTotal}');

// Get user's orders
final userOrders = await orderRepo.getOrdersByUserId(1);
for (var order in userOrders) {
  print('Order ${order.orderId}: ${order.orderTotal} - ${order.orderStatus}');
}

// Get order with all items
final orderDetails = await orderRepo.getOrderWithItems(1);
if (orderDetails != null) {
  print('Order has ${orderDetails.items.length} items');
  for (var item in orderDetails.items) {
    print('Item ${item.itemId}: Quantity ${item.quantity}');
  }
}

// Get order items with item details (joined query)
final itemsWithDetails = await orderRepo.getOrderItemsWithDetails(1);
for (var item in itemsWithDetails) {
  print('${item['item_name']}: ${item['quantity']} x ${item['price_at_purchase']}');
}
```

### Invoice Operations

```dart
import 'package:clc/database/repositories/invoice_repository.dart';
import 'package:clc/database/models/invoice_model.dart';

final invoiceRepo = InvoiceRepository();

// Create invoice from order
final invoice = await invoiceRepo.createInvoiceFromOrder(
  1,
  '{"invoice_number": "INV-001", "items": 3, "total": 25.50}',
);

print('Invoice created: ${invoice.invoiceId}');

// Get invoice by order ID
final invoiceForOrder = await invoiceRepo.getInvoiceByOrderId(1);
if (invoiceForOrder != null) {
  print('Invoice found: ${invoiceForOrder.invoiceId}');
}

// Mark invoice as sent
await invoiceRepo.markInvoiceAsSent(invoice.invoiceId!);

// Get unsent invoices
final unsentInvoices = await invoiceRepo.getUnsentInvoices();
print('Unsent invoices: ${unsentInvoices.length}');

// Get invoice with order details
final invoiceDetails = await invoiceRepo.getInvoiceWithOrderDetails(1);
if (invoiceDetails != null) {
  print('Order total: ${invoiceDetails['order_total']}');
}
```

## Repository Classes

### UserRepository

- `insertUser(User)` - Create new user
- `getUserById(int)` - Get user by ID
- `getUserByEmail(String)` - Get user by email
- `getAllUsers()` - Get all users
- `updateUser(User)` - Update user
- `deleteUser(int)` - Delete user
- `authenticateUser(String, String)` - Authenticate user
- `emailExists(String)` - Check if email exists
- `searchUsersByName(String)` - Search users by name

### ItemRepository

- `insertItem(Item)` - Create new item
- `getItemById(int)` - Get item by ID
- `getItemByBarcode(String)` - Get item by barcode
- `getAllItems()` - Get all items
- `getItemsByCategory(String)` - Get items by category
- `searchItemsByName(String)` - Search items by name
- `updateItem(Item)` - Update item
- `deleteItem(int)` - Delete item
- `updateStockQuantity(int, int)` - Update stock
- `decreaseStockQuantity(int, int)` - Decrease stock
- `increaseStockQuantity(int, int)` - Increase stock
- `getItemsWithLowStock(int)` - Get low stock items
- `barcodeExists(String)` - Check if barcode exists
- `insertItems(List<Item>)` - Bulk insert items

### OrderRepository

- `insertOrder(Order)` - Create new order
- `getOrderById(int)` - Get order by ID
- `getAllOrders()` - Get all orders
- `getOrdersByUserId(int)` - Get user's orders
- `getOrdersByStatus(String)` - Get orders by status
- `updateOrder(Order)` - Update order
- `deleteOrder(int)` - Delete order
- `createOrderWithItems(...)` - Create order with items (transaction)
- `getOrderWithItems(int)` - Get order with items
- `getUserOrdersWithItems(int)` - Get user orders with items
- `getOrderItemsWithDetails(int)` - Get order items with item details
- `getTotalSales()` - Get total sales amount
- `getOrdersInDateRange(String, String)` - Get orders in date range

### InvoiceRepository

- `insertInvoice(Invoice)` - Create new invoice
- `getInvoiceById(int)` - Get invoice by ID
- `getInvoiceByOrderId(int)` - Get invoice by order ID
- `getAllInvoices()` - Get all invoices
- `getUnsentInvoices()` - Get unsent invoices
- `getSentInvoices()` - Get sent invoices
- `updateInvoice(Invoice)` - Update invoice
- `deleteInvoice(int)` - Delete invoice
- `markInvoiceAsSent(int)` - Mark as sent
- `markInvoiceAsUnsent(int)` - Mark as unsent
- `getInvoiceWithOrderDetails(int)` - Get invoice with order details
- `getInvoicesByUserId(int)` - Get user's invoices
- `orderHasInvoice(int)` - Check if order has invoice
- `createInvoiceFromOrder(int, String)` - Create invoice from order

## Best Practices

### 1. Use Transactions for Multi-Table Operations

Always use transactions when performing operations that involve multiple tables:

```dart
await DatabaseHelper.instance.transaction((txn) async {
  // Multiple database operations
  await txn.insert('orders', orderData);
  await txn.insert('order_items', itemData);
  // If any operation fails, all are rolled back
});
```

### 2. Handle Errors Properly

Always wrap database operations in try-catch blocks:

```dart
try {
  final userId = await userRepo.insertUser(user);
} catch (e) {
  print('Error creating user: $e');
  // Handle error appropriately
}
```

### 3. Use Parameterized Queries

All repository methods use parameterized queries to prevent SQL injection. Never concatenate user input directly into SQL queries.

### 4. Close Database When Done

While the database connection is managed automatically, you can explicitly close it:

```dart
await DatabaseHelper.instance.close();
```

### 5. Use Indexes for Performance

The database includes indexes on:
- `user_email` - Fast user lookups
- `item_barcode` - Fast product lookups
- `order_date` - Fast order queries
- `order_id` and `item_id` in `order_items` - Fast joins

### 6. Foreign Key Constraints

Foreign key constraints are enabled. Be aware of:
- **CASCADE**: Deleting a user deletes their orders
- **RESTRICT**: Cannot delete an item if it's referenced in orders

## Integration with Existing Code

### Example: Replace Hardcoded Products

Instead of using the hardcoded `products` list in `main.dart`, you can load from the database:

```dart
// In ScanPage initState or similar
final itemRepo = ItemRepository();
final allItems = await itemRepo.getAllItems();

// Convert to fillter objects if needed
final products = allItems.map((item) => 
  fillter(
    item.itemName,
    item.itemBarcode ?? '',
    item.itemPrice,
  )
).toList();
```

### Example: Save Orders to Database

When a user completes a purchase, save it to the database:

```dart
// In PaymentPage or similar
final orderRepo = OrderRepository();

// Convert cart items to OrderItems
final orderItems = cartItems.map((cartItem) {
  // First, get item from database by barcode
  final item = await itemRepo.getItemByBarcode(cartItem.product.barcode);
  if (item == null) throw Exception('Item not found');
  
  return OrderItem(
    orderId: 0, // Will be set automatically
    itemId: item.itemId!,
    quantity: cartItem.quantity,
    priceAtPurchase: cartItem.product.price,
  );
}).toList();

// Create order with items
final orderWithItems = await orderRepo.createOrderWithItems(
  userId: currentUserId, // Get from user session
  items: orderItems,
  paymentMethod: 'cash',
  orderStatus: 'completed',
  paymentStatus: 'paid',
);

// Create invoice
final invoiceRepo = InvoiceRepository();
final invoiceData = jsonEncode({
  'invoice_number': 'INV-${orderWithItems.order.orderId}',
  'items': orderItems.length,
  'total': orderWithItems.order.orderTotal,
});
await invoiceRepo.createInvoiceFromOrder(
  orderWithItems.order.orderId!,
  invoiceData,
);
```

## Troubleshooting

### Database Not Found

If you get errors about the database not being found:
1. Ensure `path_provider` is properly configured
2. Check that database initialization happens before use
3. Verify file permissions on the device

### Foreign Key Constraint Errors

If you get foreign key constraint errors:
- Ensure the referenced record exists before creating the foreign key
- Check that foreign keys are enabled: `PRAGMA foreign_keys = ON`
- Verify the data types match between tables

### Performance Issues

If queries are slow:
- Ensure indexes are created (they are created automatically)
- Use `getOrderItemsWithDetails()` for joined queries instead of multiple queries
- Consider pagination for large result sets

### Migration Issues

If you need to modify the schema:
- Update the `_onCreate` method in `database_helper.dart`
- Increment `_databaseVersion`
- Implement proper migration logic in `_onUpgrade`

## Sample Data

Sample data is provided in `sample_data.sql`. You can load it manually or create a migration script to populate initial data.

## Support

For issues or questions:
1. Check the error messages - they often provide helpful information
2. Verify foreign key constraints are enabled
3. Ensure all required fields are provided
4. Check that referenced records exist before creating foreign keys

---

**Note**: This database layer is designed to work alongside your existing code without modifications. You can gradually migrate functionality to use the database as needed.

