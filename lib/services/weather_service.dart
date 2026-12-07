import 'package:dio/dio.dart';

import '../models/weather_model.dart';

class WeatherService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ),
  );

  Future<WeatherModel> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current': 'temperature_2m,relative_humidity_2m,weather_code',
          'hourly': 'temperature_2m,weather_code',
          'daily': 'temperature_2m_max,temperature_2m_min',
          'timezone': 'Africa/Cairo',
          'forecast_days': 2,
        },
      );

      return WeatherModel.fromJson(response.data);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw Exception('Connection timed out. Please try again.');
      }

      if (error.type == DioExceptionType.connectionError) {
        throw Exception('No internet connection. Please check your network.');
      }

      if (error.response != null) {
        throw Exception(
          'Server error: ${error.response?.statusCode}. Please try again.',
        );
      }

      throw Exception('Something went wrong. Please try again.');
    }
  }
}
