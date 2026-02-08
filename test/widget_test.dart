import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:zambia_horse_companion/app.dart';
import 'package:zambia_horse_companion/core/l10n/locale_provider.dart';

void main() {
  testWidgets('App launches and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: const ZambiaHorseCompanionApp(),
      ),
    );

    // Wait for app to settle
    await tester.pumpAndSettle();

    // Verify app title is shown
    expect(find.text('Zambia Horse Companion'), findsOneWidget);

    // Verify Tests button is shown
    expect(find.text('Tests'), findsOneWidget);
  });

  testWidgets('Language selector is visible', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: const ZambiaHorseCompanionApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify language code is shown (EN by default)
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('Tests card navigates to category screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: const ZambiaHorseCompanionApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Tap on Tests card
    await tester.tap(find.text('Tests'));
    await tester.pumpAndSettle();

    // Verify navigation to category screen
    expect(find.text('Dressage'), findsOneWidget);
    expect(find.text('Eventing'), findsOneWidget);
  });
}
