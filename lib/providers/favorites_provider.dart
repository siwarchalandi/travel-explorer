import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites';

  // Codes pays (ex : "TN") — un Set empêche les doublons
  final Set<String> _codes = {};

  Set<String> get codes => Set.unmodifiable(_codes);
  int get count => _codes.length;
  bool isFavorite(String code) => _codes.contains(code);

  /// Lit les favoris sauvegardés (appelé une fois au démarrage).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _codes.addAll(prefs.getStringList(_key) ?? []);
    notifyListeners();
  }

  /// Ajoute ou retire un favori, puis sauvegarde.
  Future<void> toggle(String code) async {
    if (_codes.contains(code)) {
      _codes.remove(code);
    } else {
      _codes.add(code);
    }
    notifyListeners(); // l'interface d'abord, la sauvegarde ensuite

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _codes.toList());
  }
}