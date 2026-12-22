import 'package:book_borrowing_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:book_borrowing_app/features/auth/screens/auth_screen.dart';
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
}
