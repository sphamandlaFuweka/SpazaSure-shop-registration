import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:spazasure/common/auth_error_mapper.dart';

void main() {
  group('friendlyAuthError', () {
    test('wrong credentials â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('Invalid login credentials'));
      expect(result, 'Incorrect email or password. Please try again.');
    });

    test('invalid_credentials variant â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('invalid_credentials'));
      expect(result, 'Incorrect email or password. Please try again.');
    });

    test('email not confirmed â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('Email not confirmed'));
      expect(result, 'Please verify your email address before signing in.');
    });

    test('user already registered â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('User already registered'));
      expect(result, 'An account with this email already exists.');
    });

    test('weak password â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('Password should be at least 6 characters'));
      expect(result, 'Password must be at least 6 characters.');
    });

    test('invalid email â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('Unable to validate email address'));
      expect(result, 'Please enter a valid email address.');
    });

    test('rate limit â†’ friendly message', () {
      final result = friendlyAuthError(
          AuthException('Too many requests'));
      expect(result, 'Too many attempts. Please wait a moment and try again.');
    });

    test('duplicate DB record â†’ friendly message', () {
      final result = friendlyAuthError(
          PostgrestException(message: 'duplicate', code: '23505'));
      expect(result, 'This record already exists.');
    });

    test('generic postgrest error â†’ friendly message', () {
      final result = friendlyAuthError(
          PostgrestException(message: 'something broke'));
      expect(result,
          'Something went wrong saving your data. Please try again.');
    });

    test('network error â†’ friendly message', () {
      final result = friendlyAuthError(
          Exception('SocketException: Failed host lookup'));
      expect(result, 'No internet connection. Please check your network.');
    });

    test('unknown error â†’ generic fallback', () {
      final result = friendlyAuthError(Exception('some unexpected error'));
      expect(result, 'Something went wrong. Please try again.');
    });
  });
}
