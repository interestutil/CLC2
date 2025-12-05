import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/cart_item_model.dart';

/// Payment page for processing orders and generating invoices
class PaymentPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final String transactionNumber;

  PaymentPage(this.cartItems, this.transactionNumber);

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  double get totalPrice {
    return widget.cartItems.fold(
        0, (total, item) => total + item.product.price * item.quantity);
  }

  Future<void> _generatePdf(BuildContext context) async {
    try {
      final pdf = pw.Document();

      // Load Arabic font
      final arabicFont =
          pw.Font.ttf(await rootBundle.load('assets/fonts/Cairo-Regular.ttf'));

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('فاتورة',
                      style: pw.TextStyle(fontSize: 24, font: arabicFont)),
                  pw.SizedBox(height: 20),
                  pw.Text('رقم العملية: ${widget.transactionNumber}',
                      style: pw.TextStyle(font: arabicFont)),
                  pw.SizedBox(height: 10),
                  pw.Text(
                      'إجمالي السعر: ${totalPrice.toStringAsFixed(2)} جنيه',
                      style: pw.TextStyle(font: arabicFont)),
                  pw.SizedBox(height: 20),
                  pw.Table.fromTextArray(
                    context: context,
                    headers: <String>['المنتج', 'الكمية', 'السعر'],
                    data: widget.cartItems.map((item) => [
                      item.product.name,
                      item.quantity.toString(),
                      '${(item.product.price * item.quantity).toStringAsFixed(2)}'
                    ]).toList(),
                    cellStyle: pw.TextStyle(font: arabicFont),
                    headerStyle: pw.TextStyle(
                        font: arabicFont, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final output = await getTemporaryDirectory();
      final file = File('${output.path}/invoice.pdf');
      await file.writeAsBytes(await pdf.save());

      await Printing.sharePdf(bytes: await pdf.save(), filename: 'invoice.pdf');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invoice generated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating invoice: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Payment')),
      body: Center(
        child: Card(
          elevation: 4.0,
          margin: EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ElevatedButton(
                  onPressed: () {},
                  child: Text('Total Price: ${totalPrice.toStringAsFixed(2)} EGP',
                      style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  child: Text(
                      'Transaction Number: ${widget.transactionNumber}',
                      style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _generatePdf(context),
                  child: Text('Download Invoice', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    textStyle: TextStyle(fontSize: 18),
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

