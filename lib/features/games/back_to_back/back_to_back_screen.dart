// lib/features/games/back_to_back/back_to_back_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers/session_provider.dart' as sess;
import 'back_to_back_prompts.dart';

class BackToBackScreen extends ConsumerStatefulWidget {
  const BackToBackScreen({super.key});

  @override
  ConsumerState<BackToBackScreen> createState() => _BackToBackScreenState();
}

enum _Mode { selectPair, playing }

class _BackToBackScreenState extends ConsumerState<BackToBackScreen> {
  final Random _rng = Random();

  _Mode _mode = _Mode.selectPair;

  // Valgt par (2 spillere)
  List<dynamic> _pair = [];

  // Kort/orden for spørgsmål (uden gentagelser før reshuffle)
  late List<String> _order;
  int _index = 0;

  // Antal spørgsmål for nuværende par
  int _countForPair = 0;

  String? _current;

  @override
  void initState() {
    super.initState();
    _reshuffleDeck();
  }

  void _reshuffleDeck() {
    _order = List<String>.from(backToBackPrompts);
    _order.shuffle(_rng);
    _index = 0;
  }

  void _resetAll() {
    setState(() {
      _mode = _Mode.selectPair;
      _pair.clear();
      _current = null;
      _countForPair = 0;
      _reshuffleDeck();
    });
  }

  void _startWithRandomPair(List players) {
    if (players.length < 2) return;
    final shuffled = List.from(players)..shuffle(_rng);
    setState(() {
      _pair = shuffled.take(2).toList();
      _mode = _Mode.playing;
      _current = null;
      _countForPair = 0;
      _reshuffleDeck();
    });
  }

  void _startWithSelectedPair() {
    if (_pair.length != 2) return;
    setState(() {
      _mode = _Mode.playing;
      _current = null;
      _countForPair = 0;
      _reshuffleDeck();
    });
  }

  void _nextQuestion() async {
    if (_pair.length != 2) return;

    if (_index >= _order.length) {
      _reshuffleDeck();
    }
    final template = _order[_index++];
    final rendered = _render(template);

    setState(() {
      _current = rendered;
      _countForPair++;
    });

    if (_countForPair >= 20) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      _showAfterTwentyDialog();
    }
  }

  String _nameOf(dynamic p) => (p as dynamic).name as String;

  // Erstat {p1}/{p2} med det valgte par – ellers vis “Hvem af jer…?” normal
  String _render(String template) {
    final p1 = _nameOf(_pair[0]);
    final p2 = _nameOf(_pair[1]);
    return template.replaceAll('{p1}', p1).replaceAll('{p2}', p2);
  }

  Future<void> _showAfterTwentyDialog() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('20 spørgsmål nået'),
        content: const Text(
            'Vil I fortsætte med samme par eller starte forfra med et nyt par?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'new'),
            child: const Text('Vælg nyt par'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'continue'),
            child: const Text('Fortsæt'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (choice == 'new') {
      setState(() {
        _mode = _Mode.selectPair;
        _pair.clear();
        _current = null;
        _countForPair = 0;
      });
    } else if (choice == 'continue') {
      setState(() {
        _countForPair = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(sess.playersProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ryg mod ryg'),
        actions: [
          if (_mode == _Mode.playing)
            TextButton.icon(
              onPressed: _resetAll,
              icon: const Icon(Icons.stop, size: 18),
              label: const Text('Stop spillet'),
              style: TextButton.styleFrom(
                foregroundColor: cs.onPrimaryContainer,
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _mode == _Mode.selectPair
            ? _buildSelectPair(players)
            : _buildPlay(cs),
      ),
    );
  }

  Widget _buildSelectPair(List players) {
    if (players.length < 2) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.group_off, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Du skal have mindst 2 spillere i lobbyen.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => context.push('/lobby'),
              icon: const Icon(Icons.edit),
              label: const Text('Gå til lobby'),
            ),
          ],
        ),
      );
    }

    // Simpel multi‑select (max 2)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Vælg to spillere eller lad appen vælge for jer.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: players.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, i) {
              final p = players[i];
              final selected = _pair.contains(p);
              return ListTile(
                selected: selected,
                onTap: () {
                  setState(() {
                    if (selected) {
                      _pair.remove(p);
                    } else {
                      if (_pair.length < 2) {
                        _pair.add(p);
                      }
                    }
                  });
                },
                leading: CircleAvatar(
                  child: Text(_nameOf(p).substring(0, 1).toUpperCase()),
                ),
                title: Text(_nameOf(p)),
                trailing: selected
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.circle_outlined),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _startWithRandomPair(players),
                icon: const Icon(Icons.casino),
                label: const Text('Tilfældige 2'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _pair.length == 2 ? _startWithSelectedPair : null,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlay(ColorScheme cs) {
    final p1 = _nameOf(_pair[0]);
    final p2 = _nameOf(_pair[1]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hvem spiller
        Card(
          elevation: 0,
          color: cs.surfaceContainerHighest.withOpacity(0.4),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.people),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$p1   vs   $p2',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Chip(
                  label: Text('Spørgsmål: $_countForPair / 20'),
                  side: BorderSide.none,
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Selve spørgsmålet
        Expanded(
          child: Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            color: cs.surfaceContainerHighest.withOpacity(0.4),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _current ?? 'Tryk “Næste spørgsmål” for at begynde ✨',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Knapper: Næste + Vælg nyt par
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _mode = _Mode.selectPair;
                    _current = null;
                    _countForPair = 0;
                    _pair.clear();
                  });
                },
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Vælg nyt par'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _nextQuestion,
                icon: const Icon(Icons.navigate_next),
                label: const Text('Næste spørgsmål'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
