import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/country_card.dart';
import 'detail_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countriesP = context.watch<CountriesProvider>();
    final favCodes = context.watch<FavoritesProvider>().codes;
    final trips = context.watch<TripsProvider>().trips;

    // Codes favoris → objets Country
    final favCountries = favCodes
        .map(countriesP.byCode)
        .whereType<Country>()
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Trips'),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.favorite),
                text: 'Favoris (${favCountries.length})',
              ),
              Tab(
                icon: const Icon(Icons.flight),
                text: 'Voyages (${trips.length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // --- Onglet Favoris ---
            favCountries.isEmpty
                ? const _EmptyMessage(
                    'Aucun favori.\nTouche le ♥ d\'un pays pour l\'ajouter.',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: favCountries.length,
                    itemBuilder: (context, i) {
                      final c = favCountries[i];
                      return CountryCard(
                        country: c,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(country: c),
                          ),
                        ),
                      );
                    },
                  ),

            // --- Onglet Voyages ---
            trips.isEmpty
                ? const _EmptyMessage(
                    'Aucun voyage prévu.\nOuvre un pays et touche « Planifier un voyage ».',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: trips.length,
                    itemBuilder: (context, i) {
                      final t = trips[i];
                      final country = countriesP.byCode(t.countryCode);
                      return Card(
                        child: ListTile(
                          leading: country == null
                              ? const Icon(Icons.flag)
                              : Image.network(
                                  country.flagUrl,
                                  width: 48,
                                  webHtmlElementStrategy:
                                      WebHtmlElementStrategy.fallback,
                                  errorBuilder: (context, error, stack) =>
                                      const Icon(Icons.flag),
                                ),
                          title: Text(
                            country?.name ?? t.countryCode,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            t.notes.isEmpty ? t.period : '${t.period}\n${t.notes}',
                          ),
                          isThreeLine: t.notes.isNotEmpty,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Supprimer',
                            onPressed: () =>
                                context.read<TripsProvider>().remove(t.id),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ),
    );
  }
}