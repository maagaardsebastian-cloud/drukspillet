// lib/providers/session_provider.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player.dart';

const _playersPrefsKey = 'players_v1';

final playersProvider =
    StateNotifierProvider<PlayersNotifier, List<Player>>((ref) {
  return PlayersNotifier();
});

class PlayersNotifier extends StateNotifier<List<Player>> {
  PlayersNotifier() : super(const []) {
    _load(); // hent gemt lobby ved opstart
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_playersPrefsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .map((m) => Player(id: m['id'] as String, name: m['name'] as String))
          .toList(growable: false);
      state = list;
    } catch (_) {
      // ignorer korrupt/ukendt format
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final data =
        state.map((p) => <String, String>{'id': p.id, 'name': p.name}).toList();
    await prefs.setString(_playersPrefsKey, jsonEncode(data));
  }

  void add(String name) {
    final n = name.trim();
    if (n.isEmpty) return;
    state = [
      ...state,
      Player(id: DateTime.now().microsecondsSinceEpoch.toString(), name: n),
    ];
    _save();
  }

  void remove(String id) {
    state = state.where((p) => p.id != id).toList(growable: false);
    _save();
  }

  void clear() {
    state = const [];
    _save();
  }

  // Valgfri: rename hvis du får brug for at redigere navne
  void rename(String id, String newName) {
    final n = newName.trim();
    if (n.isEmpty) return;
    state = [
      for (final p in state)
        if (p.id == id) Player(id: p.id, name: n) else p
    ];
    _save();
  }
}

final randomPlayerProvider = Provider<Player?>((ref) {
  final list = ref.watch(playersProvider);
  if (list.isEmpty) return null;
  return list[Random().nextInt(list.length)];
});
