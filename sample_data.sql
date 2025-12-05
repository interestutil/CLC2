-- Sample Data for Shopping Application Database
-- This file contains sample data for testing the database functionality
-- Execute these statements after creating the schema

-- Enable foreign key constraints
PRAGMA foreign_keys = ON;

-- ============================================
-- ADMIN USER
-- ============================================
-- Only one admin user with email 'admin' and password 'admin1234'
INSERT INTO users (user_name, user_email, user_phone, user_password) VALUES
('Admin', 'admin', NULL, 'admin1234');

-- ============================================
-- SAMPLE ITEMS (Products)
-- ============================================
INSERT INTO items (item_name, item_price, item_barcode, item_description, item_category, stock_quantity) VALUES
('بى كوكونت شيكولاته بجوز الهند اكسترا كاكاو', 6.25, '6223007374118', 'شيكولاته بجوز الهند', 'شيكولاته', 50),
('الفان ترافل بار كريسبى', 5.00, '6223005611543', 'ترافل بار كريسبى', 'شيكولاته', 30),
('هيمتو بار شيكولاته', 6.00, '6624000443700', 'بار شيكولاته', 'شيكولاته', 40),
('مورو نوجا بالكراميل مغطاه بالشيكولاته', 12.00, '7622202205859', 'نوجا بالكراميل', 'شيكولاته', 25),
('جلاكسي فلوتس اصابع شيكولاته', 4.50, '6221134010657', 'اصابع شيكولاته', 'شيكولاته', 60),
('كورونا شيكولاتة ميلك قطعة واحدة', 15.50, '6221073011241', 'شيكولاتة ميلك', 'شيكولاته', 20),
('جلاكسي ميلك', 11.00, '6221134009613', 'جلاكسي ميلك', 'شيكولاته', 35),
('كادبوري شيكولاته سي دي ام وسط بندق', 9.25, '7622202032516', 'شيكولاته بندق', 'شيكولاته', 45),
('اولكر فينجر بسكويت سادة', 10.00, '6222024102407', 'بسكويت سادة', 'بسكويت', 70),
('فرسكا بلوك كابتشينو', 6.50, '6223000496312', 'بلوك كابتشينو', 'بسكويت', 55),
('اوريو الاصلى 3ق', 4.75, '7622202213205', 'اوريو الاصلى', 'بسكويت', 80),
('اوريو الاصلى 6ق', 8.75, '7622202213281', 'اوريو الاصلى', 'بسكويت', 50),
('تايجر سوبر فلفل حلو 20-30جم', 5.00, '6223000508572', 'شيبسي فلفل حلو', 'شيبسي', 100),
('تايجر سوبر شيبسي طماطم 20-30جم', 5.00, '6223000508602', 'شيبسي طماطم', 'شيبسي', 100),
('شيبسي كبير اللمة بطاطس بالشطة و الليمون 63-73جم', 9.50, '6221031490675', 'شيبسي كبير', 'شيبسي', 60),
('بيج شيبس بريميوم ملح و خل 45-55جم', 9.75, '6222035205814', 'شيبسي بريميوم', 'شيبسي', 45),
('كرانشي بطعم الفراخ 10ج 70-80جم', 9.50, '6221031003691', 'كرانشي فراخ', 'شيبسي', 40),
('بيك رولز ميكس جبنة وسط 5ج 25جم', 4.75, '6223000492369', 'بيك رولز جبنة', 'سناكس', 65),
('جاجوار كريشين تشيز بولز 45-55جم', 9.50, '6222035204848', 'تشيز بولز', 'سناكس', 50),
('جاجوار ستيكس تشيزبرجر 35-43جم', 5.00, '6222035204558', 'ستيكس تشيزبرجر', 'سناكس', 55);

-- ============================================
-- SAMPLE ORDERS
-- ============================================
-- No sample orders - orders will be created by the admin user through the app

-- ============================================
-- SAMPLE ORDER ITEMS
-- ============================================
-- No sample order items - will be created with orders through the app

-- ============================================
-- SAMPLE INVOICES
-- ============================================
-- No sample invoices - will be created with orders through the app

-- ============================================
-- VERIFICATION QUERIES
-- ============================================
-- Uncomment these to verify the data was inserted correctly

-- SELECT COUNT(*) as user_count FROM users;
-- SELECT COUNT(*) as item_count FROM items;
-- SELECT COUNT(*) as order_count FROM orders;
-- SELECT COUNT(*) as order_item_count FROM order_items;
-- SELECT COUNT(*) as invoice_count FROM invoices;

-- SELECT u.user_name, o.order_total, o.order_status 
-- FROM orders o 
-- JOIN users u ON o.user_id = u.user_id;

-- SELECT i.item_name, oi.quantity, oi.price_at_purchase 
-- FROM order_items oi 
-- JOIN items i ON oi.item_id = i.item_id 
-- WHERE oi.order_id = 1;

