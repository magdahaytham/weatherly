import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city_model.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_cities';

  Future<List<CityModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    return favoritesJson.map((cityJson) {
      final Map<String, dynamic> cityMap = jsonDecode(cityJson);

      return CityModel.fromJson(cityMap);
    }).toList();
  }

  Future<void> saveFavorites(List<CityModel> cities) async {
    final prefs = await SharedPreferences.getInstance();

    final favoritesJson = cities.map((city) {
      return jsonEncode(city.toJson());
    }).toList();

    await prefs.setStringList(_favoritesKey, favoritesJson);
  }
}
