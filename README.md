# Travel Explorer

Application Flutter pour explorer les pays du monde, consulter la météo en direct d'une destination, garder ses pays favoris et planifier ses voyages.

Projet individuel — Atelier Flutter, Licence Informatique 3, Polytech INTL 2026/2027.

## Captures d'écran

| Explore | Détail | My Trips |
|---|---|---|
| ![Explore](docs/screenshots/explore.png) | ![Détail](docs/screenshots/detail.png) | ![My Trips](docs/screenshots/my_trips.png) |

| Travel Quiz — question | Travel Quiz — réponse |
|---|---|
| ![Quiz](docs/screenshots/quiz.png) | ![Quiz 2](docs/screenshots/quiz2.png) |

## Fonctionnalités

- **Explore** : grille de tous les pays (drapeau, nom, capitale) dans une carte réutilisable
- **Recherche** en direct par nom de pays ou de capitale
- **Filtre par région** et **tri** par nom, population ou superficie
- **Pull to refresh** pour recharger la liste
- **Gestion des erreurs** : pas d'internet, serveur lent, clé API invalide, quota atteint, résultat vide — avec message clair et bouton Réessayer quand c'est utile
- **Détail** d'un pays : capitale, région, population, superficie, monnaie + **météo actuelle**
- **Favoris** (♥) synchronisés instantanément entre tous les écrans, avec compteur dans la barre du haut
- **My Trips** : liste des favoris + voyages planifiés (destination, dates, notes)
- **Sauvegarde** des favoris et des voyages avec `shared_preferences` (ils survivent à un redémarrage)

## Twist personnel : Travel Quiz

Un quiz de 10 questions : un drapeau s'affiche, il faut deviner le pays parmi 4 propositions.
La bonne réponse s'affiche en vert, la mauvaise en rouge, avec la capitale du pays en cas d'erreur.
Score final avec un message selon le résultat, et bouton Rejouer.

Le quiz réutilise la liste des pays déjà chargée dans le provider : il ne fait **aucune requête API supplémentaire**.

## APIs utilisées

| API | Utilisation | Clé |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Liste des pays (nom, code, drapeau, capitale, région, population, superficie, monnaie, coordonnées) — chargée par pages de 100 | Oui |
| [Open-Meteo](https://open-meteo.com) | Météo actuelle, enchaînée à partir des coordonnées du pays | Non |

## Architecture

```
lib/
├── models/      Country, Weather, Trip (fromJson / toJson)
├── services/    CountryService, WeatherService, ApiException (tout le code HTTP)
├── providers/   CountriesProvider, FavoritesProvider, TripsProvider (état de l'app)
├── screens/     Explore, Detail, MyTrips, AddTrip, Quiz
├── widgets/     CountryCard, FilterBar, ErrorView (widgets réutilisables)
└── main.dart    MultiProvider au-dessus de MaterialApp
```

- Aucun appel HTTP dans un `build()` : la liste est chargée une seule fois à la création du provider.
- Les écrans affichent avec `context.watch` et agissent avec `context.read`.

## Lancer le projet

### Prérequis
- Flutter (stable) installé
- Une clé API gratuite sur [restcountries.com](https://restcountries.com)

### Étapes

1. Cloner le dépôt