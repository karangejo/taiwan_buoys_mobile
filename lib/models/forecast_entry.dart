class ForecastEntry {
  final DateTime dateTime;
  final double? waveHeight;
  final String? waveDirection;
  final double? wavePeriod;
  final double? windSpeed;
  final String? windDirection;

  const ForecastEntry({
    required this.dateTime,
    this.waveHeight,
    this.waveDirection,
    this.wavePeriod,
    this.windSpeed,
    this.windDirection,
  });

  factory ForecastEntry.fromJson(Map<String, dynamic> json) {
    return ForecastEntry(
      dateTime: DateTime.parse(json['date_time'] as String),
      waveHeight: _toDouble(json['wave_height']),
      waveDirection: json['wave_direction'] as String?,
      wavePeriod: _toDouble(json['wave_period']),
      windSpeed: _toDouble(json['wind_speed']),
      windDirection: json['wind_direction'] as String?,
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
