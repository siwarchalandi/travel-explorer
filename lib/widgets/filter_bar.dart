import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';

/// Barre de recherche + puces de région + menu de tri.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountriesProvider>();

    return Column(
      children: [
        // Recherche (MS-02)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Rechercher un pays ou une capitale',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) =>
                context.read<CountriesProvider>().setQuery(value),
          ),
        ),

        // Filtre par région (MS-03)
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Toutes'),
                  selected: p.region == null,
                  onSelected: (_) =>
                      context.read<CountriesProvider>().setRegion(null),
                ),
              ),
              for (final r in p.regions)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(r),
                    selected: p.region == r,
                    onSelected: (_) =>
                        context.read<CountriesProvider>().setRegion(r),
                  ),
                ),
            ],
          ),
        ),

        // Compteur + tri (MS-03)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text('${p.filtered.length} pays'),
              const Spacer(),
              const Text('Trier : '),
              DropdownButton<SortBy>(
                value: p.sortBy,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(
                    value: SortBy.name,
                    child: Text('Nom (A → Z)'),
                  ),
                  DropdownMenuItem(
                    value: SortBy.population,
                    child: Text('Population ↓'),
                  ),
                  DropdownMenuItem(
                    value: SortBy.area,
                    child: Text('Superficie ↓'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    context.read<CountriesProvider>().setSortBy(value);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}