/// Geographic location information
class Location {
  final String name;
  final String region;
  final String country;
  final double latitude;
  final double longitude;
  final String timeZoneId;
  final DateTime localTime;

  const Location({
    required this.name,
    required this.region,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
    required this.localTime,
  });

  @override
  String toString() =>
      'Location(name: $name, region: $region, country: $country, lat: $latitude, lon: $longitude)';
}
