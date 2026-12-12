import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/app_title.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/region_tabs.dart';
import 'detail_screen.dart';
import 'my_trips_screen.dart';
import 'quiz_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se reconstruit à chaque notifyListeners()
    final p = context.watch<CountriesProvider>();
    final countries = p.filtered;
    final favCount = context.select<FavoritesProvider, int>((f) => f.count);

    return Scaffold(
      appBar: AppBar(
        title: const AppTitle(),
        actions: [
          // Twist : Travel Quiz (actif seulement quand les pays sont chargés)
          IconButton(
            tooltip: 'Travel Quiz',
            icon: const Icon(Icons.quiz),
            onPressed: p.status == Status.done
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    )
                : null,
          ),
          // Badge favoris + ouvre My Trips (NV-03)
          IconButton(
            tooltip: 'My Trips',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyTripsScreen()),
            ),
            icon: Badge(
              label: Text('$favCount'),
              isLabelVisible: favCount > 0,
              child: const Icon(Icons.favorite, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
        ],
        // Onglets des régions, seulement quand les pays sont chargés
        bottom: p.status == Status.done ? const RegionTabs() : null,
      ),
      body: switch (p.status) {
        Status.loading => const Center(child: CircularProgressIndicator()),
        Status.error => ErrorView(
            message: p.error ?? 'Erreur',
            // read : dans un callback, on agit sans écouter
            onRetry: p.canRetry
                ? () => context.read<CountriesProvider>().load()
                : null,
          ),
        Status.done => Column(
            children: [
              const FilterBar(),
              Expanded(
                child: RefreshIndicator(
                  // Pull to refresh (MS-04)
                  onRefresh: () =>
                      context.read<CountriesProvider>().refresh(),
                  child: countries.isEmpty
                      // Résultat vide : message clair (DH-03)
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text(
                                'Aucun pays ne correspond à ta recherche.',
                              ),
                            ),
                          ],
                        )
                      : GridView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.0, // ← remets ta valeur
                          ),
                          itemCount: countries.length,
                          itemBuilder: (context, i) {
                            final c = countries[i];
                            return CountryCard(
                              country: c,
                              // NV-01 : toucher une carte ouvre le détail
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(country: c),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
      },
    );
  }
}