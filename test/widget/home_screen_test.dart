import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taiwan_buoys_mobile/providers/locale_provider.dart';
import 'package:taiwan_buoys_mobile/screens/home_screen.dart';
import '../helpers/fake_api_service.dart';

Widget buildTestApp({String locale = 'en'}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
      Provider(create: (_) => fakeApiService()),
    ],
    child: const MaterialApp(home: HomeScreen()),
  );
}

void main() {
  group('HomeScreen', () {
    testWidgets('shows location names after loading (EN)', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('taitung'), findsOneWidget);
    });

    testWidgets('shows Chinese location names when locale is zh-TW', (tester) async {
      await tester.pumpWidget(buildTestApp(locale: 'zh-TW'));
      await tester.pumpAndSettle();

      expect(find.text('台東'), findsOneWidget);
      expect(find.text('taitung'), findsNothing);
    });

    testWidgets('shows multiple location tiles (list loaded)', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // ListView.builder only renders visible tiles; just verify the list has loaded
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('tapping a location navigates to chart screen', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('taitung'));
      await tester.pumpAndSettle();

      expect(find.text('Wave Data for Last 48hrs'), findsOneWidget);
    });
  });
}
