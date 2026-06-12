import 'package:flutter/material.dart';
import '../models/location_chart_data.dart';
import '../services/api_service.dart';
import 'load_state.dart';

class ChartDataProvider extends ChangeNotifier {
  final ApiService _api;
  LoadState _state = LoadState.idle;
  LocationChartData? _data;
  String? _error;

  ChartDataProvider(this._api);

  LoadState get state => _state;
  LocationChartData? get data => _data;
  String? get error => _error;

  Future<void> load(String locationId) async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _data = await _api.fetchChartData(locationId);
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }
}
