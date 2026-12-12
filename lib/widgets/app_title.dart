import 'package:flutter/material.dart';

/// Titre stylé : avion + "Travel" en gras blanc + "Explorer" fin rose clair.
class AppTitle extends StatelessWidget {
  const AppTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.flight, color: Colors.white, size: 24),
        SizedBox(width: 8),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Travel ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              TextSpan(
                text: 'Explorer',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFFFE6EE), // rose bébé
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}