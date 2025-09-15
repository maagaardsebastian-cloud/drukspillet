import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final wheelItemsProvider =
    StateNotifierProvider<WheelItemsNotifier, List<String>>((ref) {
  return WheelItemsNotifier();
});

class WheelItemsNotifier extends StateNotifier<List<String>> {
  WheelItemsNotifier()
      : super(const [
          'Drik 1 slurk',
          'Drik 2 slurke',
          'Giv 1 slurk',
          'Giv 2 slurke',
          'Alle piger drikker',
          'Alle drenge drikker',
        ]);

  static const _kSavedKey = 'wheel_items_saved';
  void setItems(List<String> items) {
    state = items;
  }

  // -------- Basis handling --------
  void add(String item) {
    final s = item.trim();
    if (s.isEmpty) return;
    state = [...state, s];
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    final copy = [...state]..removeAt(index);
    state = copy;
  }

  void clear() {
    state = [];
  }

  void restoreDefaults() {
    state = const [
      'Drik 1 slurk',
      'Drik 2 slurke',
      'Giv 1 slurk',
      'Giv 2 slurke',
      'Alle piger drikker',
      'Alle drenge drikker',
    ];
  }

  void move(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final copy = [...state];
    final item = copy.removeAt(oldIndex);
    copy.insert(newIndex, item);
    state = copy;
  }

  // -------- Gem / Hent (manuel) --------

  /// Gemmer den AKTUELLE liste som "den gemte version" (overskriver altid gammel).
  Future<void> saveCurrentAsSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kSavedKey, state);
  }

  /// Returnerer den gemte version (eller null hvis der ikke findes en).
  Future<List<String>?> getSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kSavedKey);
    return list;
  }

  /// Har vi en gemt version liggende?
  Future<bool> hasSaved() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_kSavedKey);
  }

  /// Loader den gemte version og gør den til den AKTUELLE liste.
  /// Returnerer true hvis det lykkedes (false hvis der ikke fandtes nogen).
  Future<bool> loadSavedIntoCurrent() async {
    final list = await getSaved();
    if (list == null) return false;
    state = List<String>.from(list);
    return true;
  }

  /// (Valgfri) Slet gemt version
  Future<void> deleteSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSavedKey);
  }
}
