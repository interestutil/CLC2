import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import 'payment_page.dart';

/// Cart page showing all items in the shopping cart
class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final String transactionNumber;

  CartPage(this.cartItems, this.transactionNumber);

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  void _increaseQuantity(String barcode) {
    setState(() {
      CartItem item = widget.cartItems
          .firstWhere((item) => item.product.barcode == barcode);
      item.quantity++;
    });
  }

  void _decreaseQuantity(String barcode) {
    setState(() {
      CartItem item = widget.cartItems
          .firstWhere((item) => item.product.barcode == barcode);
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        widget.cartItems.remove(item);
      }
    });
  }

  void _removeItemFromCart(String barcode) {
    setState(() {
      widget.cartItems.removeWhere((item) => item.product.barcode == barcode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cart')),
      body: Stack(
        children: [
          widget.cartItems.isEmpty
              ? Center(child: Text('Your cart is empty'))
              : ListView.builder(
                  itemCount: widget.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = widget.cartItems[index];
                    return Card(
                      elevation: 4.0,
                      margin: EdgeInsets.all(8.0),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name,
                                style: TextStyle(fontSize: 18)),
                            SizedBox(height: 8),
                            Text(
                                'Price: ${item.product.price.toStringAsFixed(2)} EGP',
                                style: TextStyle(fontSize: 16)),
                            SizedBox(height: 8),
                            Text('Quantity: ${item.quantity}',
                                style: TextStyle(fontSize: 16)),
                            SizedBox(height: 8),
                            Text(
                                'Total: ${(item.product.price * item.quantity).toStringAsFixed(2)} EGP',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _increaseQuantity(item.product.barcode),
                                  icon: Icon(Icons.add),
                                  label: Text('Add (${item.product.price} EGP)'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    minimumSize: Size(80, 36),
                                  ),
                                ),
                                SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _decreaseQuantity(item.product.barcode),
                                  icon: Icon(Icons.remove),
                                  label: Text('Remove'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    minimumSize: Size(80, 36),
                                  ),
                                ),
                                SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: () =>
                                      _removeItemFromCart(item.product.barcode),
                                  icon: Icon(Icons.delete),
                                  label: Text('Delete'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    minimumSize: Size(80, 36),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          // Proceed to Payment button - only shown when cart is not empty
          if (widget.cartItems.isNotEmpty)
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentPage(
                            widget.cartItems, widget.transactionNumber),
                      ),
                    );
                  },
                  icon: Icon(Icons.payment),
                  label: Text('Proceed to Payment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding:
                        EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
          // Fine print text - always shown at bottom as background text
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '* Maximum number of products in the cart is 15',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

