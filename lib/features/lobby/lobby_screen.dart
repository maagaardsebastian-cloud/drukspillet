import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/session_provider.dart';

class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({super.key});
  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lobby – spillere'),
        actions: [
          IconButton(
            tooltip: 'Ryd lobby',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => ref.read(playersProvider.notifier).clear(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Spillernavn',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Tilføj'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: players
                  .map((p) => InputChip(
                        label: Text(p.name),
                        onDeleted: () =>
                            ref.read(playersProvider.notifier).remove(p.id),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _add() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    ref.read(playersProvider.notifier).add(t);
    _controller.clear();
  }
}
