import 'package:flutter/material.dart';
import 'package:barcode_scan2/barcode_scan2.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../data/product_data.dart';
import '../utils/extensions.dart';
import '../utils/auth_helper.dart';
import 'product_details_page.dart';
import 'search_page.dart';
import 'cart_page.dart';
import 'login_screen.dart';

/// ScanPage - Main shopping page after login
class ScanPage extends StatefulWidget {
  final void Function(ThemeMode) onThemeChanged;
  final dynamic currentUser; // User model from database

  ScanPage({required this.onThemeChanged, this.currentUser});

  @override
  _ScanPageState createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final List<Product> products = ProductData.getProducts();
  final List<CartItem> cartItems = [];
  String transactionNumber = DateTime.now().millisecondsSinceEpoch.toString();

  Future<void> _scanBarcode(BuildContext context) async {
    try {
      var result = await BarcodeScanner.scan();

      if (result.type == ResultType.Cancelled) {
        print('Scan cancelled');
        return;
      }

      print('Scanned barcode: ${result.rawContent}');

      Product? scannedProduct = products.firstWhereOrNull(
        (product) => product.barcode == result.rawContent,
      );

      if (scannedProduct != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsPage(
              scannedProduct,
              cartItems,
              transactionNumber,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product not found')),
        );
      }
    } catch (e) {
      print('Error scanning barcode: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error scanning barcode')),
      );
    }
  }

  void _changeTheme() {
    ThemeMode newTheme = (Theme.of(context).brightness == Brightness.dark)
        ? ThemeMode.light
        : ThemeMode.dark;
    widget.onThemeChanged(newTheme);
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // Clear saved credentials
      await AuthHelper.clearLoginCredentials();
      
      // Navigate to login screen
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => LoginScreen(
              onThemeChanged: widget.onThemeChanged,
            ),
          ),
          (route) => false, // Remove all previous routes
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.logout),
          onPressed: _handleLogout,
          tooltip: 'Logout',
        ),
        title: Text('Scan Product'),
        actions: [
          if (widget.currentUser != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: Text(
                  widget.currentUser.userName ?? 'User',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          IconButton(
            icon: Icon(Icons.brightness_6),
            onPressed: _changeTheme,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton.icon(
              onPressed: () {
                _scanBarcode(context);
              },
              icon: Icon(Icons.camera_alt),
              label: Text('Scan Barcode'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SearchPage(
                      products: products,
                      cartItems: cartItems,
                      transactionNumber: transactionNumber,
                    ),
                  ),
                );
              },
              icon: Icon(Icons.search),
              label: Text('Search by Name'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(cartItems, transactionNumber),
              ),
            );
          },
          icon: Icon(Icons.shopping_cart),
          label: Text('View Cart'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
