# AI Log — Travel Explorer

## Entrée 1 — Installation et création du projet
- **Demande :** comment installer et préparer Flutter sous Windows, et comment créer la structure du projet.
- **Réponse de l'IA :** étapes d'installation (Git, SDK Flutter, PATH, mode développeur, extension VS Code), commandes `flutter create`, `flutter pub add`, création des dossiers models/services/providers/screens/widgets.
- **Ce qui n'allait pas / ce que j'ai changé :**
  - Flutter et Git étaient déjà installés : j'ai sauté l'installation et seulement fait `flutter upgrade` (3.47.6 → 3.50.3).
  - L'IA m'a proposé d'activer le mode développeur Windows : inutile pour mon projet (web + android uniquement) et bloqué sur mon PC. Étape ignorée.
  - J'ai limité les plateformes à web et android avec `--platforms=web,android`.