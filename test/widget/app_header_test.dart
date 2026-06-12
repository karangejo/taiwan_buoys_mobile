import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taiwan_buoys_mobile/providers/locale_provider.dart';
import 'package:taiwan_buoys_mobile/widgets/app_header.dart';

Widget buildHeader({String locale = 'en'}) {
  return ChangeNotifierProvider(
    create: (_) => LocaleProvider(locale),
    child: const MaterialApp(
      home: Scaffold(body: AppHeader()),
    ),
  );
}

void main() {
  group('AppHeader', () {
    testWidgets('shows English and Chinese toggle buttons', (tester) async {
      await tester.pumpWidget(buildHeader());

      expect(find.text('English'), findsOneWidget);
      expect(find.text('中文'), findsOneWidget);
    });

    testWidgets('tapping 中文 switches locale to zh-TW', (tester) async {
      late LocaleProvider captured;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) {
            captured = LocaleProvider('en');
            return captured;
          },
          child: const MaterialApp(
            home: Scaffold(body: AppHeader()),
          ),
        ),
      );

      await tester.tap(find.text('中文'));
      await tester.pump();

      expect(captured.locale, 'zh-TW');
    });

    testWidgets('tapping English switches locale to en', (tester) async {
      late LocaleProvider captured;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) {
            captured = LocaleProvider('zh-TW');
            return captured;
          },
          child: const MaterialApp(
            home: Scaffold(body: AppHeader()),
          ),
        ),
      );

      await tester.tap(find.text('English'));
      await tester.pump();

      expect(captured.locale, 'en');
    });

    testWidgets('shows subtitle when provided', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => LocaleProvider('en'),
          child: const MaterialApp(
            home: Scaffold(body: AppHeader(subtitle: 'Taitung')),
          ),
        ),
      );

      expect(find.text('Taitung'), findsOneWidget);
    });
  });
}
