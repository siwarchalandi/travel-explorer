import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

enum Status { loading, error, done }

enum SortBy { name, population, area }

class CountriesProvider extends ChangeNotifier {
  final _service = CountryService();

  // --- Données de l'API ---
  Status _status = Status.loading;
  List<Country> _countries = [];
  String? _error;
  bool _canRetry = true;

  Status get status => _status;
  List<Country> get countries => _countries;
  String? get error => _error;
  bool get canRetry => _canRetry;

  /// Retrouve un pays à partir de son code (utilisé par My Trips).
  Country? byCode(String code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  // --- Recherche, filtre, tri ---
  String _query = '';
  String? _region; // null = toutes les régions
  SortBy _sortBy = SortBy.name;

  String get query => _query;
  String? get region => _region;
  SortBy get sortBy => _sortBy;

  /// Liste des régions présentes dans les données, triées (pour les puces).
  List<String> get regions =>
      _countries.map((c) => c.region).toSet().toList()..sort();

  /// Les pays à afficher : recherche + région + tri.
  List<Country> get filtered {
    final q = _query.trim().toLowerCase();

    final list = _countries.where((c) {
      final matchQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q);
      final matchRegion = _region == null || c.region == _region;
      return matchQuery && matchRegion;
    }).toList();

    switch (_sortBy) {
      case SortBy.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortBy.population:
        list.sort((a, b) => b.population.compareTo(a.population));
      case SortBy.area:
        list.sort((a, b) => b.area.compareTo(a.area));
    }
    return list;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String? value) {
    _region = value;
    notifyListeners();
  }

  void setSortBy(SortBy value) {
    _sortBy = value;
    notifyListeners();
  }

  // --- Chargement ---

  /// Premier chargement et bouton Réessayer : spinner plein écran.
  Future<void> load() => _fetch(showSpinner: true);

  /// Pull to refresh : la grille reste visible pendant le chargement.
  Future<void> refresh() => _fetch(showSpinner: false);

  Future<void> _fetch({required bool showSpinner}) async {
    if (showSpinner) {
      _status = Status.loading;
      _error = null;
      notifyListeners();
    }

    try {
      _countries = await _service.fetchAll();
      _status = Status.done;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
      _canRetry = e.canRetry;
      _status = Status.error;
    } catch (e) {
      debugPrint('Erreur inattendue : $e');
      _error = 'Erreur inattendue. Réessaie.';
      _canRetry = true;
      _status = Status.error;
    }

    notifyListeners();
  }
}