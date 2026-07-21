import 'package:flutter_test/flutter_test.dart';
import 'package:spazasure/models/store.dart';

void main() {
  final testJson = {
    'uid': 'abc123',
    'created_at': '2024-01-15T10:00:00.000',
    'business_name': 'Test Shop',
    'business_address': '123 Main St',
    'business_reg_no': 'REG001',
    'password': '',
    'business_email': 'shop@test.com',
    'business_phone_no': '0821234567',
    'owner_name': 'John Doe',
    'coordinates': '28.1234,-26.5678',
    'banner_url': 'https://example.com/banner.jpg',
  };

  group('Store.fromJson', () {
    test('parses all fields correctly', () {
      final store = Store.fromJson(testJson);

      expect(store.uid, 'abc123');
      expect(store.business_name, 'Test Shop');
      expect(store.business_email, 'shop@test.com');
      expect(store.coordinates, '28.1234,-26.5678');
      expect(store.bannerUrl, 'https://example.com/banner.jpg');
      expect(store.created_at, DateTime.parse('2024-01-15T10:00:00.000'));
    });

    test('falls back to empty string when fields are null', () {
      final store = Store.fromJson({
        'uid': null,
        'created_at': '2024-01-15T10:00:00.000',
        'business_name': null,
        'business_address': null,
        'business_reg_no': null,
        'password': null,
        'business_email': null,
        'business_phone_no': null,
        'owner_name': null,
        'coordinates': null,
        'banner_url': null,
      });

      expect(store.uid, '');
      expect(store.business_name, '');
      expect(store.bannerUrl, '');
      expect(store.coordinates, '');
    });

    test('trims whitespace from coordinates', () {
      final store = Store.fromJson({
        ...testJson,
        'coordinates': '  28.1234,-26.5678  ',
      });
      expect(store.coordinates, '28.1234,-26.5678');
    });
  });

  group('Store.toJson', () {
    test('round-trip fromJson â†’ toJson preserves all fields', () {
      final store = Store.fromJson(testJson);
      final json = store.toJson();

      expect(json['uid'], store.uid);
      expect(json['business_name'], store.business_name);
      expect(json['coordinates'], store.coordinates);
      expect(json['banner_url'], store.bannerUrl);
    });
  });

  group('Store.copyWith', () {
    test('updates only specified fields', () {
      final store = Store.fromJson(testJson);
      final updated = store.copyWith(business_name: 'New Name');

      expect(updated.business_name, 'New Name');
      expect(updated.uid, store.uid);
      expect(updated.coordinates, store.coordinates);
      expect(updated.bannerUrl, store.bannerUrl);
    });

    test('keeps original values when nothing is specified', () {
      final store = Store.fromJson(testJson);
      final copy = store.copyWith();

      expect(copy.business_name, store.business_name);
      expect(copy.owner_name, store.owner_name);
      expect(copy.bannerUrl, store.bannerUrl);
    });
  });
}
