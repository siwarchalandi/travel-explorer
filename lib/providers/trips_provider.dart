import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';

  final List<Trip> _trips = [];

  List<Trip> get trips => List.unmodifiable(_trips);

  /// Relit les voyages sauvegardés (appelé une fois au démarrage).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        _trips
          ..clear()
          ..addAll(list.map((e) => Trip.fromJson(e as Map<String, dynamic>)));
        _sort();
      } catch (e) {
        debugPrint('Sauvegarde des voyages illisible : $e');
      }
    }
    notifyListeners();
  }

  Future<void> add(Trip trip) async {
    _trips.add(trip);
    _sort();
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
  }

  void _sort() => _trips.sort((a, b) => a.start.compareTo(b.start));

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_trips.map((t) => t.toJson()).toList()),
    );
  }
}