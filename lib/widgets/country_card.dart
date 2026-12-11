import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';

/// Carte réutilisable : drapeau, cœur favori, nom, capitale.
class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country, this.onTap});

  final Country country;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // select : cette carte se reconstruit seulement si SON favori change
    final isFav = context.select<FavoritesProvider, bool>(
      (f) => f.isFavorite(country.code),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 3 / 2,
                  child: Image.network(
                    country.flagUrl,
                    // Clé unique : quand la grille réutilise une carte,
                    // Flutter crée une NOUVELLE image au lieu de garder l'ancienne
                    key: ValueKey(country.flagUrl),
                    fit: BoxFit.cover,
                    // Web : si le serveur refuse (CORS), afficher via <img>
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.flag, size: 40, color: Colors.grey),
                    ),
                  ),
                ),
                // Cœur en haut à droite
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white70,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                        size: 20,
                      ),
                      // read : dans un callback
                      onPressed: () => context
                          .read<FavoritesProvider>()
                          .toggle(country.code),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_city,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          country.capital,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}