/// Centralized string definitions
/// NEVER hardcode strings in widgets - always reference these
/// TODO: Consider using intl package for internationalization
abstract class AppStrings {
  // Common
  static const String appName = 'Weather App';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String search = 'Search';

  // Weather specific
  static const String currentWeather = 'Current Weather';
  static const String forecast = 'Forecast';
  static const String searchLocations = 'Search Locations';
  static const String temperature = 'Temperature';
  static const String humidity = 'Humidity';
  static const String windSpeed = 'Wind Speed';
  static const String uvIndex = 'UV Index';

  // Errors
  static const String errorGeneric = 'Something went wrong';
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String errorServer = 'Server error. Please try again later.';
  static const String errorNotFound = 'Location not found';
  static const String errorLocationPermission = 'Location permission denied';

  // Empty states
  static const String emptyListMessage = 'No data available';
  static const String emptySearchMessage = 'No locations found';

  // Validation
  static const String validationRequired = 'This field is required';
  static const String validationInvalidLocation = 'Invalid location';
}
