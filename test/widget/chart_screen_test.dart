import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taiwan_buoys_mobile/models/location.dart';
import 'package:taiwan_buoys_mobile/providers/locale_provider.dart';
import 'package:taiwan_buoys_mobile/screens/chart_screen.dart';
import '../helpers/fake_api_service.dart';

const _taitung = Location(
  name: 'taitung',
  chineseName: '台東',
  latitude: 22.7222,
  longitude: 121.1442,
);

Widget buildChartTestApp({String locale = 'en'}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
      Provider(create: (_) => fakeApiService()),
    ],
    child: MaterialApp(
      home: ChartScreen(location: _taitung),
    ),
  );
}

void main() {
  group('ChartScreen', () {
    testWidgets('renders 5 section headings after data loads', (tester) async {
      await tester.pumpWidget(buildChartTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Wave Data for Last 48hrs'), findsOneWidget);
      expect(find.text('Wind Data for Last 48hrs'), findsOneWidget);
      expect(find.text('Tide Data'), findsOneWidget);
      expect(find.text('Wave Forecast'), findsOneWidget);
      expect(find.text('Wind Forecast'), findsOneWidget);
    });

    testWidgets('renders headings in Chinese when locale is zh-TW', (tester) async {
      await tester.pumpWidget(buildChartTestApp(locale: 'zh-TW'));
      await tester.pumpAndSettle();

      expect(find.text('過去48小時波浪資料'), findsOneWidget);
      expect(find.text('潮汐資料'), findsOneWidget);
    });

    testWidgets('shows location name in header', (tester) async {
      await tester.pumpWidget(buildChartTestApp());
      await tester.pumpAndSettle();

      expect(find.text('taitung'), findsWidgets);
    });
  });
}
