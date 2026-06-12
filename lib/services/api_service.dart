import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/location.dart';
import '../models/location_chart_data.dart';

class ApiService {
  final http.Client _client;
  final String _baseUrl;
  final String _apiKey;

  ApiService({
    http.Client? client,
    String? baseUrl,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
        _apiKey = apiKey ?? AppConfig.apiKey;

  Map<String, String> get _headers => {'x-api-key': _apiKey};

  Future<List<Location>> fetchLocations() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/locations'),
      headers: _headers,
    );
    _assertSuccess(response);
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => Location.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<LocationChartData> fetchChartData(String locationId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/locations/$locationId'),
      headers: _headers,
    );
    _assertSuccess(response);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return LocationChartData.fromJson(data);
  }

  void _assertSuccess(http.Response response) {
    if (response.statusCode == 401) {
      throw Exception('Unauthorized: invalid API key');
    }
    if (response.statusCode == 404) {
      throw Exception('Location not found');
    }
    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }
  }
}
