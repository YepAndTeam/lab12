import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab12/main.dart';

void main() {
  testWidgets('Login feedback and cart synchronization across routes', (
    t,
  ) async {
    await t.pumpWidget(const MyApp());
    Future<void> signIn() async {
      await t.tap(find.text('Sign in'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
    }

    await signIn();
    expect(find.text('Incorrect email or password.'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'student@narxoz.kz');
    await t.enterText(find.byType(TextField).last, '123456');
    await signIn();
    expect(find.text('Catalog'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await t.tap(find.text('Add').first);
      await t.pump();
    }
    expect(find.text('2'), findsOneWidget);
    await t.tap(find.byTooltip('Open cart'));
    await t.pumpAndSettle();
    expect(find.text('1700 ₸'), findsOneWidget);
    await t.tap(find.byTooltip('Remove Grid notebook').first);
    await t.pump();
    expect(find.text('Cart (1)'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    await t.tap(find.byTooltip('Open cart'));
    await t.pumpAndSettle();
    await t.tap(find.text('Clear All'));
    await t.pump();
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('0 ₸'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });
}
