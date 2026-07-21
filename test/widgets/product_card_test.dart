import 'package:spazasure/home/view/addProduct/widgets/productCard.dart';
import 'package:spazasure/models/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

Widget _wrap(Widget child) => ProviderScope(
      child: MaterialApp(home: Scaffold(body: child)),
    );

// Must be called inside a testWidgets body â€” by then testWidgets has already
// installed its own FlutterError.onError, so we can safely override it and
// restore it via addTearDown.
void _suppressNetworkImageErrors() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is NetworkImageLoadException) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

final _product = ProductModel(
  productID: 'p1',
  productName: 'Milk 2L',
  productBrand: 'Clover',
  productSize: '2 Litres',
  productExpiryDate: '2025-12-01',
  productPrice: 'R24.99',
  productImage: 'https://example.com/milk.jpg',
  productIngredients: 'Full cream milk',
  productBarcode: '6001234567890',
  storeUID: 'store1',
  category: 'Dairy',
);

void main() {

  group('ProductCard', () {
    testWidgets('renders product name', (tester) async {
      _suppressNetworkImageErrors();
      await tester.pumpWidget(_wrap(ProductCard(e: _product)));
      expect(find.text('Milk 2L'), findsOneWidget);
    });

    testWidgets('renders product size', (tester) async {
      _suppressNetworkImageErrors();
      await tester.pumpWidget(_wrap(ProductCard(e: _product)));
      expect(find.text('2 Litres'), findsOneWidget);
    });

    testWidgets('renders product price', (tester) async {
      _suppressNetworkImageErrors();
      await tester.pumpWidget(_wrap(ProductCard(e: _product)));
      expect(find.text('R24.99'), findsOneWidget);
    });

    testWidgets('renders different product data correctly', (tester) async {
      _suppressNetworkImageErrors();
      final other = _product.copyWith(
        productName: 'Bread',
        productSize: '700g',
        productPrice: 'R16.50',
      );

      await tester.pumpWidget(_wrap(ProductCard(e: other)));

      expect(find.text('Bread'), findsOneWidget);
      expect(find.text('700g'), findsOneWidget);
      expect(find.text('R16.50'), findsOneWidget);
      // Old product data should not appear
      expect(find.text('Milk 2L'), findsNothing);
    });
  });
}
