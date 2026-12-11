import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

enum Status { loading, error, done }

class CountriesProvider extends ChangeNotifier {
  final _service = CountryService();

  Status _status = Status.loading;
  List<Country> _countries = [];
  String? _error;
  bool _canRetry = true;

  Status get status => _status;
  List<Country> get countries => _countries;
  String? get error => _error;
  bool get canRetry => _canRetry;

  /// Charge la liste. Appelé UNE fois au démarrage (dans main.dart),
  /// puis par le bouton Réessayer.
  Future<void> load() async {
    _status = Status.loading;
    _error = null;
    notifyListeners();

    try {
      _countries = await _service.fetchAll();
      _status = Status.done;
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