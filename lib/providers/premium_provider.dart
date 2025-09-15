// lib/providers/premium_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/build_flags.dart';

final premiumProvider = StateNotifierProvider<PremiumNotifier, bool>((ref) {
  return PremiumNotifier();
});

/// Bruges af paywall til "X/luk for denne session"
final paywallDismissedProvider = StateProvider<bool>((ref) => false);

class PremiumNotifier extends StateNotifier<bool> {
  static const _kKey = 'premium_active';

  /// Hvis NO_PAYWALL er true, starter vi **synkront** som premium.
  PremiumNotifier() : super(BuildFlags.noPaywall ? true : false) {
    if (!BuildFlags.noPaywall) {
      _load();
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_kKey) ?? false;
  }

  Future<void> activate() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKey, true);
  }

  Future<void> deactivate() async {
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKey, false);
  }

  /// Din “hemmelige kode” ender også bare her
  Future<void> grantForever() => activate();
}
