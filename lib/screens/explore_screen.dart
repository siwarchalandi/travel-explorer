import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se reconstruit à chaque notifyListeners()
    final p = context.watch<CountriesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Explorer')),
      body: switch (p.status) {
        Status.loading => const Center(child: CircularProgressIndicator()),
        Status.error => ErrorView(
            message: p.error ?? 'Erreur',
            // read : dans un callback, on agit sans écouter
            onRetry: p.canRetry
                ? () => context.read<CountriesProvider>().load()
                : null,
          ),
        Status.done => RefreshIndicator(
            // Pull to refresh (MS-04)
            onRefresh: () => context.read<CountriesProvider>().refresh(),
            child: GridView.builder(
              // permet de tirer même si la liste est courte
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220, // largeur max d'une carte
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.0,
              ),
              itemCount: p.countries.length,
              itemBuilder: (context, i) =>
                  CountryCard(country: p.countries[i]),
            ),
          ),
      },
    );
  }
}