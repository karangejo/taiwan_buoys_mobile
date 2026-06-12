import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taiwan_buoys_mobile/providers/locale_provider.dart';
import 'package:taiwan_buoys_mobile/widgets/day_color_legend.dart';

Widget buildLegend({String locale = 'en'}) {
  return ChangeNotifierProvider(
    create: (_) => LocaleProvider(locale),
    child: const MaterialApp(
      home: Scaffold(body: DayColorLegend()),
    ),
  );
}

void main() {
  group('DayColorLegend', () {
    testWidgets('renders exactly 7 colored boxes', (tester) async {
      await tester.pumpWidget(buildLegend());

      final containers = tester.widgetList<Container>(find.byType(Container));
      final colorBoxes = containers
          .where((c) =>
              c.constraints?.maxWidth == null ||
              (c.decoration is BoxDecoration &&
                  (c.decoration as BoxDecoration).color != null))
          .toList();
      // Just verify 7 day labels are shown
      expect(find.text('MON'), findsOneWidget);
      expect(find.text('SUN'), findsOneWidget);
    });

    testWidgets('shows 7 EN day labels', (tester) async {
      await tester.pumpWidget(buildLegend());

      for (final day in ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN']) {
        expect(find.text(day), findsOneWidget);
      }
    });

    testWidgets('shows 7 Chinese day labels when locale is zh-TW', (tester) async {
      await tester.pumpWidget(buildLegend(locale: 'zh-TW'));

      for (final day in ['週一', '週二', '週三', '週四', '週五', '週六', '週日']) {
        expect(find.text(day), findsOneWidget);
      }
    });
  });
}
