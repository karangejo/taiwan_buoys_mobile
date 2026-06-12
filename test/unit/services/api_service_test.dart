import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taiwan_buoys_mobile/services/api_service.dart';
import '../../helpers/fake_api_service.dart';

void main() {
  group('ApiService.fetchLocations', () {
    test('returns 16 locations with correct API key', () async {
      final service = fakeApiService();
      final locations = await service.fetchLocations();

      expect(locations.length, 16);
      expect(locations.first.name, 'taitung');
      expect(locations.first.chineseName, '台東');
    });

    test('sends x-api-key header', () async {
      String? capturedKey;
      final service = ApiService(
        client: MockClient((req) async {
          capturedKey = req.headers['x-api-key'];
          return http.Response(
            loadFixture('locations_response.json'),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
        baseUrl: '',
        apiKey: 'my-secret',
      );

      await service.fetchLocations();
      expect(capturedKey, 'my-secret');
    });

    test('throws on 401', () async {
      final service = unauthorizedApiService();
      expect(service.fetchLocations(), throwsException);
    });

    test('throws on non-200 status', () async {
      final service = ApiService(
        client: MockClient((_) async => http.Response('server error', 500)),
        baseUrl: '',
        apiKey: 'key',
      );
      expect(service.fetchLocations(), throwsException);
    });
  });

  group('ApiService.fetchChartData', () {
    test('returns LocationChartData for known location', () async {
      final service = fakeApiService();
      final data = await service.fetchChartData('taitung');

      expect(data.location.name, 'taitung');
      expect(data.buoy, isNotEmpty);
      expect(data.tide, isNotEmpty);
      expect(data.forecast, isNotEmpty);
    });

    test('throws on 404 for unknown location', () async {
      final service = fakeApiService();
      expect(service.fetchChartData('nowhere'), throwsException);
    });
  });
}
