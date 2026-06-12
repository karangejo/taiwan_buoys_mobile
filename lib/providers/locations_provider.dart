import 'package:flutter/material.dart';
import '../models/location.dart';
import '../services/api_service.dart';
import 'load_state.dart';

class LocationsProvider extends ChangeNotifier {
  final ApiService _api;
  LoadState _state = LoadState.idle;
  List<Location> _locations = [];
  String? _error;

  LocationsProvider(this._api);

  LoadState get state => _state;
  List<Location> get locations => _locations;
  String? get error => _error;

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _locations = await _api.fetchLocations();
      _state = LoadState.loaded;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }
}
