import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:spazasure/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Sign in flow', () {
    testWidgets('shows error on wrong credentials', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // Type wrong email
      await tester.enterText(find.byType(TextField).first, 'wrong@email.com');
      await tester.enterText(find.byType(TextField).last, 'wrongpassword');

      // Tap sign in button
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 4));

      // Expect a friendly error snackbar â€” NOT a raw Supabase message
      expect(find.textContaining('Incorrect email or password'), findsOneWidget);
    });

    testWidgets('navigates to home on correct credentials', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 4));

      await tester.enterText(
          find.byType(TextField).first, 'test@authentic8.com');
      await tester.enterText(find.byType(TextField).last, 'TestPass123');

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 6));

      // Home screen has the map â€” check for a known home screen widget
      expect(find.text('Scan Barcode'), findsOneWidget);
    });
  });
}
