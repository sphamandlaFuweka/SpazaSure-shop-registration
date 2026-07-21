import 'package:flutter_test/flutter_test.dart';
import 'package:spazasure/models/user.dart';

void main() {
  final testUser = UserModel(
    uid: 'user123',
    fullName: 'Jane Smith',
    email: 'jane@test.com',
    cellNo: '0831234567',
    address: '456 Oak Ave',
    //password: 'secret',
    displayPreference: 'name',
    avatarUrl: 'https://example.com/avatar.jpg',
  );

  group('UserModel.displayName', () {
    test('returns fullName when preference is name', () {
      expect(testUser.displayName, 'Jane Smith');
    });

    test('returns email when preference is email', () {
      final user = testUser.copyWith(displayPreference: 'email');
      expect(user.displayName, 'jane@test.com');
    });

    test('returns Anonymous when preference is anonymous', () {
      final user = testUser.copyWith(displayPreference: 'anonymous');
      expect(user.displayName, 'Anonymous');
    });

    test('falls back to email when fullName is empty and preference is name', () {
      final user = testUser.copyWith(fullName: '');
      expect(user.displayName, 'jane@test.com');
    });
  });

  group('UserModel.fromMap / toMap', () {
    test('round-trip preserves all fields', () {
      final map = testUser.toMap();
      final restored = UserModel.fromMap(map);

      expect(restored.fullName, testUser.fullName);
      expect(restored.email, testUser.email);
      expect(restored.uid, testUser.uid);
      expect(restored.displayPreference, testUser.displayPreference);
      expect(restored.avatarUrl, testUser.avatarUrl);
    });

    test('fromMap falls back to defaults when fields are missing', () {
      final user = UserModel.fromMap({});

      expect(user.fullName, '');
      expect(user.email, '');
      expect(user.displayPreference, 'name');
      expect(user.avatarUrl, '');
    });
  });

  group('UserModel.copyWith', () {
    test('updates only specified fields', () {
      final updated = testUser.copyWith(fullName: 'Updated Name');

      expect(updated.fullName, 'Updated Name');
      expect(updated.email, testUser.email);
      expect(updated.uid, testUser.uid);
    });
  });
}
