import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:minto/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Onboarding → signup → enter app', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    if (find.text('Track daily habits').evaluate().isNotEmpty) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
    }

    if (find.text('Welcome back').evaluate().isNotEmpty) {
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      await tester.enterText(find.bySemanticsLabel('Email'), 'test@example.com');
      await tester.enterText(find.bySemanticsLabel('Password'), 'password');
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    expect(find.text('Minto'), findsWidgets);
  });
}

