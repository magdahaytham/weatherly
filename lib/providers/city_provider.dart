import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city_model.dart';
import '../services/geocoding_service.dart';

final geocodingServiceProvider = Provider<GeocodingService>((ref) {
  return GeocodingService();
});

final citySearchProvider = FutureProvider.family<List<CityModel>, String>((
  ref,
  cityName,
) async {
  final geocodingService = ref.watch(geocodingServiceProvider);

  if (cityName.trim().isEmpty) {
    return [];
  }

  return geocodingService.searchCities(cityName);
});
