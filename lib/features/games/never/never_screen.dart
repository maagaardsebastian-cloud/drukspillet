import 'dart:math';
import 'package:flutter/material.dart';
import 'never_prompts.dart';

class NeverHaveIEverScreen extends StatefulWidget {
  const NeverHaveIEverScreen({super.key});

  @override
  State<NeverHaveIEverScreen> createState() => _NeverHaveIEverScreenState();
}

class _NeverHaveIEverScreenState extends State<NeverHaveIEverScreen> {
  final Random _rand = Random();

  late List<String> _order; // shufflet rækkefølge
  int _pos = 0;
  String? _current;

  @override
  void initState() {
    super.initState();
    _reshuffle();
  }

  void _reshuffle() {
    _order = List<String>.from(neverPrompts);
    _order.shuffle(_rand);
    _pos = 0;
    // _current = null; // hvis du vil starte helt “tom”
  }

  void _next() {
    if (_order.isEmpty) return;
    final prompt = _order[_pos];
    setState(() {
      _current = prompt;
      _pos++;
      if (_pos >= _order.length) {
        _reshuffle();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bunken er blandet igen')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jeg har aldrig')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Card(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _current ?? 'Tryk på knappen for at starte',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _next,
              child: const Text('Næste'),
            ),
            const SizedBox(height: 8),
            Text(
              'Regel: Hvis du har gjort det – tag en slurk. Drik ansvarligt.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
