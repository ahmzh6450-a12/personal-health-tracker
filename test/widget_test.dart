// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:personal_health_tracker/main.dart';
import 'package:personal_health_tracker/screens/home_screen.dart';

void main() {
  testWidgets('shows the sign-in screen', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Continue with Facebook'), findsNothing);
  });

  testWidgets('opens the registration screen from sign-in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp());

    final signUpLink = find.textContaining('Sign Up', findRichText: true);
    await tester.ensureVisible(signUpLink);
    await tester.tap(signUpLink);
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('opens the password reset screen from sign-in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp());

    final resetLink = find.text('Forgot Password?');
    await tester.ensureVisible(resetLink);
    await tester.tap(resetLink);
    await tester.pumpAndSettle();

    expect(find.text('Reset Your Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
  });

  testWidgets('opens merged health goals from the home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: HomeScreen()));

    final goalsCard = find.text('الأهداف الصحية');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(goalsCard);
    await tester.pumpAndSettle();

    expect(
        find.text('أهداف مقترحة قابلة للتعديل حسب احتياجك.'), findsOneWidget);
    expect(find.text('10,000 خطوة يوميًا'), findsOneWidget);
  });
}
