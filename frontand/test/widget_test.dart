import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bakpaoku/services/language_service.dart';
import 'package:bakpaoku/l10n/app_strings.dart';
import 'package:bakpaoku/widgets/language_toggle.dart';

void main() {
  testWidgets('LanguageToggle switches between English and Indonesian', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await LanguageService().init();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: LanguageService(),
            builder: (context, _) => Column(
              children: [
                const LanguageToggle(),
                Text(S.t('get_started')),
              ],
            ),
          ),
        ),
      ),
    );

    // Default is English
    expect(find.text('Get Started'), findsOneWidget);

    // Tap ID chip to switch to Indonesian
    await tester.tap(find.text('ID'));
    await tester.pumpAndSettle();

    expect(find.text('Mulai sekarang'), findsOneWidget);

    // Tap EN chip to switch back to English
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
  });
}
