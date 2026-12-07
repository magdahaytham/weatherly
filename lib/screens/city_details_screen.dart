import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/models/city_model.dart';
import 'package:weather_app/providers/favorites_provider.dart';

import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/weather_info_card.dart';

class CityDetailsScreen extends ConsumerWidget {
  const CityDetailsScreen({
    super.key,
    required this.cityName,
    required this.countryName,
    required this.latitude,
    required this.longitude,
  });

  final String cityName;
  final String countryName;
  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherProvider((latitude: latitude, longitude: longitude)),
    );

    final favoritesAsync = ref.watch(favoritesProvider);

    final favorites = favoritesAsync.asData?.value ?? [];

    final isFavorite = favorites.any(
      (city) => city.name == cityName && city.country == countryName,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('City Details'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: () async {
              final city = CityModel(
                name: cityName,
                country: countryName,
                latitude: latitude,
                longitude: longitude,
              );

              final favoritesNotifier = ref.read(favoritesProvider.notifier);

              if (isFavorite) {
                await favoritesNotifier.removeFavorite(city);
              } else {
                await favoritesNotifier.addFavorite(city);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: weatherAsync.when(
          loading: () {
            return const Center(child: CircularProgressIndicator());
          },

          error: (error, stackTrace) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 60),
                  const SizedBox(height: 16),
                  const Text('Unable to load weather data'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      ref.invalidate(
                        weatherProvider((
                          latitude: latitude,
                          longitude: longitude,
                        )),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          },

          data: (weather) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    cityName,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    countryName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 32),

                  Icon(
                    weather.weatherCode == 0
                        ? Icons.wb_sunny_rounded
                        : Icons.cloud_rounded,
                    size: 100,
                    color: AppTheme.weatherAccentColor,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    '${weather.temperature.toStringAsFixed(1)}°C',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),

                  Text(
                    _getWeatherDescription(weather.weatherCode),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 32),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      WeatherInfoCard(
                        icon: Icons.water_drop,
                        title: 'Humidity',
                        value: '${weather.humidity}%',
                      ),
                      WeatherInfoCard(
                        icon: Icons.thermostat,
                        title: 'Max Temperature',
                        value: '${weather.maxTemperature.toStringAsFixed(1)}°C',
                      ),
                      WeatherInfoCard(
                        icon: Icons.arrow_downward,
                        title: 'Min Temperature',
                        value: '${weather.minTemperature.toStringAsFixed(1)}°C',
                      ),
                      WeatherInfoCard(
                        icon: Icons.location_on,
                        title: 'Latitude',
                        value: latitude.toStringAsFixed(2),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text('Weather data provided by Open-Meteo'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _getWeatherDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1 || code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 67) return 'Drizzle or Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain Showers';
    if (code >= 95) return 'Thunderstorm';

    return 'Unknown Weather';
  }
}
