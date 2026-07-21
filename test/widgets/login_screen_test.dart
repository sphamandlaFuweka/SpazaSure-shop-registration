import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/auth/repository/auth_repo.dart';
import 'package:spazasure/auth/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// â”€â”€ Fake â€” idle (not loading) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _FakeAuthController extends AuthController {
  _FakeAuthController(Ref ref)
      : super(authRepository: AuthRepository(), ref: ref);

  @override
  void signIn({required String email, required String password, required BuildContext context}) {}

  @override
  void signInWithGoogle({required BuildContext context}) {}

  @override
  Future<void> signOut() async {}
}

// â”€â”€ Fake â€” simulates mid-request (isLoading = true) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _LoadingAuthController extends AuthController {
  _LoadingAuthController(Ref ref)
      : super(authRepository: AuthRepository(), ref: ref) {
    state = true;
  }

  @override
  void signIn({required String email, required String password, required BuildContext context}) {}
}

Widget _buildApp({bool loading = false}) => ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          (ref) => loading ? _LoadingAuthController(ref) : _FakeAuthController(ref),
        ),
      ],
      child: const MaterialApp(home: LoginPage()),
    );

Future<void> _tapSignIn(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
  await tester.pump();
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    try {
      await Supabase.initialize(
        url: 'https://placeholder.supabase.co',
        anonKey: 'placeholder-anon-key',
      );
    } catch (_) {}
  });

  group('Login screen â€” layout', () {
    testWidgets('renders email and password fields', (tester) async {
      await tester.pumpWidget(_buildApp());

      expect(find.widgetWithText(TextField, 'Email address'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Password'),      findsOneWidget);
    });

    testWidgets('renders Sign In button', (tester) async {
      await tester.pumpWidget(_buildApp());
      expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);
    });

    testWidgets('renders Forgot password link', (tester) async {
      await tester.pumpWidget(_buildApp());
      expect(find.text('Forgot password?'), findsOneWidget);
    });

    testWidgets('renders Remember me checkbox', (tester) async {
      await tester.pumpWidget(_buildApp());
      expect(find.byType(Checkbox), findsOneWidget);
    });
  });

  group('Login screen â€” empty field validation', () {
    testWidgets('shows snackbar when both fields are empty', (tester) async {
      await tester.pumpWidget(_buildApp());
      await _tapSignIn(tester);

      expect(find.text('Please enter email and password'), findsOneWidget);
    });

    testWidgets('shows snackbar when only email is filled', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.enterText(
          find.widgetWithText(TextField, 'Email address'), 'jabu@gmail.com');
      await _tapSignIn(tester);

      expect(find.text('Please enter email and password'), findsOneWidget);
    });

    testWidgets('shows snackbar when only password is filled', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'secret123');
      await _tapSignIn(tester);

      expect(find.text('Please enter email and password'), findsOneWidget);
    });

    testWidgets('no snackbar when both fields are filled', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.enterText(
          find.widgetWithText(TextField, 'Email address'), 'jabu@gmail.com');
      await tester.enterText(
          find.widgetWithText(TextField, 'Password'), 'password123');
      await _tapSignIn(tester);

      expect(find.text('Please enter email and password'), findsNothing);
    });
  });

  group('Login screen â€” loading state', () {
    testWidgets('button is disabled and shows spinner while loading',
        (tester) async {
      await tester.pumpWidget(_buildApp(loading: true));

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Sign In'), findsNothing);
    });

    testWidgets('button is enabled and shows text when not loading',
        (tester) async {
      await tester.pumpWidget(_buildApp());

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNotNull);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('Login screen â€” password visibility toggle', () {
    testWidgets('password is obscured by default', (tester) async {
      await tester.pumpWidget(_buildApp());

      final field = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Password'),
      );
      expect(field.obscureText, isTrue);
    });

    testWidgets('tapping visibility icon reveals password', (tester) async {
      await tester.pumpWidget(_buildApp());

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      final field = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Password'),
      );
      expect(field.obscureText, isFalse);
    });
  });
}
