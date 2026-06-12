class TideEntry {
  final DateTime time;
  final double? height;
  final String? type;

  const TideEntry({
    required this.time,
    this.height,
    this.type,
  });

  factory TideEntry.fromJson(Map<String, dynamic> json) {
    return TideEntry(
      time: DateTime.parse(json['time'] as String),
      height: _toDouble(json['height']),
      type: json['type'] as String?,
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
