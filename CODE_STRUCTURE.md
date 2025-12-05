# Code Structure Documentation

This document describes the refactored code structure of the shopping application.

## Directory Structure

```
lib/
├── main.dart                    # Application entry point
├── app.dart                     # Main app widget
│
├── models/                      # Data models
│   ├── product_model.dart      # Product model (renamed from fillter)
│   └── cart_item_model.dart    # Cart item model
│
├── screens/                     # UI screens
│   ├── splash_screen.dart      # Splash/welcome screen
│   ├── login_screen.dart       # User login
│   ├── registration_screen.dart # User registration
│   ├── scan_page.dart          # Main shopping page
│   ├── search_page.dart        # Product search
│   ├── product_details_page.dart # Product details
│   ├── cart_page.dart          # Shopping cart
│   └── payment_page.dart       # Payment and invoice
│
├── database/                    # Database layer
│   ├── database_helper.dart     # SQLite connection manager
│   ├── database_initializer.dart # Sample data loader
│   ├── models/                  # Database models
│   │   ├── user_model.dart
│   │   ├── item_model.dart
│   │   ├── order_model.dart
│   │   └── invoice_model.dart
│   └── repositories/            # Data access layer
│       ├── user_repository.dart
│       ├── item_repository.dart
│       ├── order_repository.dart
│       └── invoice_repository.dart
│
├── data/                        # Static data
│   └── product_data.dart        # Product catalog data
│
└── utils/                       # Utilities
    └── extensions.dart          # Dart extensions
```

## Key Changes

### 1. Models Separation
- **Before**: `fillter` and `CartItem` were in `main.dart`
- **After**: 
  - `Product` model in `models/product_model.dart` (renamed from `fillter`)
  - `CartItem` model in `models/cart_item_model.dart`

### 2. Screens Organization
- **Before**: All screens mixed in `main.dart`
- **After**: Each screen in its own file in `screens/` directory:
  - `splash_screen.dart`
  - `login_screen.dart`
  - `registration_screen.dart`
  - `scan_page.dart`
  - `search_page.dart`
  - `product_details_page.dart`
  - `cart_page.dart`
  - `payment_page.dart`

### 3. Application Structure
- **Before**: `MyApp` widget in `main.dart`
- **After**: 
  - `main.dart` - Only contains entry point and initialization
  - `app.dart` - Contains `MyApp` widget

### 4. Utilities
- **Before**: Extension in `main.dart`
- **After**: `utils/extensions.dart` for all utility extensions

### 5. Data Management
- **Before**: Product list hardcoded in `ScanPage`
- **After**: `data/product_data.dart` for static product data

### 6. Database Initialization
- **New**: `database/database_initializer.dart` for loading sample data
- Database is initialized in `main()` before app starts
- Sample items are loaded automatically if database is empty

## Database Initialization Flow

1. **App Start** (`main.dart`):
   ```dart
   await DatabaseHelper.instance.database;  // Initialize database
   await DatabaseInitializer.initialize();  // Load sample data if needed
   ```

2. **Database Helper** (`database_helper.dart`):
   - Creates database file if it doesn't exist
   - Creates all tables with proper schema
   - Enables foreign key constraints
   - Creates indexes for performance

3. **Database Initializer** (`database_initializer.dart`):
   - Checks if items table is empty
   - Loads sample items if needed
   - Ensures database has initial data

## Import Guidelines

### Relative Imports
- Use relative imports within the same directory level
- Example: `import 'product_model.dart';`

### Absolute Imports
- Use absolute imports for cross-directory references
- Example: `import 'package:clc/models/product_model.dart';`

### Best Practices
- Keep imports organized and minimal
- Use `show` keyword to import only what's needed
- Group imports: dart, package, local

## Benefits of New Structure

1. **Maintainability**: Each file has a single responsibility
2. **Scalability**: Easy to add new screens, models, or features
3. **Testability**: Components can be tested in isolation
4. **Readability**: Clear separation of concerns
5. **Reusability**: Models and utilities can be reused easily

## Migration Notes

- Old `fillter` class is now `Product` class
- All screens now use proper imports
- Database initialization happens automatically
- Sample data loads on first run

## Next Steps

To further improve the structure:
1. Add state management (Provider, Riverpod, or Bloc)
2. Create services layer for business logic
3. Add dependency injection
4. Implement proper error handling
5. Add unit and widget tests

