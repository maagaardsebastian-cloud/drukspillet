import 'package:flutter/material.dart';

/// Ekstra tema-værdier vi bruger i appen (til glas, badges og flise-gradienter)
@immutable
class AppThemeExt extends ThemeExtension<AppThemeExt> {
  final Color badgeBg;
  final Color badgeText;
  final Color glassSurface;
  final Color glassBorder;
  final Color tileGradStart;
  final Color tileGradEnd;
  final Color particleGlow;
  final Color particleCore;

  const AppThemeExt({
    required this.badgeBg,
    required this.badgeText,
    required this.glassSurface,
    required this.glassBorder,
    required this.tileGradStart,
    required this.tileGradEnd,
    required this.particleGlow,
    required this.particleCore,
  });

  @override
  AppThemeExt copyWith({
    Color? badgeBg,
    Color? badgeText,
    Color? glassSurface,
    Color? glassBorder,
    Color? tileGradStart,
    Color? tileGradEnd,
    Color? particleGlow,
    Color? particleCore,
  }) {
    return AppThemeExt(
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      tileGradStart: tileGradStart ?? this.tileGradStart,
      tileGradEnd: tileGradEnd ?? this.tileGradEnd,
      particleGlow: particleGlow ?? this.particleGlow,
      particleCore: particleCore ?? this.particleCore,
    );
  }

  @override
  AppThemeExt lerp(ThemeExtension<AppThemeExt>? other, double t) {
    if (other is! AppThemeExt) return this;
    return AppThemeExt(
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      tileGradStart: Color.lerp(tileGradStart, other.tileGradStart, t)!,
      tileGradEnd: Color.lerp(tileGradEnd, other.tileGradEnd, t)!,
      particleGlow: Color.lerp(particleGlow, other.particleGlow, t)!,
      particleCore: Color.lerp(particleCore, other.particleCore, t)!,
    );
  }
}

/// (valgfri) lys – du tvinger stadig mørk i app.dart med ThemeMode.dark
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF2563EB),
    brightness: Brightness.light,
  ),
);

/// Din faste mørkeblå stil (som på dit screenshot)
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,

  // Basal farvepalet
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF2563EB), // klar blå
    brightness: Brightness.dark,
    surface: const Color(0xFF0D1B2A), // dyb navy til flader
    background: const Color(0xFF0D1B2A),
  ),

  // Mørk, dyb blå baggrund overalt
  scaffoldBackgroundColor: const Color.fromARGB(255, 27, 36, 66),

  // AppBar – intens blå med hvid tekst
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1E3A8A), // royal/navy blue
    foregroundColor: Colors.white,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  ),

  // Fyldte knapper
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 24, 41, 80), // blå primær
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  ),

  // Tekstknapper
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: const Color(0xFF60A5FA), // lysere blå link
      textStyle: const TextStyle(fontWeight: FontWeight.bold),
    ),
  ),

  // Kort / glasplader
  // Brug CardThemeData (matcher din Flutter-version som forventer *Data*)
  cardTheme: const CardThemeData(
    color: Color(0xFF1B263B), // mørk blå-grå "glas"
    elevation: 4,
    margin: EdgeInsets.all(8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),

  // Badges
  badgeTheme: const BadgeThemeData(
    backgroundColor: Color(0xFFFF4D72),
    textColor: Colors.white,
  ),

  // Ekstra farver til dine egne widgets (HomeScreen m.m.)
  extensions: const [
    AppThemeExt(
      badgeBg: Color(0xFFFF4D72),
      badgeText: Colors.white,

      // semitransparent “glas” til bokse på mørk baggrund
      glassSurface: Color(0xC61B263B), // ~78% opak mørk glas
      glassBorder: Color(0x14FFFFFF), // ~8% hvid kant

      // Flise-gradient (ren blå → mørkere blå)
      tileGradStart: Color(0xFF2F5CE4), // stærk blå
      tileGradEnd: Color(0xFF1B3DA8), // mørkere blå

      // Partikler i headeren
      particleGlow: Color(0x66FFFFFF), // 40% hvid glød
      particleCore: Color(0xCCFFFFFF), // 80% hvid prik
    ),
  ],
);
