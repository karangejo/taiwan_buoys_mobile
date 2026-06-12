class Location {
  final String name;
  final String chineseName;
  final double latitude;
  final double longitude;

  const Location({
    required this.name,
    required this.chineseName,
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      name: json['name'] as String,
      chineseName: json['chinese_name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
