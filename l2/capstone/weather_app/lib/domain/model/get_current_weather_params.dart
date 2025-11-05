/// Parameters for fetching current weather (domain layer)
/// Used by repository to fetch weather for a specific location
class GetCurrentWeatherParams {
  final String location;

  const GetCurrentWeatherParams({required this.location});

  @override
  String toString() => 'GetCurrentWeatherParams(location: $location)';
}
