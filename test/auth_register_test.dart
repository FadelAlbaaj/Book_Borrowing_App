import 'package:book_borrowing_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
import 'package:book_borrowing_app/features/auth/screens/forgot_password_screen.dart';
import 'package:book_borrowing_app/features/auth/widgets/register_form.dart';

void main() {
  testWidgets('register route opens the registration form', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    final context = tester.element(find.byType(AuthScreen));
    Navigator.of(context).pushNamed(AuthScreen.registerRoute);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterForm), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('forgot password link opens the reset screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    final context = tester.element(find.byType(AuthScreen));
    Navigator.of(context).pushNamed(AuthScreen.loginRoute);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Enter the email you registered with'), findsOneWidget);
  });
}
