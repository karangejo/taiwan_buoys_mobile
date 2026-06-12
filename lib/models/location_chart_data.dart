import 'location.dart';
import 'buoy_entry.dart';
import 'tide_entry.dart';
import 'forecast_entry.dart';

class LocationChartData {
  final Location location;
  final List<BuoyEntry> buoy;
  final List<TideEntry> tide;
  final List<ForecastEntry> forecast;

  const LocationChartData({
    required this.location,
    required this.buoy,
    required this.tide,
    required this.forecast,
  });

  factory LocationChartData.fromJson(Map<String, dynamic> json) {
    return LocationChartData(
      location: Location.fromJson(json['location'] as Map<String, dynamic>),
      buoy: (json['buoy'] as List<dynamic>)
          .map((e) => BuoyEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      tide: (json['tide'] as List<dynamic>)
          .map((e) => TideEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      forecast: (json['forecast'] as List<dynamic>)
          .map((e) => ForecastEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
