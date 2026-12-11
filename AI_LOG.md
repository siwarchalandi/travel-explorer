# AI Log — Travel Explorer

## Entrée 1 — Installation et création du projet
- **Demande :** comment installer et préparer Flutter sous Windows, et comment créer la structure du projet.
- **Réponse de l'IA :** étapes d'installation (Git, SDK Flutter, PATH, mode développeur, extension VS Code), commandes `flutter create`, `flutter pub add`, création des dossiers models/services/providers/screens/widgets.
- **Ce qui n'allait pas / ce que j'ai changé :**
  - Flutter et Git étaient déjà installés : j'ai sauté l'installation et seulement fait `flutter upgrade` (3.47.6 → 3.50.3).
  - L'IA m'a proposé d'activer le mode développeur Windows : inutile pour mon projet (web + android uniquement) et bloqué sur mon PC. Étape ignorée.
  - J'ai limité les plateformes à web et android avec `--platforms=web,android`.

  ## Entrée 2 — Modèle Country et service REST Countries v5
- **Demande :** générer un premier jet du modèle Country (fromJson) et du service qui charge tous les pays avec pagination.
- **Réponse de l'IA :** classe Country, CountryService (Uri.https, header Bearer, timeout, pages de 100), ApiException.
- **Ce qui n'allait pas / ce que j'ai corrigé :**
  - Le test avec `&apikey=` dans l'URL (indiqué dans l'énoncé) renvoyait `auth_key_missing` : j'ai testé avec le header `Authorization: Bearer` depuis PowerShell.
  - Mon env.json contenait encore le texte d'exemple → `auth_key_not_found`, corrigé.
  - En lisant le JSON, Abkhazia n'a ni code alpha_2 ni drapeau : ces pays sont écartés pour ne pas casser les favoris.
  - Sur Chrome, la clé était refusée : il fallait ajouter localhost dans les CORS allowed origins (l'IA avait proposé `http://localhost:5000`, refusé par le site : pas de port).
  
  ## Entrée 3 — CountriesProvider (chargement, erreur, Retry)
- **Demande :** générer un provider qui gère les états loading / error / done, un widget d'erreur avec bouton Réessayer, et un premier écran Explore.
- **Réponse de l'IA :** CountriesProvider (enum Status, load()), ErrorView, ExploreScreen avec switch sur le statut, MultiProvider dans main.dart.
- **Ce qui n'allait pas / ce que j'ai corrigé :**
  - Le fichier test/widget_test.dart testait encore l'ancienne app compteur (MyApp) : supprimé.
  - Certains drapeaux ne s'affichaient pas sur Chrome, au hasard. J'ai ajouté un debugPrint pour voir les URL en échec, puis vérifié dans le navigateur que les images existaient bien.
  - L'IA a d'abord proposé de passer en w320 : ça n'a rien réglé (tous les drapeaux ont disparu). La vraie cause était le CORS du serveur d'images sur Flutter web, corrigé avec `webHtmlElementStrategy: WebHtmlElementStrategy.fallback`.
  
## Entrée 4 — Grille Explore et pull to refresh
- **Demande :** générer une carte réutilisable (drapeau, nom, capitale), une grille et le pull to refresh.
- **Réponse de l'IA :** CountryCard, GridView avec SliverGridDelegateWithMaxCrossAxisExtent, RefreshIndicator, méthode refresh() dans le provider.
- **Ce que j'ai vérifié / changé :**
  - Sur Chrome, le pull to refresh ne marche pas à la souris par défaut : ajout de scrollBehavior avec PointerDeviceKind.mouse.
  - Les cartes avaient un espace vide en bas : j'ai ajusté childAspectRatio de 0.85 à [ta valeur].

  ## Entrée 5 — Recherche, filtre par région, tri
- **Demande :** mettre la recherche, le filtre par région et le tri dans le provider.
- **Réponse de l'IA :** champs _query/_region/_sortBy, getter filtered, setters avec notifyListeners, widget FilterBar (TextField, ChoiceChip, DropdownButton), message si aucun résultat.
- **Ce que j'ai vérifié / changé :**
  - Vérifié que la recherche marche aussi par capitale (ex. « paris » → France).
  - J'ai remis ma valeur de childAspectRatio, écrasée par le nouveau fichier.
  - Ajout d'un tri par superficie (enum, switch, menu) pour m'entraîner à la modification en direct.

  ## Entrée 6 — Écran Détail et météo (Open-Meteo)
- **Demande :** générer l'écran Détail avec les infos du pays et la météo actuelle à partir de lat/lng.
- **Réponse de l'IA :** modèle Weather (fromJson, description WMO), WeatherService, DetailScreen (StatefulWidget + FutureBuilder), navigation depuis la carte.
- **Ce que j'ai vérifié / changé :**
  - Vérifié que le Future météo est créé dans initState et pas dans build (sinon requête à chaque rebuild).
  - Ajout de la permission INTERNET dans AndroidManifest.xml (oubliée au départ, nécessaire pour l'APK).
  - Testé la flèche retour : la recherche reste en place car elle est dans le provider.
  
  ## Entrée 7 — Favoris et sauvegarde
- **Demande :** générer un FavoritesProvider sauvegardé avec shared_preferences, un cœur sur les cartes et dans le Détail, un compteur dans la barre du haut.
- **Réponse de l'IA :** FavoritesProvider (Set de codes, load, toggle), Stack + IconButton sur la carte, Badge dans l'AppBar.
- **Ce que j'ai vérifié / changé :**
  - Sur Chrome, relancer avec flutter run efface les favoris (nouveau profil Chrome à chaque fois) : j'ai testé la sauvegarde avec F5, qui la conserve.
  - Vérifié que le cœur du Détail et celui de la grille restent synchronisés (SM-03).

 ## Entrée 8 — My Trips et planification de voyages
- **Demande :** générer un 3e écran My Trips (favoris + voyages), un formulaire pour planifier un voyage (dates, notes) et la sauvegarde des voyages.
- **Réponse de l'IA :** modèle Trip (toJson/fromJson), TripsProvider (load, add, remove, sauvegarde JSON), AddTripScreen (showDateRangePicker, TextEditingController), MyTripsScreen avec onglets.
- **Ce qui n'allait pas / ce que j'ai corrigé :**
  - Plusieurs fichiers étaient en rouge : il manquait trip.dart et trips_provider.dart, et la méthode byCode n'existait pas dans CountriesProvider. J'ai corrigé les fichiers concernés.
  - Testé la sauvegarde avec F5 : favoris et voyages reviennent. 

  ## Entrée 9 — Twist personnel : Travel Quiz
- **Demande :** aide pour choisir un twist simple, puis générer un écran de quiz (deviner le pays à partir du drapeau, avec score).
- **Réponse de l'IA :** QuizScreen (StatefulWidget, 10 questions, 4 choix au hasard, couleurs vert/rouge, écran de score, Rejouer), bouton Quiz dans l'AppBar.
- **Ce que j'ai vérifié / changé :**
  - Le quiz réutilise la liste déjà chargée dans le provider (context.read) : aucune requête API en plus.
  - Le bouton Quiz est désactivé tant que les pays ne sont pas chargés, pour éviter un quiz vide.
  - Testé une partie complète, le bouton Rejouer et le retour.

  ## Entrée 10 — Bug : mauvais drapeaux dans la grille
- **Problème que j'ai repéré :** dans la grille, certains pays affichaient le drapeau d'un autre pays (ex. Australia avec le drapeau des Bermudes, Armenia avec celui du Royaume-Uni). Dans l'écran Détail, le drapeau était correct.
- **Demande à l'IA :** pourquoi le drapeau est faux dans la grille mais juste dans le détail ?
- **Explication / correction :** la grille réutilise les cartes en défilant ; avec `webHtmlElementStrategy.fallback` (ajouté avant pour le CORS), l'ancienne image `<img>` restait sur la carte réutilisée. Correction : `key: ValueKey(country.flagUrl)` sur l'image.
- **Leçon :** la correction CORS proposée par l'IA avait créé un nouveau bug ; je l'ai trouvé en comparant la grille et le détail.

## Entrée 11 — Avertissements « deprecated »
- **Constat :** VS Code affiche 9 avertissements : `package:flutter/material.dart` est marqué obsolète depuis Flutter 3.47, remplacé par `package:material_ui`. Le code généré par l'IA utilisait l'ancien import, comme le cours.
- **Décision :** j'ai gardé `material.dart` car il fonctionne toujours et correspond au cours ; la migration est possible plus tard.