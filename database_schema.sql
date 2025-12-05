-- SQLite Database Schema for Shopping Application
-- This file contains the complete database schema definition
-- Foreign key constraints are enabled for referential integrity

-- Enable foreign key constraints
PRAGMA foreign_keys = ON;

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_name TEXT NOT NULL,
    user_email TEXT UNIQUE NOT NULL,
    user_phone TEXT,
    user_password TEXT NOT NULL,
    registration_date TEXT DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- ITEMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS items (
    item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_name TEXT NOT NULL,
    item_price REAL NOT NULL,
    item_barcode TEXT UNIQUE,
    item_description TEXT,
    item_image_url TEXT,
    item_category TEXT,
    stock_quantity INTEGER DEFAULT 0
);

-- ============================================
-- ORDERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    order_date TEXT DEFAULT CURRENT_TIMESTAMP,
    order_total REAL NOT NULL,
    order_status TEXT DEFAULT 'pending',
    payment_method TEXT,
    payment_status TEXT DEFAULT 'pending',
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================
-- ORDER_ITEMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    price_at_purchase REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE RESTRICT
);

-- ============================================
-- INVOICES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS invoices (
    invoice_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER UNIQUE NOT NULL,
    invoice_date TEXT DEFAULT CURRENT_TIMESTAMP,
    invoice_data TEXT,
    is_sent INTEGER DEFAULT 0,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================

-- Index on user_email for fast user lookups
CREATE INDEX IF NOT EXISTS idx_users_email ON users(user_email);

-- Index on item_barcode for fast product lookups
CREATE INDEX IF NOT EXISTS idx_items_barcode ON items(item_barcode);

-- Index on order_date for fast order queries
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(order_date);

-- Index on order_id in order_items for fast joins
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);

-- Index on item_id in order_items for fast joins
CREATE INDEX IF NOT EXISTS idx_order_items_item_id ON order_items(item_id);

-- Index on user_id in orders for fast user order queries
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);

-- ============================================
-- NOTES
-- ============================================
-- 
-- Foreign Key Constraints:
-- - users -> orders: CASCADE (deleting user deletes their orders)
-- - orders -> order_items: CASCADE (deleting order deletes its items)
-- - orders -> invoices: CASCADE (deleting order deletes its invoice)
-- - items -> order_items: RESTRICT (cannot delete item if referenced in orders)
--
-- Data Types:
-- - INTEGER: For IDs and numeric values
-- - REAL: For decimal prices
-- - TEXT: For strings and dates (SQLite doesn't have DATE type)
-- - CURRENT_TIMESTAMP: Default value for date fields
--
-- Constraints:
-- - PRIMARY KEY: Auto-incrementing IDs
-- - UNIQUE: Email, barcode, order_id (in invoices)
-- - NOT NULL: Required fields
-- - DEFAULT: Default values for optional fields

