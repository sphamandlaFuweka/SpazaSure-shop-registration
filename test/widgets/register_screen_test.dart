import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/auth/repository/auth_repo.dart';
import 'package:spazasure/auth/view/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// â”€â”€ Fake controller â€” extends AuthController, overrides every async method â”€â”€â”€â”€
class _FakeAuthController extends AuthController {
  _FakeAuthController(Ref ref)
      : super(authRepository: AuthRepository(), ref: ref);

  @override
  void authStore({
    required String fullName,
    required String email,
    required String cellNo,
    required String address,
    required String password,
    required BuildContext context,
  }) {}

  @override
  void signIn({required String email, required String password, required BuildContext context}) {}

  @override
  void signInWithGoogle({required BuildContext context}) {}

  @override
  Future<void> signOut() async {}
}

Widget _buildApp() => ProviderScope(
      overrides: [
        authControllerProvider.overrideWith((ref) => _FakeAuthController(ref)),
      ],
      child: const MaterialApp(home: SignUpPage()),
    );

Future<void> _tapRegister(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
  await tester.pump();
}

Future<void> _fill(WidgetTester tester, String hint, String value) async {
  await tester.enterText(find.widgetWithText(TextFormField, hint), value);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://placeholder.supabase.co',
      anonKey: 'placeholder-anon-key',
    );
  });

  group('Register screen â€” validation', () {
    testWidgets('shows errors when form is submitted empty', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _tapRegister(tester);

      expect(find.text('Full name is required'),  findsOneWidget);
      expect(find.text('Email is required'),       findsOneWidget);
      expect(find.text('Cell number is required'), findsOneWidget);
      expect(find.text('Address is required'),     findsOneWidget);
      expect(find.text('Password is required'),    findsOneWidget);
    });

    testWidgets('rejects invalid email format', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Full Name',     'Jabu Swartbooi');
      await _fill(tester, 'Email Address', 'not-an-email');
      await _fill(tester, 'Cell Number',   '0821234567');
      await _fill(tester, 'Address',       '123 Main St');
      await _fill(tester, 'Password',      'password123');
      await _tapRegister(tester);

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('rejects email missing domain', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Email Address', 'jabu@');
      await _tapRegister(tester);

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('rejects email with no @ symbol', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Email Address', 'jabugmail.com');
      await _tapRegister(tester);

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('rejects password shorter than 6 characters', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Password', '123');
      await _tapRegister(tester);

      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('rejects phone number with fewer than 10 digits', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Cell Number', '08212');
      await _tapRegister(tester);

      expect(find.text('Enter a valid phone number'), findsOneWidget);
    });

    testWidgets('rejects single-character full name', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Full Name', 'J');
      await _tapRegister(tester);

      expect(find.text('Name is too short'), findsOneWidget);
    });

    testWidgets('accepts valid form without showing errors', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Full Name',     'Jabu Swartbooi');
      await _fill(tester, 'Email Address', 'jabu@gmail.com');
      await _fill(tester, 'Cell Number',   '0821234567');
      await _fill(tester, 'Address',       '123 Main Street, Durban');
      await _fill(tester, 'Password',      'securepass123');
      await _tapRegister(tester);

      expect(find.text('Full name is required'),                    findsNothing);
      expect(find.text('Email is required'),                        findsNothing);
      expect(find.text('Enter a valid email address'),              findsNothing);
      expect(find.text('Password must be at least 6 characters'),  findsNothing);
      expect(find.text('Enter a valid phone number'),               findsNothing);
    });

    testWidgets('accepts SA phone number with +27 prefix', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _fill(tester, 'Full Name',   'Jabu');
      await _fill(tester, 'Cell Number', '+27821234567');
      await _tapRegister(tester);

      expect(find.text('Enter a valid phone number'), findsNothing);
    });
  });

  group('Register screen â€” layout', () {
    testWidgets('Register button is enabled by default', (tester) async {
      await tester.pumpWidget(_buildApp());

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Register'),
      );
      expect(button.onPressed, isNotNull);
    });

    testWidgets('shows all 5 input fields', (tester) async {
      await tester.pumpWidget(_buildApp());

      expect(find.widgetWithText(TextFormField, 'Full Name'),     findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Email Address'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Cell Number'),   findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Address'),       findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Password'),      findsOneWidget);
    });

    testWidgets('shows Sign in here link', (tester) async {
      await tester.pumpWidget(_buildApp());
      expect(find.text('Sign in here'), findsOneWidget);
    });
  });
}
