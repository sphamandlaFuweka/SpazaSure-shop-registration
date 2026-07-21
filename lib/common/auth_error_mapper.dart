import 'package:supabase_flutter/supabase_flutter.dart';

/// Maps Supabase/network exceptions to user-friendly messages.
String friendlyAuthError(Object e) {
  if (e is AuthException) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials') ||
        msg.contains('invalid email or password')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please verify your email address before signing in.';
    }
    if (msg.contains('user already registered') ||
        msg.contains('already been registered') ||
        msg.contains('already registered')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('password should be at least') ||
        msg.contains('weak_password')) {
      return 'Password must be at least 6 characters.';
    }
    if (msg.contains('unable to validate email') ||
        msg.contains('invalid format') ||
        msg.contains('invalid email')) {
      return 'Please enter a valid email address.';
    }
    if (msg.contains('too many requests') || msg.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (msg.contains('network') || msg.contains('connection')) {
      return 'No internet connection. Please check your network.';
    }
    return e.message.isNotEmpty
        ? e.message[0].toUpperCase() + e.message.substring(1)
        : 'Authentication failed. Please try again.';
  }
  if (e is PostgrestException) {
    if (e.code == '23505') return 'This record already exists.';
    return 'Something went wrong saving your data. Please try again.';
  }
  final str = e.toString().toLowerCase();
  if (str.contains('socketexception') ||
      str.contains('network is unreachable') ||
      str.contains('failed host lookup')) {
    return 'No internet connection. Please check your network.';
  }
  return 'Something went wrong. Please try again.';
}
