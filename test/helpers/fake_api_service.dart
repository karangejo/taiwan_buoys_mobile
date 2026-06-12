import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taiwan_buoys_mobile/services/api_service.dart';

String loadFixture(String name) {
  final path = 'test/fixtures/$name';
  return File(path).readAsStringSync();
}

ApiService fakeApiService() {
  final locationsJson = loadFixture('locations_response.json');
  final taitungJson = loadFixture('taitung_response.json');

  return ApiService(
    client: MockClient((request) async {
      final path = request.url.path;
      const utf8Json = {'content-type': 'application/json; charset=utf-8'};
      if (path == '/api/locations') {
        return http.Response(locationsJson, 200, headers: utf8Json);
      }
      if (path == '/api/locations/taitung') {
        return http.Response(taitungJson, 200, headers: utf8Json);
      }
      return http.Response('{"error":"not found"}', 404, headers: utf8Json);
    }),
    baseUrl: '',
    apiKey: 'test-key',
  );
}

ApiService unauthorizedApiService() {
  return ApiService(
    client: MockClient((_) async => http.Response(
          '{"error":"unauthorized"}',
          401,
          headers: {'content-type': 'application/json; charset=utf-8'},
        )),
    baseUrl: '',
    apiKey: 'bad-key',
  );
}
