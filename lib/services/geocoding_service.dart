import 'package:dio/dio.dart';

import '../models/city_model.dart';

class GeocodingService {
  final Dio _dio = Dio();

  Future<List<CityModel>> searchCities(String cityName) async {
    try {
      final response = await _dio.get(
        'https://geocoding-api.open-meteo.com/v1/search',
        queryParameters: {
          'name': cityName,
          'count': 10,
          'language': 'en',
          'format': 'json',
        },
      );

      final results = response.data['results'];

      if (results == null) {
        return [];
      }

      return (results as List).map((city) => CityModel.fromJson(city)).toList();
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
