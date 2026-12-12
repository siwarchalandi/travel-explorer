import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';

/// Barre de recherche + nombre de pays + bouton de tri.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  static String _label(SortBy s) => switch (s) {
        SortBy.name => 'Nom (A → Z)',
        SortBy.population => 'Population ↓',
        SortBy.area => 'Superficie ↓',
      };

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountriesProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        // Recherche (MS-02) — style blanc arrondi défini dans le thème
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Rechercher un pays ou une capitale',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (value) =>
                context.read<CountriesProvider>().setQuery(value),
          ),
        ),

        // Nombre de pays + bouton Trier (MS-03)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              Text(
                '${p.filtered.length} pays',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              PopupMenuButton<SortBy>(
                tooltip: 'Trier',
                initialValue: p.sortBy,
                onSelected: (value) =>
                    context.read<CountriesProvider>().setSortBy(value),
                itemBuilder: (context) => [
                  for (final s in SortBy.values)
                    PopupMenuItem(value: s, child: Text(_label(s))),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_vert, size: 18, color: primary),
                      const SizedBox(width: 4),
                      Text(_label(p.sortBy)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}