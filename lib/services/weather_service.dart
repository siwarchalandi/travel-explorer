import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';

class WeatherService {
  /// Météo actuelle à partir des coordonnées du pays.
  Future<Weather> fetch(double lat, double lng) async {
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lng',
      'current': 'temperature_2m,weather_code,wind_speed_10m',
    });

    final http.Response res;
    try {
      res = await http.get(url).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw ApiException('La météo met trop de temps à répondre.');
    } on http.ClientException {
      throw ApiException('Pas de connexion internet.');
    }

    if (res.statusCode != 200) {
      throw ApiException('Météo indisponible (${res.statusCode}).');
    }

    return Weather.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}