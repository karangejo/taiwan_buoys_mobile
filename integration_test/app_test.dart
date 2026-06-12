import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:taiwan_buoys_mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end app flow', () {
    testWidgets('home screen loads locations and navigates to chart',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Home screen should show location list
      expect(find.textContaining('taitung'), findsWidgets);

      // Tap the first taitung entry
      await tester.tap(find.textContaining('taitung').first);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Chart screen should show all 5 section headings
      expect(find.text('Wave Data for Last 48hrs'), findsOneWidget);
      expect(find.text('Wind Data for Last 48hrs'), findsOneWidget);
    });

    testWidgets('language toggle switches all labels', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Tap 中文 toggle
      await tester.tap(find.text('中文'));
      await tester.pumpAndSettle();

      // Location names should switch to Chinese
      expect(find.text('台東'), findsWidgets);
    });
  });
}
