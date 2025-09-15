import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/prompt.dart';
import '../../../models/player.dart';
import '../../../providers/session_provider.dart'; // playersProvider
import '../../../services/content_service.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final List<Prompt> _deck = []; // tilbageværende kategorier
  final List<Prompt> _discard = []; // brugte kategorier
  Prompt? _current;

  int _currentPlayerIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await contentService.loadCategoriesDA();
    all.shuffle(Random());
    setState(() {
      _deck
        ..clear()
        ..addAll(all);
      _discard.clear();
      _current = null;
      _currentPlayerIndex = 0;
    });
  }

  void _drawNext(List<Player> players) {
    if (_deck.isEmpty) {
      _askReshuffle(players);
      return;
    }
    setState(() {
      _current = _deck.removeLast();
      _discard.add(_current!);

      // Skift tur kun hvis der ER spillere
      if (players.isNotEmpty) {
        _currentPlayerIndex = (_currentPlayerIndex + 1) % players.length;
      }
    });
  }

  Future<void> _askReshuffle(List<Player> players) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Intet mere tilbage'),
        content: const Text(
          'Du har været igennem alle kategorier. Vil du blande og fortsætte?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Nej'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bland igen'),
          ),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        _deck
          ..clear()
          ..addAll(_discard);
        _discard.clear();
        _deck.shuffle(Random());
      });
      _drawNext(players);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Player> players = ref.watch(playersProvider);
    final remaining = _deck.length;
    final currentPlayer =
        players.isNotEmpty ? players[_currentPlayerIndex].name : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Kategorier')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (currentPlayer != null)
              Text(
                'Tur: $currentPlayer',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'Tip: Du kan spille uden spillere – tilføj dem i lobbyen for at få en “tur”-visning.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).hintColor),
                ),
              ),
            const SizedBox(height: 6),
            Text('Tilbage: $remaining', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _current?.text ??
                          'Tryk på knappen for at trække en kategori',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    // Altid aktiv – virker også uden spillere
                    onPressed: () => _drawNext(players),
                    child: const Text('Ny kategori (ingen gentagelser)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Skiftes til at nævne noget i kategorien. Tøven/fejl = straf. Drik ansvarligt.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
