import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/domain/model/current_weather.dart';
import 'package:weather_app/domain/use_case/get_current_weather_use_case.dart';

part 'weather_event.dart';
part 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetCurrentWeatherUseCase _getCurrentWeatherUseCase;

  WeatherBloc(this._getCurrentWeatherUseCase) : super(WeatherInitial()) {
    on<GetWeatherEvent>(_onGetWeather);
    on<RefreshWeatherEvent>(_onRefreshWeather);
  }

  Future<void> _onGetWeather(
    GetWeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    final result = await _getCurrentWeatherUseCase.call(
      GetCurrentWeatherUseCaseParams(location: event.location),
    );

    result.fold(
      (weather) => emit(WeatherLoaded(weather: weather)),
      (error) => emit(WeatherError(message: error.message)),
    );
  }

  Future<void> _onRefreshWeather(
    RefreshWeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    // Get the current location from the previous state
    if (state is WeatherLoaded) {
      final currentLocation = (state as WeatherLoaded).weather.location.name;
      add(GetWeatherEvent(location: currentLocation));
    }
  }
}
