import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/city_provider.dart';
import '../theme/app_theme.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchCities() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final citySearchAsync = _searchQuery.isEmpty
        ? null
        : ref.watch(citySearchProvider(_searchQuery));

    return Scaffold(
      appBar: AppBar(title: const Text('Search City')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Find a city', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Enter city name...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppTheme.primaryColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppTheme.primaryColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a city name';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _searchCities(),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: _searchCities,
                child: const Text('Search'),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Search Results',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _searchQuery.isEmpty
                  ? const Center(
                      child: Text('Search for a city to see results'),
                    )
                  : citySearchAsync!.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),

                      error: (error, stackTrace) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              error.toString().replaceFirst('Exception: ', ''),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                ref.invalidate(
                                  citySearchProvider(_searchQuery),
                                );
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),

                      data: (cities) {
                        if (cities.isEmpty) {
                          return const Center(child: Text('No cities found'));
                        }

                        return ListView.builder(
                          itemCount: cities.length,
                          itemBuilder: (context, index) {
                            final city = cities[index];

                            return ListTile(
                              leading: const Icon(Icons.location_city),
                              title: Text(city.name),
                              subtitle: Text(city.country),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () {
                                context.push(
                                  '/city-details',
                                  extra: {
                                    'cityName': city.name,
                                    'countryName': city.country,
                                    'latitude': city.latitude,
                                    'longitude': city.longitude,
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
