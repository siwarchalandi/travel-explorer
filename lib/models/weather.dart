class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
  });

  final double temperature; // °C
  final double windSpeed; // km/h
  final int code; // code météo WMO

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      // (x as num).toDouble() : l'API peut renvoyer 21 (int) ou 21.4 (double)
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
    );
  }

  /// Texte lisible à partir du code WMO.
  String get description => switch (code) {
        0 => 'Ciel dégagé',
        1 || 2 => 'Peu nuageux',
        3 => 'Couvert',
        45 || 48 => 'Brouillard',
        >= 51 && <= 57 => 'Bruine',
        >= 61 && <= 67 => 'Pluie',
        >= 71 && <= 77 => 'Neige',
        >= 80 && <= 82 => 'Averses',
        85 || 86 => 'Averses de neige',
        >= 95 => 'Orage',
        _ => 'Inconnu',
      };
}