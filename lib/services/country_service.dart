import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';

class CountryService {
  // La clé arrive au lancement (--dart-define), jamais écrite dans le code
  static const _apiKey = String.fromEnvironment('RC_API_KEY');

  static const _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,'
      'population,currencies,coordinates,area.kilometers';

  /// Charge tous les pays, 100 par page (offset 0, 100, 200).
  Future<List<Country>> fetchAll() async {
    if (_apiKey.isEmpty) {
      throw ApiException(
        'Clé API manquante. Lance avec --dart-define-from-file=env.json',
        canRetry: false,
      );
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    while (more && offset < 300) { // limite de sécurité
      final url = Uri.https('api.restcountries.com', '/countries/v5', {
        'limit': '100',
        'offset': '$offset',
        'response_fields': _fields,
      });

      final http.Response res;
      try {
        res = await http
            .get(url, headers: {'Authorization': 'Bearer $_apiKey'})
            .timeout(const Duration(seconds: 15));
      } on TimeoutException {
        throw ApiException('Le serveur est trop lent. Réessaie.');
      } on http.ClientException {
        throw ApiException('Pas de connexion internet.');
      }

      _check(res);

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>;
      final objects = data['objects'] as List;

      for (final o in objects) {
        final c = Country.fromJson(o as Map<String, dynamic>);
        if (c.code.isNotEmpty) countries.add(c); // on écarte les pays sans code
      }

      final meta = data['meta'] as Map<String, dynamic>;
      more = meta['more'] == true;
      offset += 100;
    }

    if (countries.isEmpty) {
      throw ApiException('Aucun pays reçu.');
    }
    countries.sort((a, b) => a.name.compareTo(b.name));
    return countries;
  }

  /// Transforme le code HTTP en message clair.
  void _check(http.Response res) {
    switch (res.statusCode) {
      case 200:
        return;
      case 401 || 403:
        throw ApiException('Problème de clé API (invalide ou refusée).',
            canRetry: false);
      case 429:
        throw ApiException('Quota mensuel atteint.', canRetry: false);
      case >= 500:
        throw ApiException('Le serveur ne répond pas. Réessaie plus tard.');
      default:
        throw ApiException('Erreur inattendue (${res.statusCode}).',
            canRetry: false);
    }
  }
}