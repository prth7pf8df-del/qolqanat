import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qolqanat/app.dart';
import 'package:qolqanat/core/storage/preferences.dart';

Future<void> _pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  FlutterSecureStorage.setMockInitialValues({});
  final instance = await SharedPreferences.getInstance();
  // A typical phone screen (Pixel 7: 412 x 915 dp).
  tester.view.physicalSize = const Size(1236, 2745);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(instance)],
      child: const QolqanatApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('first launch opens language and city choice', (tester) async {
    await _pumpApp(tester, {'app_locale': 'ru'});
    expect(find.text('Ваш город'.toUpperCase()), findsOneWidget);
    expect(find.text('Кызылорда'), findsOneWidget);
    expect(find.text('Алматы'), findsOneWidget);
    expect(find.text('Астана'), findsOneWidget);

    // Switching the language updates the screen in place.
    await tester.tap(find.text('Қазақша'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Қызылорда'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Choose a city'), findsOneWidget);
    final start = find.widgetWithText(FilledButton, 'Choose a city');
    expect(tester.widget<FilledButton>(start).onPressed, isNull);

    await tester.tap(find.text('Almaty'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('a returning guest browses without signing in', (tester) async {
    await _pumpApp(tester, {
      'app_locale': 'en',
      'onboarding_done': true,
      'loc_city': 'astana',
    });
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Astana'), findsWidgets);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Orders'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sign in to see your orders'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("You're browsing as a guest"), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
