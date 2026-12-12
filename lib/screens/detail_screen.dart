import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../providers/favorites_provider.dart';
import '../services/weather_service.dart';
import '../widgets/error_view.dart';
import 'add_trip_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _weatherService = WeatherService();
  late Future<Weather> _weather;

  @override
  void initState() {
    super.initState();
    // Le Future est créé UNE fois ici, jamais dans build()
    _weather = _loadWeather();
  }

  Future<Weather> _loadWeather() =>
      _weatherService.fetch(widget.country.lat, widget.country.lng);

  void _retry() {
    setState(() => _weather = _loadWeather());
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.country;
    final primary = Theme.of(context).colorScheme.primary;
    // watch : le cœur change dès que le favori change
    final isFav = context.watch<FavoritesProvider>().isFavorite(c.code);

    return Scaffold(
      // AppBar avec flèche retour automatique (NV-01)
      appBar: AppBar(
        title: Text(c.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            // read : dans un callback
            onPressed: () => context.read<FavoritesProvider>().toggle(c.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: Image.network(
                c.flagUrl,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (context, error, stack) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.flag, size: 64, color: Colors.grey),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            c.name,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _InfoRow(icon: Icons.location_city, label: 'Capitale', value: c.capital),
          _InfoRow(icon: Icons.public, label: 'Région', value: c.region),
          _InfoRow(
            icon: Icons.people,
            label: 'Population',
            value: _formatNumber(c.population),
          ),
          _InfoRow(
            icon: Icons.straighten,
            label: 'Superficie',
            value: '${_formatNumber(c.area.round())} km²',
          ),
          _InfoRow(
            icon: Icons.payments,
            label: 'Monnaie',
            value: c.currencyCode ?? '—',
          ),
          const SizedBox(height: 16),

          // Planifier un voyage (PE-01)
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddTripScreen(country: c)),
            ),
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Planifier un voyage'),
          ),
          const SizedBox(height: 20),

          const Text(
            'Météo actuelle',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // 2e API : 3 états (chargement, erreur, données)
          FutureBuilder<Weather>(
            future: _weather,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Card(
                  child: ErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _retry,
                  ),
                );
              }
              final w = snapshot.data!;
              return Card(
                child: ListTile(
                  leading: Icon(_weatherIcon(w.code), size: 40, color: primary),
                  title: Text(
                    '${w.temperature.toStringAsFixed(1)} °C',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${w.description} · Vent ${w.windSpeed.toStringAsFixed(0)} km/h',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 11818618 → "11 818 618"
  String _formatNumber(int n) => n
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');

  IconData _weatherIcon(int code) => switch (code) {
        0 => Icons.wb_sunny,
        1 || 2 || 3 => Icons.cloud,
        45 || 48 => Icons.blur_on,
        >= 71 && <= 77 || 85 || 86 => Icons.ac_unit,
        >= 95 => Icons.thunderstorm,
        >= 51 && <= 82 => Icons.water_drop,
        _ => Icons.wb_cloudy,
      };
}

/// Une ligne d'info : icône + libellé + valeur.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Couleur principale du thème (rouge)
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text('$label : ', style: const TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}