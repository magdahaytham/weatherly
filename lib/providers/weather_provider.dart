import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';

final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

final weatherProvider =
    FutureProvider.family<WeatherModel, ({double latitude, double longitude})>((
      ref,
      coordinates,
    ) async {
      final weatherService = ref.watch(weatherServiceProvider);

      return weatherService.getWeather(
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
      );
    });
