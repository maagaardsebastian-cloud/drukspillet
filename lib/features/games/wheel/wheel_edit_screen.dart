import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wheel_provider.dart';

class WheelEditScreen extends ConsumerStatefulWidget {
  const WheelEditScreen({super.key});
  @override
  ConsumerState<WheelEditScreen> createState() => _WheelEditScreenState();
}

class _WheelEditScreenState extends ConsumerState<WheelEditScreen> {
  final TextEditingController _input = TextEditingController();
  bool _canAdd = false;
  bool _hasSaved = false;

  static const _kSavedKey = 'saved_wheel_items';

  @override
  void initState() {
    super.initState();
    _refreshHasSaved();
  }

  Future<void> _refreshHasSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final exists = prefs.getString(_kSavedKey) != null;
    if (mounted) setState(() => _hasSaved = exists);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    ref.read(wheelItemsProvider.notifier).add(text);
    _input.clear();
    setState(() => _canAdd = false);
  }

  Future<void> _saveWheelItems() async {
    final prefs = await SharedPreferences.getInstance();
    final items = ref.read(wheelItemsProvider);
    // Overskriv altid den gamle (vi gemmer kun én version)
    await prefs.setString(_kSavedKey, jsonEncode(items));
    if (!mounted) return;
    setState(() => _hasSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Felter gemt (tidligere gemt erstattet)')),
    );
  }

  Future<void> _loadWheelItems() async {
    // Bekræft først (vi overskriver nuværende liste)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hent gemte felter?'),
        content: const Text(
          'Dette overskriver dine nuværende felter med den senest gemte version.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annullér'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hent'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kSavedKey);
    if (saved == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingen gemt liste fundet')),
      );
      setState(() => _hasSaved = false);
      return;
    }

    final List<dynamic> decoded = jsonDecode(saved);
    final List<String> items = decoded.map((e) => e.toString()).toList();
    ref.read(wheelItemsProvider.notifier).setItems(items);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gemte felter indlæst')),
    );
  }

  void _onMenu(String value) {
    final n = ref.read(wheelItemsProvider.notifier);
    switch (value) {
      case 'restore':
        n.restoreDefaults();
        break;
      case 'clear':
        n.clear();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(wheelItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Redigér Drukhjul'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'restore',
                child: ListTile(
                  leading: Icon(Icons.restore),
                  title: Text('Nulstil til standard'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'clear',
                child: ListTile(
                  leading: Icon(Icons.clear_all),
                  title: Text('Ryd alle'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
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
                    controller: _input,
                    decoration: const InputDecoration(
                      labelText: 'Tilføj felt',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) =>
                        setState(() => _canAdd = v.trim().isNotEmpty),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _canAdd ? _add : null,
                  child: const Text('Tilføj'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Reorder + slet pr. række
            Expanded(
              child: ReorderableListView.builder(
                itemCount: items.length,
                buildDefaultDragHandles: false,
                onReorder: (oldIndex, newIndex) {
                  ref
                      .read(wheelItemsProvider.notifier)
                      .move(oldIndex, newIndex);
                },
                itemBuilder: (context, index) {
                  final text = items[index];
                  return Dismissible(
                    key: ValueKey('wheel_item_$index'),
                    background: Container(color: Colors.redAccent),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) async {
                      ref.read(wheelItemsProvider.notifier).removeAt(index);
                      return true;
                    },
                    child: ListTile(
                      key: ValueKey('tile_$index'),
                      title: Text(text),
                      leading: ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                      trailing: IconButton(
                        tooltip: 'Fjern',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(wheelItemsProvider.notifier)
                            .removeAt(index),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // Gem / Hent side om side
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveWheelItems,
                    icon: const Icon(Icons.save),
                    label: const Text('Gem felter'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _hasSaved ? _loadWheelItems : null,
                    icon: const Icon(Icons.download),
                    label: const Text('Hent felter'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.check),
                label: const Text('Tilbage til hjulet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
