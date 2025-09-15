// lib/features/home/home_screen.dart
import 'dart:math';
import 'dart:math' as math show sin; // undgå navnekonflikt
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../providers/session_provider.dart';
import '../../providers/premium_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playersProvider);
    final hasPlayers = players.isNotEmpty;
    final cs = Theme.of(context).colorScheme;
    final ext = _extOrFallback(context); // <- robust i stedet for "!"

    // ---- PAYWALL FAILSAFE ----
    final isPremium = ref.watch(premiumProvider);
    final dismissed = ref.watch(paywallDismissedProvider);
    if (!isPremium && !dismissed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/paywall');
      });
    }
    // --------------------------

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: _ParticleField(
                  glow: ext.particleGlow, core: ext.particleCore),
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 85,
                backgroundColor: cs.primary,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: const EdgeInsets.only(bottom: 6),
                  title: Image.asset('assets/images/logo.png', height: 42),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cs.primary.withOpacity(0.96),
                          cs.primaryContainer.withOpacity(0.88),
                        ],
                      ),
                    ),
                    child: CustomPaint(
                      painter: _ConfettiPainter(cs.secondary, density: 55),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                sliver: SliverList.list(
                  children: [
                    _glassCard(
                      context,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.group, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hasPlayers
                                      ? 'Spillere'
                                      : 'Ingen spillere endnu',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hasPlayers
                                      ? players.map((p) => p.name).join(', ')
                                      : 'Tryk på “Redigér spillere” for at tilføje',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            onPressed: () => context.push('/lobby'),
                            icon: const Icon(Icons.edit, size: 18),
                            label: Text(hasPlayers ? 'Redigér' : 'Tilføj'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _gameTile(
                      context,
                      title: 'Party Mix',
                      subtitle:
                          'Blandede statements, challenges og jeg har aldrig – med spillernavne',
                      icon: Icons.celebration,
                      onTap: () => context.push('/game/party'),
                      badge: const _TileBadge(label: 'NYT!', emoji: '🔥'),
                    ),
                    _gameTile(
                      context,
                      title: 'Drukhjul',
                      subtitle: 'Drej hjulet og udfør udfordringen!',
                      icon: Icons.rotate_right,
                      onTap: () => context.push('/game/wheel'),
                    ),
                    _gameTile(
                      context,
                      title: 'Ryg mod ryg',
                      subtitle:
                          'Vælg/udpeg to spillere og svar “Hvem af jer…?”',
                      icon: Icons.record_voice_over,
                      onTap: () => context.go('/game/back-to-back'),
                    ),
                    _gameTile(
                      context,
                      title: 'Kategorier',
                      subtitle: 'Nævn ting i kategorien – tøver du, drik! ',
                      icon: Icons.category,
                      onTap: () => context.push('/game/categories'),
                    ),
                    _gameTile(
                      context,
                      title: 'Terninger',
                      subtitle: 'Rul 1–10 terninger med animation.',
                      icon: Icons.casino,
                      onTap: () => context.push('/game/dice'),
                    ),
                    _gameTile(
                      context,
                      title: 'Jeg har aldrig',
                      subtitle:
                          'Sig noget du aldrig har gjort – har du gjort det, drik!',
                      icon: Icons.no_accounts,
                      onTap: () => context.push('/game/never'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---- UI helpers ----

  static Widget _glassCard(BuildContext context, {required Widget child}) {
    final ext = _extOrFallback(context);
    return Container(
      decoration: BoxDecoration(
        color: ext.glassSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: ext.glassBorder),
      ),
      padding: const EdgeInsets.all(14),
      child: child,
    );
  }

  static Widget _gameTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Widget? badge,
  }) {
    final cs = Theme.of(context).colorScheme;
    final ext = _extOrFallback(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ext.tileGradStart, ext.tileGradEnd],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: cs.surface.withOpacity(0.92),
                  child: Icon(icon, color: cs.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(subtitle),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            if (badge != null)
              Positioned(
                right: -6,
                top: -8,
                child: badge,
              ),
          ],
        ),
      ),
    );
  }
}

// Diskret konfetti i headeren
class _ConfettiPainter extends CustomPainter {
  final Color color;
  final int density;
  _ConfettiPainter(this.color, {this.density = 55});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random();
    final paint1 = Paint()..color = Colors.white.withOpacity(0.10);
    final paint2 = Paint()..color = color.withOpacity(0.16);

