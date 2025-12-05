import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../utils/extensions.dart';
import 'cart_page.dart';

/// Product details page showing product information
class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final List<CartItem> cartItems;
  final String transactionNumber;

  ProductDetailsPage(this.product, this.cartItems, this.transactionNumber);

  @override
  _ProductDetailsPageState createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  static const int maxCartItems = 15; // Maximum number of unique products in cart

  void _addItemToCart() {
    CartItem? existingItem = widget.cartItems.firstWhereOrNull(
      (item) => item.product.barcode == widget.product.barcode,
    );

    // Check if cart is full (only when adding a new product, not increasing quantity)
    if (existingItem == null && widget.cartItems.length >= maxCartItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cart is full! Maximum 15 products allowed.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      if (existingItem != null) {
        existingItem.quantity++;
      } else {
        widget.cartItems.add(CartItem(widget.product, 1));
      }
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Product added to cart'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Product Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Card(
              elevation: 4.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: <Widget>[
                    Text('Product Name: ${widget.product.name}',
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    Text('Barcode: ${widget.product.barcode}',
                        style: TextStyle(fontSize: 18)),
                    SizedBox(height: 8),
                    Text('Price: ${widget.product.price} EGP',
                        style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _addItemToCart,
              child: Text('Add to Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                // Pop ProductDetailsPage, then push CartPage
                // This ensures back button from CartPage goes to SearchPage or ScanPage
                Navigator.pop(context); // Remove ProductDetailsPage from stack
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CartPage(widget.cartItems, widget.transactionNumber),
                  ),
                );
              },
              child: Text('Go to Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                textStyle: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

