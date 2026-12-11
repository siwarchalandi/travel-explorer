import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';

/// Twist personnel : deviner le pays à partir de son drapeau.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _totalQuestions = 10;
  final _random = Random();

  // État LOCAL du quiz : il ne sert qu'à cet écran → setState suffit
  late List<Country> _all;
  late Country _answer;
  late List<Country> _options;
  int _questionNumber = 1;
  int _score = 0;
  Country? _selected; // null = pas encore répondu
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // read : on prend la liste déjà chargée, aucun appel API
    _all = context.read<CountriesProvider>().countries;
    if (_all.length >= 4) _newQuestion();
  }

  /// Choisit 4 pays au hasard, dont 1 bonne réponse.
  void _newQuestion() {
    final shuffled = [..._all]..shuffle(_random);
    _options = shuffled.take(4).toList();
    _answer = _options[_random.nextInt(4)];
    _selected = null;
  }

  void _choose(Country c) {
    if (_selected != null) return; // déjà répondu
    setState(() {
      _selected = c;
      if (c.code == _answer.code) _score++;
    });
  }

  void _next() {
    setState(() {
      if (_questionNumber == _totalQuestions) {
        _finished = true;
      } else {
        _questionNumber++;
        _newQuestion();
      }
    });
  }

  void _restart() {
    setState(() {
      _questionNumber = 1;
      _score = 0;
      _finished = false;
      _newQuestion();
    });
  }

  /// Vert = bonne réponse, rouge = mauvais choix, null = couleur normale.
  Color? _colorFor(Country c) {
    if (_selected == null) return null;
    if (c.code == _answer.code) return Colors.green;
    if (c.code == _selected!.code) return Colors.red;
    return null;
  }

  String get _finalMessage {
    if (_score >= 8) return 'Excellent, tu es un vrai globe-trotter !';
    if (_score >= 5) return 'Pas mal ! Encore un peu d\'entraînement.';
    return 'Continue à explorer le monde !';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Quiz')),
      body: _all.length < 4
          ? const Center(child: Text('Pas assez de pays chargés pour le quiz.'))
          : _finished
              ? _buildResult()
              : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    final answered = _selected != null;
    final correct = answered && _selected!.code == _answer.code;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Text(
                  'Question $_questionNumber / $_totalQuestions',
                  style: const TextStyle(color: Colors.grey),
                ),
                const Spacer(),
                Text(
                  'Score : $_score',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: _questionNumber / _totalQuestions),
            const SizedBox(height: 24),
            const Text(
              'À quel pays appartient ce drapeau ?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 280,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 3 / 2,
                    child: Image.network(
                      _answer.flagUrl,
                      key: ValueKey(_answer.code), // nouvelle image à chaque question
                      fit: BoxFit.cover,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (context, error, stack) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.flag, size: 64, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Les 4 réponses
            for (final c in _options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _colorFor(c),
                    ),
                    onPressed: () => _choose(c),
                    child: Text(c.name, textAlign: TextAlign.center),
                  ),
                ),
              ),

            // Après la réponse : message + bouton suivant
            if (answered) ...[
              const SizedBox(height: 8),
              Text(
                correct
                    ? '✅ Bravo !'
                    : '❌ C\'était ${_answer.name} (capitale : ${_answer.capital})',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _next,
                child: Text(
                  _questionNumber == _totalQuestions
                      ? 'Voir le résultat'
                      : 'Question suivante',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('Score final', style: TextStyle(fontSize: 20)),
            Text(
              '$_score / $_totalQuestions',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_finalMessage, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: const Text('Rejouer'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Retour à l\'exploration'),
            ),
          ],
        ),
      ),
    );
  }
}