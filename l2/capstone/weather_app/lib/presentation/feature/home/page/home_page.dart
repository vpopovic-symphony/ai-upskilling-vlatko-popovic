import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/presentation/bloc/weather_bloc.dart';
import 'package:weather_app/presentation/resources/dimens/app_dimens.dart';
import 'package:weather_app/presentation/resources/strings/app_strings.dart';
import 'package:weather_app/presentation/resources/typography/text_styles.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<WeatherBloc>()
        ..add(GetWeatherEvent(location: 'London')),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  final _locationController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _scaleController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _locationController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF667eea),
              const Color(0xFF764ba2),
            ],
          ),
        ),
        child: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) {
            if (state is WeatherLoading || state is WeatherInitial) {
              _fadeController.forward();
            } else if (state is WeatherLoaded || state is WeatherError) {
              _fadeController.forward();
              _scaleController.forward();
            }

            return switch (state) {
              WeatherInitial() => _buildInitialState(),
              WeatherLoading() => _buildLoadingState(),
              WeatherLoaded(:final weather) =>
                _buildLoadedState(context, weather),
              WeatherError(:final message) =>
                _buildErrorState(context, message),
            };
          },
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_rounded,
              size: AppDimens.iconExtraLarge * 3,
              color: Colors.white.withValues(alpha: 0.7),
            ),
            SizedBox(height: AppDimens.spacing24),
            Text(
              'Weather Forecast',
              style: AppTextStyles.heading1.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppDimens.spacing16),
            Text(
              'Search for a location to begin',
              style: AppTextStyles.bodyLarge.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(
                Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ),
          SizedBox(height: AppDimens.spacing24),
          Text(
            'Loading weather...',
            style: AppTextStyles.bodyLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedState(BuildContext context, dynamic weather) {
    return FadeTransition(
      opacity: _fadeController,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1.0).animate(_scaleController),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Search bar in AppBar
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              floating: false,
              pinned: false,
              toolbarHeight: AppDimens.spacing24 * 4,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: EdgeInsets.all(AppDimens.spacing16),
                  child: _buildSearchBar(context),
                ),
              ),
            ),
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.spacing16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: AppDimens.spacing24),
                    // Current Weather Card (Large)
                    _buildCurrentWeatherCard(weather),
                    SizedBox(height: AppDimens.spacing24),

                    // Weather Details Row 1
                    Row(
                      children: [
                        Expanded(
                          child: _buildWeatherDetailCard(
                            icon: Icons.opacity,
                            label: AppStrings.humidity,
                            value: '${weather.humidity}%',
                            color: const Color(0xFF00BCD4),
                          ),
                        ),
                        SizedBox(width: AppDimens.spacing12),
                        Expanded(
                          child: _buildWeatherDetailCard(
                            icon: Icons.air,
                            label: AppStrings.windSpeed,
                            value: '${weather.windKph.toStringAsFixed(0)} km/h',
                            color: const Color(0xFF4CAF50),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppDimens.spacing12),

                    // Weather Details Row 2
                    Row(
                      children: [
                        Expanded(
                          child: _buildWeatherDetailCard(
                            icon: Icons.compress,
                            label: 'Pressure',
                            value: '${weather.pressureMb.toStringAsFixed(0)} mb',
                            color: const Color(0xFFFF9800),
                          ),
                        ),
                        SizedBox(width: AppDimens.spacing12),
                        Expanded(
                          child: _buildWeatherDetailCard(
                            icon: Icons.sunny,
                            label: AppStrings.uvIndex,
                            value: '${weather.uvIndex.toStringAsFixed(1)}',
                            color: const Color(0xFFE91E63),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppDimens.spacing24),

                    // Additional Info Section
                    Text(
                      'More Details',
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: AppDimens.spacing16),
                    _buildAdditionalInfoCards(weather),
                    SizedBox(height: AppDimens.spacing32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
            ),
            child: TextField(
              controller: _locationController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: Colors.white,
              ),
              decoration: InputDecoration(
                hintText: 'Search location',
                hintStyle: AppTextStyles.bodyLarge.copyWith(
                  color: Colors.white.withValues(alpha: 0.6),
                ),
                prefixIcon: Icon(
                  Icons.location_on_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                suffixIcon: _locationController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(
                          Icons.search_rounded,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                        onPressed: () {
                          if (_locationController.text.isNotEmpty) {
                            context.read<WeatherBloc>().add(
                                  GetWeatherEvent(
                                    location: _locationController.text,
                                  ),
                                );
                            _locationController.clear();
                          }
                        },
                      ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.spacing16,
                  vertical: AppDimens.spacing12,
                ),
              ),
              onChanged: (value) => setState(() {}),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  context.read<WeatherBloc>().add(
                        GetWeatherEvent(location: value),
                      );
                  _locationController.clear();
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard(dynamic weather) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.25),
                  Colors.white.withValues(alpha: 0.1),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
            ),
            padding: EdgeInsets.all(AppDimens.spacing24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location
                Text(
                  weather.location.name,
                  style: AppTextStyles.heading1.copyWith(
                    color: Colors.white,
                    fontSize: 36,
                  ),
                ),
                Text(
                  weather.location.country,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: AppDimens.spacing24),

                // Temperature and Condition
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      weather.isDay ? Icons.sunny : Icons.nights_stay_rounded,
                      size: AppDimens.iconExtraLarge * 3,
                      color: weather.isDay
                          ? Colors.amber
                          : Colors.blue.shade200,
                    ),
                    SizedBox(width: AppDimens.spacing16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${weather.temperatureCelsius.toStringAsFixed(1)}°C',
                            style: AppTextStyles.heading1.copyWith(
                              color: Colors.white,
                              fontSize: 56,
                            ),
                          ),
                          Text(
                            weather.condition.text,
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppDimens.spacing24),

                // Feels Like
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppDimens.radiusMedium),
                  ),
                  padding: EdgeInsets.all(AppDimens.spacing12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Feels Like',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        '${weather.feelsLikeCelsius.toStringAsFixed(1)}°C',
                        style: AppTextStyles.heading3.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherDetailCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.2),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.2,
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
            ),
            padding: EdgeInsets.all(AppDimens.spacing16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: AppDimens.iconLarge * 1.5,
                  color: color,
                ),
                SizedBox(height: AppDimens.spacing12),
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppDimens.spacing8),
                Text(
                  value,
                  style: AppTextStyles.heading3.copyWith(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoCards(dynamic weather) {
    return Column(
      children: [
        _buildInfoCardRow(
          'Visibility',
          '${weather.visibilityKm.toStringAsFixed(1)} km',
          'Wind Direction',
          weather.windDirection,
        ),
        SizedBox(height: AppDimens.spacing12),
        _buildInfoCardRow(
          'Cloud Coverage',
          '${weather.cloud}%',
          'Gust Speed',
          '${weather.gustKph.toStringAsFixed(0)} km/h',
        ),
        SizedBox(height: AppDimens.spacing12),
        _buildInfoCardFull(
          'Last Updated',
          _formatDateTime(weather.lastUpdated),
        ),
      ],
    );
  }

  Widget _buildInfoCardRow(
    String label1,
    String value1,
    String label2,
    String value2,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(label1, value1),
        ),
        SizedBox(width: AppDimens.spacing12),
        Expanded(
          child: _buildInfoCard(label2, value2),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
            ),
            padding: EdgeInsets.all(AppDimens.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: AppDimens.spacing4),
                Text(
                  value,
                  style: AppTextStyles.heading3.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCardFull(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
              borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
            ),
            padding: EdgeInsets.all(AppDimens.spacing12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.heading3.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: AppDimens.iconExtraLarge * 2.5,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppDimens.spacing24),
            Text(
              'Oops!',
              style: AppTextStyles.heading1.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppDimens.spacing8),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimens.spacing24,
              ),
              child: Text(
                message,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: AppDimens.spacing32),
            ElevatedButton.icon(
              onPressed: () {
                context.read<WeatherBloc>().add(
                      GetWeatherEvent(location: 'London'),
                    );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimens.spacing32,
                  vertical: AppDimens.spacing16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimens.radiusLarge),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final day = dateTime.day;
    final month = dateTime.month;
    final year = dateTime.year;
    return '$hour:$minute - $day/$month/$year';
  }
}