    for (int i = 0; i < density; i++) {
      final dx = rnd.nextDouble() * size.width;
      final dy = rnd.nextDouble() * size.height;
      final r = 1.2 + rnd.nextDouble() * 2.6;
      canvas.drawCircle(Offset(dx, dy), r, i.isEven ? paint1 : paint2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ========
// BADGE
// ========
class _TileBadge extends StatelessWidget {
  final String label;
  final String? emoji;
  const _TileBadge({required this.label, this.emoji});

  @override
  Widget build(BuildContext context) {
    final ext = _extOrFallback(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ext.badgeBg,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
              blurRadius: 10, offset: Offset(0, 4), color: Colors.black26),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 12)),
          if (emoji != null) const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: ext.badgeText,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================
// LETTE PARTIKLER (baggrund)
// ======================
class _ParticleField extends StatefulWidget {
  final Color glow; // ydre glød farve
  final Color core; // kerneprik farve
  const _ParticleField({required this.glow, required this.core});

  @override
  State<_ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<_ParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final Random _rng = Random();
  List<_Particle> _particles = const [];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16000),
    )
      ..addListener(_tick)
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _tick() {
    if (_particles.isEmpty) return;
    for (final p in _particles) {
      p.x += p.vx / 60.0 * p.speed;
      p.y += p.vy / 60.0 * p.speed;

      if (p.x < -12) p.x = p.maxW + 12;
      if (p.x > p.maxW + 12) p.x = -12;
      if (p.y < -12) p.y = p.maxH + 12;
      if (p.y > p.maxH + 12) p.y = -12;

      p.alphaPhase += 0.02 * p.twinkleSpeed;
      p.alpha = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(p.alphaPhase));
    }
    setState(() {});
  }

  void _initParticles(Size size) {
    const density = 0.12;
    final count =
        max(8, (size.width * size.height / 10000.0 * density).round());
    _particles = List.generate(count, (_) {
      final s = 0.9 + _rng.nextDouble() * 3.1;
      final dir = _rng.nextDouble() * 2 * pi;
      return _Particle(
        x: _rng.nextDouble() * size.width,
        y: _rng.nextDouble() * size.height,
        vx: cos(dir),
        vy: sin(dir),
        size: s,
        alpha: 0.6 + _rng.nextDouble() * 0.4,
        alphaPhase: _rng.nextDouble() * 2 * pi,
        twinkleSpeed: 0.6 + _rng.nextDouble() * 1.4,
        speed: 8 + _rng.nextDouble() * 6,
        maxW: size.width,
        maxH: size.height,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sz = Size(constraints.maxWidth, constraints.maxHeight);
        if (_particles.isEmpty) {
          _initParticles(sz);
        } else {
          for (final p in _particles) {
            p.maxW = sz.width;
            p.maxH = sz.height;
          }
        }
        return CustomPaint(
          painter: _ParticlePainter(
            _particles,
            glow: widget.glow,
            core: widget.core,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x, y;
  double vx, vy;
  double size;
  double alpha;
  double alphaPhase;
  double twinkleSpeed;
  double speed;
  double maxW, maxH;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.alpha,
    required this.alphaPhase,
    required this.twinkleSpeed,
    required this.speed,
    required this.maxW,
    required this.maxH,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final Color glow;
  final Color core;
  _ParticlePainter(this.particles, {required this.glow, required this.core});

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()..blendMode = BlendMode.plus;
    for (final p in particles) {
      final rect = Rect.fromCircle(center: Offset(p.x, p.y), radius: p.size);
      final gradient = RadialGradient(
        colors: [glow.withOpacity(p.alpha), glow.withOpacity(0.0)],
      );
      glowPaint.shader = gradient.createShader(rect);
      canvas.drawCircle(Offset(p.x, p.y), p.size * 2, glowPaint);

      final corePaint = Paint()
        ..color = core.withOpacity(min(1.0, p.alpha + 0.2));
      canvas.drawCircle(Offset(p.x, p.y), max(0.5, p.size * 0.45), corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}

// ---- Tema-extension fallback ----
AppThemeExt _extOrFallback(BuildContext context) {
  final ext = Theme.of(context).extension<AppThemeExt>();
  if (ext != null) return ext;

  final cs = Theme.of(context).colorScheme;
  return AppThemeExt(
    badgeBg: const Color(0xFFFF3366),
    badgeText: Colors.white,
    glassSurface: cs.surface.withOpacity(0.95),
    glassBorder: Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withOpacity(0.08)
        : Colors.white.withOpacity(0.06),
    tileGradStart: cs.primary.withOpacity(0.85),
    tileGradEnd: cs.primary.withOpacity(0.55),
    particleGlow: Colors.white.withOpacity(0.5),
    particleCore: Colors.white,
  );
}
