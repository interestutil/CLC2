/*import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clc/main.dart';

void main() {
  testWidgets('Verify ScanPage UI elements', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // انتظر حتى يتم تحميل الواجهة بالكامل.
    await tester.pumpAndSettle();

    // تحقق من وجود زر "Scan Barcode".
    expect(find.text('Scan Barcode'), findsOneWidget);

    // تحقق من وجود زر "Search by Name".
    expect(find.text('Search by Name'), findsOneWidget);

    // تحقق من وجود زر "View Cart".
    expect(find.text('View Cart'), findsOneWidget);
  });

  testWidgets('Navigate to ProductDetailsPage', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp());

    // انتظر حتى يتم تحميل الواجهة بالكامل.
    await tester.pumpAndSettle();

    // اضغط على زر "Scan Barcode".
    await tester.tap(find.text('Scan Barcode'));
    await tester.pumpAndSettle();

    // تحقق من أن صفحة تفاصيل المنتج معروضة.
    expect(find.text('Product Details'), findsOneWidget);
  });
}
*/