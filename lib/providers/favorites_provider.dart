import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city_model.dart';
import '../services/favorites_service.dart';

final favoritesServiceProvider = Provider<FavoritesService>((ref) {
  return FavoritesService();
});

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<CityModel>>(
      FavoritesNotifier.new,
    );

class FavoritesNotifier extends AsyncNotifier<List<CityModel>> {
  @override
  Future<List<CityModel>> build() async {
    final service = ref.watch(favoritesServiceProvider);

    return service.getFavorites();
  }

  Future<void> addFavorite(CityModel city) async {
    final currentFavorites = state.value ?? [];

    final alreadyExists = currentFavorites.any(
      (favorite) =>
          favorite.name == city.name && favorite.country == city.country,
    );

    if (alreadyExists) return;

    final updatedFavorites = [...currentFavorites, city];

    state = AsyncData(updatedFavorites);

    await ref.read(favoritesServiceProvider).saveFavorites(updatedFavorites);
  }

  Future<void> removeFavorite(CityModel city) async {
    final currentFavorites = state.value ?? [];

    final updatedFavorites = currentFavorites
        .where(
          (favorite) =>
              favorite.name != city.name || favorite.country != city.country,
        )
        .toList();

    state = AsyncData(updatedFavorites);

    await ref.read(favoritesServiceProvider).saveFavorites(updatedFavorites);
  }
}
