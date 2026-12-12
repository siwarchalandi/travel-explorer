import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/countries_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/explore_screen.dart';

void main() {
  runApp(
    // Les providers sont AU-DESSUS de MaterialApp : disponibles sur tous les écrans
    MultiProvider(
      providers: [
        // ..load() : chargé une seule fois, à la création
        ChangeNotifierProvider(create: (_) => CountriesProvider()..load()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(create: (_) => TripsProvider()..load()),
      ],
      child: const TravelApp(),
    ),
  );
}

class TravelApp extends StatelessWidget {
  const TravelApp({super.key});

  // Mes couleurs : rouge vif + rose bébé
  static const _red = Color(0xFFE8132B); // rouge vif
  static const _babyPink = Color(0xFFFFE6EE); // rose bébé très clair

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _red,
      primary: _red,
      secondary: _red,
      surface: _babyPink,
    );

    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: _babyPink, // fond rose derrière les cartes

        // Barre du haut rouge, texte et icônes blancs
        appBarTheme: const AppBarTheme(
          backgroundColor: _red,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        // Cartes blanches arrondies
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 3,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        // Boutons principaux rouges
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // Puces de région : rouges quand sélectionnées, blanches sinon
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white,
          selectedColor: _red,
          checkmarkColor: Colors.white,
          secondaryLabelStyle: const TextStyle(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        // Barre de recherche blanche et arrondie
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),

        // Badge des favoris : blanc avec chiffre rouge (visible sur le rouge)
        badgeTheme: const BadgeThemeData(
          backgroundColor: Colors.white,
          textColor: _red,
        ),

        // Onglets de My Trips : blancs sur la barre rouge
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      // Sur Chrome : autoriser le glisser à la souris (pull to refresh)
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      home: const ExploreScreen(),
    );
  }
}