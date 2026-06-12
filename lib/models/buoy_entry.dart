class BuoyEntry {
  final DateTime dateTime;
  final double? waveHeight;
  final String? waveDirection;
  final double? wavePeriod;
  final double? windSpeedKnots;
  final String? windDirection;
  final double? maxWindKnots;
  final double? waterTempCelcius;
  final double? airTempCelcius;
  final double? pressure;

  const BuoyEntry({
    required this.dateTime,
    this.waveHeight,
    this.waveDirection,
    this.wavePeriod,
    this.windSpeedKnots,
    this.windDirection,
    this.maxWindKnots,
    this.waterTempCelcius,
    this.airTempCelcius,
    this.pressure,
  });

  factory BuoyEntry.fromJson(Map<String, dynamic> json) {
    return BuoyEntry(
      dateTime: DateTime.parse(json['date_time'] as String),
      waveHeight: _toDouble(json['wave_height']),
      waveDirection: json['wave_direction'] as String?,
      wavePeriod: _toDouble(json['wave_period']),
      windSpeedKnots: _toDouble(json['wind_speed_knots']),
      windDirection: json['wind_direction'] as String?,
      maxWindKnots: _toDouble(json['max_wind_knots']),
      waterTempCelcius: _toDouble(json['water_temp_celcius']),
      airTempCelcius: _toDouble(json['air_temp_celcius']),
      pressure: _toDouble(json['pressure']),
    );
  }

  static double? _toDouble(dynamic val) {
    if (val == null) return null;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    if (val is String) return double.tryParse(val);
    return null;
  }
}
