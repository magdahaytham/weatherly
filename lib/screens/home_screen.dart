import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

import '../providers/weather_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(
      weatherProvider((latitude: 30.0444, longitude: 31.2357)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weatherly'),
        actions: [
          IconButton(
            onPressed: () {
              context.push('/search');
            },
            icon: const Icon(Icons.search),
            tooltip: 'Search City',
          ),
          IconButton(
            onPressed: () {
              context.push('/favorites');
            },
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favorites',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'City Details',
            onPressed: () {
              context.push(
                '/city-details',
                extra: {
                  'cityName': 'Cairo',
                  'countryName': 'Egypt',
                  'latitude': 30.0444,
                  'longitude': 31.2357,
                },
              );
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
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 60),
                    const SizedBox(height: 16),
                    Text(
                      error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(
                          weatherProvider((
                            latitude: 30.0444,
                            longitude: 31.2357,
                          )),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          },
          data: (weather) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cairo, Egypt',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Current Weather',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),

                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background decoration
                        Container(
                          width: double.infinity,
                          height: 280,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primaryContainer,
                                Theme.of(context).colorScheme.surface,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),

                        // Weather information
                        Column(
                          children: [
                            Icon(
                              _getWeatherIcon(weather.weatherCode),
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
                            const SizedBox(height: 12),
                            Text(
                              'H: ${weather.maxTemperature.toStringAsFixed(1)}°'
                              '   L: ${weather.minTemperature.toStringAsFixed(1)}°',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.water_drop),
                          const SizedBox(width: 12),
                          Text(
                            'Humidity: ${weather.humidity}%',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Hourly Forecast
                  Text(
                    'Hourly Forecast',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: weather.hourlyForecast.length,
                      itemBuilder: (context, index) {
                        final hourly = weather.hourlyForecast[index];

                        return Container(
                          width: 85,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Text(
                                DateFormat('h a').format(hourly.time),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Icon(
                                _getWeatherIcon(hourly.weatherCode),
                                size: 28,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              Text(
                                '${hourly.temperature.toStringAsFixed(0)}°',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 32),
                  Text(
                    'Weather Information',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  const Text('Weather data provided by Open-Meteo'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_rounded;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.umbrella;
    if (code >= 95) return Icons.thunderstorm;

    return Icons.cloud;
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
