class Country {
  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.area,
    required this.lat,
    required this.lng,
    this.currencyCode,
  });

  final String name;
  final String code; // ex : "TN"
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final double area; // km²
  final double lat;
  final double lng;
  final String? currencyCode; // ex : "TND" (peut manquer)

  factory Country.fromJson(Map<String, dynamic> json) {
    final names = json['names'] as Map<String, dynamic>? ?? {};
    final codes = json['codes'] as Map<String, dynamic>? ?? {};
    final flag = json['flag'] as Map<String, dynamic>? ?? {};
    final capitals = json['capitals'] as List? ?? [];
    final coords = json['coordinates'] as Map<String, dynamic>? ?? {};
    final currencies = json['currencies'] as List? ?? [];
    final area = json['area'] as Map<String, dynamic>? ?? {};

    final code = (codes['alpha_2'] as String? ?? '').toUpperCase();
    final png = flag['url_png'] as String? ?? '';

    return Country(
      name: names['common'] as String? ?? 'Unknown',
      code: code,
      // Toujours la petite taille (w320) : plus léger, moins de refus du serveur
      flagUrl: png.isNotEmpty
          ? png.replaceFirst('/w640/', '/w320/')
          : 'https://flags.restcountries.com/v5/w320/${code.toLowerCase()}.png',
      capital: capitals.isNotEmpty
          ? (capitals.first['name'] as String? ?? '—')
          : '—',
      region: json['region'] as String? ?? 'Unknown',
      population: (json['population'] as num? ?? 0).toInt(),
      area: (area['kilometers'] as num? ?? 0).toDouble(),
      lat: (coords['lat'] as num? ?? 0).toDouble(),
      lng: (coords['lng'] as num? ?? 0).toDouble(),
      currencyCode: currencies.isNotEmpty
          ? currencies.first['code'] as String?
          : null,
    );
  }
}