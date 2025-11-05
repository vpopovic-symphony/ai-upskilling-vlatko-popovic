import 'package:weather_app/domain/error/app_error.dart';
import 'package:weather_app/domain/util/result.dart';

/// Abstract base class for all UseCases
/// Defines the contract that all UseCases must implement
///
/// Type parameters:
///   - [Success]: The type of data returned on success
///   - [Params]: The type of parameters passed to the UseCase
///
/// All UseCases should extend this class and implement the [call] method.
///
/// Example:
/// ```dart
/// class GetCurrentWeatherUseCase extends UseCase<CurrentWeather, GetCurrentWeatherUseCaseParams> {
///   final WeatherRepository _repository;
///
///   GetCurrentWeatherUseCase(this._repository);
///
///   @override
///   Future<Result<CurrentWeather, AppError>> call(GetCurrentWeatherUseCaseParams params) async {
///     try {
///       final result = await _repository.getCurrentWeather(
///         GetCurrentWeatherParams(location: params.location),
///       );
///       return result;
///     } catch (e) {
///       return Result.failure(
///         UnknownError(message: 'Failed to get current weather: $e'),
///       );
///     }
///   }
/// }
/// ```
abstract class UseCase<Success, Params> {
  /// Execute the UseCase with the given parameters
  ///
  /// Parameters:
  ///   - params: Input parameters specific to this UseCase
  ///
  /// Returns:
  ///   - [Result<Success, AppError>]: Success with [Success] data or failure with [AppError]
  ///
  /// The UseCase should never throw exceptions. All errors should be wrapped
  /// in a Result.failure(AppError) and returned.
  Future<Result<Success, AppError>> call(Params params);
}
