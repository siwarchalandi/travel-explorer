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
  