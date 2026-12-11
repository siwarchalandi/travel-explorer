import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key, required this.country});

  final Country country;

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  // Le controller vit dans le State (état local du formulaire)
  final _notes = TextEditingController();
  DateTimeRange? _dates;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
      initialDateRange: _dates,
    );
    if (picked != null) setState(() => _dates = picked);
  }

  void _save() {
    final dates = _dates;
    if (dates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisis les dates du voyage.')),
      );
      return;
    }

    context.read<TripsProvider>().add(
          Trip(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            countryCode: widget.country.code,
            start: dates.start,
            end: dates.end,
            notes: _notes.text.trim(),
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Voyage vers ${widget.country.name} enregistré !')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.country;
    final dates = _dates;

    return Scaffold(
      appBar: AppBar(title: const Text('Planifier un voyage')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Image.network(
              c.flagUrl,
              width: 56,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stack) => const Icon(Icons.flag),
            ),
            title: Text(
              c.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(c.capital),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.date_range),
            label: Text(
              dates == null
                  ? 'Choisir les dates'
                  : '${Trip.formatDate(dates.start)} → ${Trip.formatDate(dates.end)}',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Hôtel, activités, budget…',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}