import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:taiwan_buoys_mobile/models/location.dart';
import '../../helpers/fake_api_service.dart';

void main() {
  group('Location.fromJson', () {
    test('parses all fields from fixture', () {
      final raw = jsonDecode(loadFixture('locations_response.json')) as List;
      final locations = raw.map((e) => Location.fromJson(e as Map<String, dynamic>)).toList();

      expect(locations.length, 16);
      expect(locations.first.name, 'taitung');
      expect(locations.first.chineseName, '台東');
      expect(locations.first.latitude, isA<double>());
      expect(locations.first.longitude, isA<double>());
    });

    test('parses latitude and longitude as doubles from int or double', () {
      final loc = Location.fromJson({
        'name': 'test',
        'chinese_name': '測試',
        'latitude': 22,
        'longitude': 121.5,
      });
      expect(loc.latitude, 22.0);
      expect(loc.longitude, 121.5);
    });
  });
}
