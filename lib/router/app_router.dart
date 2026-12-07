import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/onboarding_screen.dart';
import '../screens/home_screen.dart';
import '../screens/search_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/city_details_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding',

  redirect: (context, state) async {
    final prefs = await SharedPreferences.getInstance();

    final hasCompletedOnboarding =
        prefs.getBool('hasCompletedOnboarding') ?? false;

    final isOnboardingPage = state.matchedLocation == '/onboarding';

    if (!hasCompletedOnboarding && !isOnboardingPage) {
      return '/onboarding';
    }

    if (hasCompletedOnboarding && isOnboardingPage) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),

    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),

    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),

    GoRoute(
      path: '/city-details',
      builder: (context, state) {
        final cityData = state.extra as Map;

        final latitude = (cityData['latitude'] as num?)?.toDouble() ?? 30.0444;

        final longitude =
            (cityData['longitude'] as num?)?.toDouble() ?? 31.2357;

        return CityDetailsScreen(
          cityName: cityData['cityName'] as String,
          countryName: cityData['countryName'] as String,
          latitude: latitude,
          longitude: longitude,
        );
      },
    ),
  ],
);
