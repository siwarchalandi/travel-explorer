import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../widgets/error_view.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se reconstruit à chaque notifyListeners()
    final p = context.watch<CountriesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Travel Explorer')),
      body: switch (p.status) {
        Status.loading => const Center(child: CircularProgressIndicator()),
        Status.error => ErrorView(
          message: p.error ?? 'Erreur',
          // read : dans un callback, on agit sans écouter
          onRetry: p.canRetry
              ? () => context.read<CountriesProvider>().load()
              : null,
        ),
        // Liste provisoire : remplacée par la grille à l'étape 4
        Status.done => ListView.builder(
          itemCount: p.countries.length,
          itemBuilder: (context, i) {
            final c = p.countries[i];
            return ListTile(
              leading: Image.network(
                c.flagUrl,
                width: 40,
                // Web : si le serveur refuse (CORS), afficher via <img>
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (context, error, stack) {
                  debugPrint('Drapeau KO : ${c.name} → ${c.flagUrl} | $error');
                  return const Icon(Icons.flag);
                },
              ),
              title: Text(c.name),
              subtitle: Text(c.capital),
            );
          },
        ),
      },
    );
  }
}
