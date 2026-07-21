import 'package:flutter_test/flutter_test.dart';
import 'package:spazasure/models/product.dart';

void main() {
  final testProduct = ProductModel(
    productID: 'prod1',
    productName: 'Full Cream Milk',
    productBrand: 'Clover',
    productSize: '2L',
    productExpiryDate: '2025-12-01',
    productPrice: 'R24.99',
    productImage: 'https://example.com/milk.jpg',
    productIngredients: 'Full cream milk, Vitamin D',
    productBarcode: '6001234567890',
    storeUID: 'store123',
    category: 'Dairy',
  );

  // â”€â”€ fromMap / toMap â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  group('ProductModel.fromMap / toMap', () {
    test('round-trip preserves all fields', () {
      final map = testProduct.toMap();
      final restored = ProductModel.fromMap(map);

      expect(restored.productID,          testProduct.productID);
      expect(restored.productName,        testProduct.productName);
      expect(restored.productBrand,       testProduct.productBrand);
      expect(restored.productSize,        testProduct.productSize);
      expect(restored.productExpiryDate,  testProduct.productExpiryDate);
      expect(restored.productPrice,       testProduct.productPrice);
      expect(restored.productImage,       testProduct.productImage);
      expect(restored.productIngredients, testProduct.productIngredients);
      expect(restored.productBarcode,     testProduct.productBarcode);
      expect(restored.storeUID,           testProduct.storeUID);
      expect(restored.category,           testProduct.category);
    });

    test('toMap uses snake_case keys for DB', () {
      final map = testProduct.toMap();

      expect(map.containsKey('product_id'),          isTrue);
      expect(map.containsKey('product_name'),         isTrue);
      expect(map.containsKey('product_brand'),        isTrue);
      expect(map.containsKey('product_barcode'),      isTrue);
      expect(map.containsKey('store_uid'),            isTrue);
      expect(map.containsKey('product_ingredients'),  isTrue);
    });

    test('fromMap falls back to empty string when fields are missing', () {
      final product = ProductModel.fromMap({});

      expect(product.productID,          '');
      expect(product.productName,        '');
      expect(product.productBrand,       '');
      expect(product.productBarcode,     '');
      expect(product.storeUID,           '');
      expect(product.category,           '');
    });

    test('fromMap reads snake_case DB keys correctly', () {
      final product = ProductModel.fromMap({
        'product_id':          'abc',
        'product_name':        'Bread',
        'product_brand':       'Albany',
        'product_size':        '700g',
        'product_expiry_date': '2025-06-01',
        'product_price':       'R15.99',
        'product_image':       'https://example.com/bread.jpg',
        'product_ingredients': 'Flour, Water',
        'product_barcode':     '9876543210',
        'store_uid':           'store99',
        'category':            'Bakery',
      });

      expect(product.productID,    'abc');
      expect(product.productName,  'Bread');
      expect(product.productBrand, 'Albany');
      expect(product.storeUID,     'store99');
      expect(product.category,     'Bakery');
    });
  });

  // â”€â”€ copyWith â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  group('ProductModel.copyWith', () {
    test('updates only specified fields', () {
      final updated = testProduct.copyWith(productName: 'Skim Milk', productPrice: 'R19.99');

      expect(updated.productName,  'Skim Milk');
      expect(updated.productPrice, 'R19.99');
      // unchanged
      expect(updated.productID,    testProduct.productID);
      expect(updated.productBrand, testProduct.productBrand);
      expect(updated.storeUID,     testProduct.storeUID);
    });

    test('keeps all original values when nothing is specified', () {
      final copy = testProduct.copyWith();

      expect(copy.productID,          testProduct.productID);
      expect(copy.productName,        testProduct.productName);
      expect(copy.productBarcode,     testProduct.productBarcode);
      expect(copy.productIngredients, testProduct.productIngredients);
    });
  });

  // â”€â”€ empty() â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  group('ProductModel.empty', () {
    test('creates a product with all empty fields', () {
      final empty = ProductModel.empty();

      expect(empty.productID,    '');
      expect(empty.productName,  '');
      expect(empty.productBrand, '');
      expect(empty.productBarcode, '');
      expect(empty.storeUID,     '');
      expect(empty.category,     '');
    });
  });

  // â”€â”€ toString â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  group('ProductModel.toString', () {
    test('contains all key fields', () {
      final str = testProduct.toString();

      expect(str, contains('Full Cream Milk'));
      expect(str, contains('Clover'));
      expect(str, contains('6001234567890'));
    });
  });
}
