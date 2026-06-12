import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_buoys_mobile/models/buoy_entry.dart';
import 'package:taiwan_buoys_mobile/models/location_chart_data.dart';
import '../../helpers/fake_api_service.dart';

void main() {
  group('BuoyEntry.fromJson', () {
    late LocationChartData data;

    setUp(() {
      final raw = jsonDecode(loadFixture('taitung_response.json')) as Map<String, dynamic>;
      data = LocationChartData.fromJson(raw);
    });

    test('parses date_time as UTC DateTime', () {
      expect(data.buoy.first.dateTime, isA<DateTime>());
    });

    test('returns null for invalid wave_height values', () {
      // First entry has wave_height: "-"
      expect(data.buoy.first.waveHeight, isNull);
    });

    test('parses numeric wave_height from string', () {
      final entry = data.buoy[1];
      expect(entry.waveHeight, 1.2);
    });

    test('parses wind_speed_knots as double (already converted by API)', () {
      final entry = data.buoy[1];
      expect(entry.windSpeedKnots, isA<double>());
      expect(entry.windSpeedKnots, closeTo(6.80, 0.01));
    });

    test('returns null for null wind_speed_knots', () {
      expect(data.buoy.first.windSpeedKnots, isNull);
    });

    test('handles string wave_period', () {
      final entry = data.buoy[1];
      expect(entry.wavePeriod, 8.0);
    });
  });

  group('BuoyEntry direct construction', () {
    test('_toDouble handles all value types', () {
      // Test via fromJson which calls _toDouble internally
      final entry = BuoyEntry.fromJson({
        'date_time': '2026-06-10T07:30:00Z',
        'wave_height': 1.5,
        'wave_period': '9',
        'wind_speed_knots': null,
        'wind_direction': 'N',
      });
      expect(entry.waveHeight, 1.5);
      expect(entry.wavePeriod, 9.0);
      expect(entry.windSpeedKnots, isNull);
    });
  });
}
