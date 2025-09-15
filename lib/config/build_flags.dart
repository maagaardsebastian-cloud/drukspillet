// lib/config/build_flags.dart
/// Build-flags styret fra --dart-define.
/// Brug: flutter build ... --dart-define=NO_PAYWALL=true
class BuildFlags {
  static const bool noPaywall = bool.fromEnvironment(
    'NO_PAYWALL',
    defaultValue: false,
  );
}
