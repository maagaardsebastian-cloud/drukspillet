import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers/session_provider.dart' as sess;
import '../../../app/theme.dart';
import 'widgets/pretty_wheel.dart';
import 'wheel_provider.dart';

class WheelScreen extends ConsumerStatefulWidget {
  const WheelScreen({super.key});

  @override
  ConsumerState<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends ConsumerState<WheelScreen>
    with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  late AnimationController _highlightCtrl;

  double _angle = 0.0;
  bool _spinning = false;
  String? _landedText;

  int _turnIndex = 0;
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finishSpin();
    });

    _highlightCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _highlightCtrl.dispose();
    super.dispose();
  }

  double _wrap(double a) {
    final twoPi = 2 * pi;
    a = a % twoPi;
    if (a < 0) a += twoPi;
    return a;
  }

  int _selectedIndex(List<String> items, double angle) {
    if (items.isEmpty) return 0;
    final slice = (2 * pi) / items.length;
    const eps = 1e-9;
    final phi = _wrap(-angle + eps);
    return (phi / slice).floor() % items.length;
  }

  void _spin(List<String> items) {
    if (_spinning || items.length < 2) return;

    setState(() {
      _spinning = true;
      _landedText = null;
    });

    const eps = 0.0001;
    final randomAngle = eps + _rng.nextDouble() * (2 * pi - 2 * eps);
    final turns = 3 + _rng.nextInt(4); // 3..6
    final start = _angle;
    final target = _angle + turns * 2 * pi + randomAngle;

    final durMs = 1900 + _rng.nextInt(900);
    _ctrl.duration = Duration(milliseconds: durMs);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);

    void tick() {
      final t = _anim.value;
      setState(() {
        _angle = _wrap(start + (target - start) * t);
      });
    }

    _ctrl
      ..removeListener(tick)
      ..reset()
      ..addListener(tick)
      ..forward();
  }

  void _finishSpin() {
    final items = ref.read(wheelItemsProvider);
    if (items.isEmpty) {
      setState(() => _spinning = false);
      return;
    }

    final idx = _selectedIndex(items, _angle);
    final text = items[idx];

    // Næste spiller
    final players = ref.read(sess.playersProvider);
    if (players.isNotEmpty) {
      _turnIndex = (_turnIndex + 1) % players.length;
    }

    setState(() {
      _spinning = false;
      _landedText = text;
    });

    // Start highlight ring
    _highlightCtrl
      ..stop()
      ..reset()
      ..forward();
  }

  void _goEdit() => context.push('/game/wheel/edit');

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(wheelItemsProvider);
    final players = ref.watch(sess.playersProvider);

    final cs = Theme.of(context).colorScheme;
    final ext = Theme.of(context).extension<AppThemeExt>()!;
    final size = MediaQuery.of(context).size.width * 0.9;

    final hasPlayers = players.isNotEmpty;
    final currentPlayer =
        hasPlayers ? players[_turnIndex % players.length].name : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drukhjul'),
        actions: [
          IconButton(
            tooltip: 'Redigér felter',
            onPressed: _spinning ? null : _goEdit,
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: Stack(
        children: [
          // BAGGRUND
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    cs.primary.withOpacity(0.20),
                    cs.primaryContainer.withOpacity(0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.28, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: _ParticleField(
                  glow: ext.particleGlow, core: ext.particleCore),
            ),
          ),

          // INDHOLD
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                if (hasPlayers) ...[
                  Text(
                    'Tur: $currentPlayer',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(
                        child: AnimatedBuilder(
                          animation: _highlightCtrl,
                          builder: (context, _) {
                            return PrettyWheel(
                              items: items.isEmpty
                                  ? const ['Tilføj felter']
                                  : items,
                              angle: _angle,
                              size: size.clamp(240.0, 520.0),
                              showHighlight: _highlightCtrl.isAnimating ||
                                  _highlightCtrl.value > 0,
                              highlightProgress: _highlightCtrl.value,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_landedText != null) ...[
                  AnimatedScale(
                    duration: const Duration(milliseconds: 250),
                    scale: 1.0,
                    child: Chip(
                      label: Text(_landedText!),
                      avatar: const Icon(Icons.flag, size: 18),
                      side: BorderSide.none,
                      backgroundColor: cs.primary.withOpacity(0.15),
                      labelStyle: TextStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                // SPIN KNAP
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: cs.primary.withOpacity(0.45),
                          blurRadius: 20,
                          spreadRadius: -2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FilledButton.icon(
                      onPressed: (items.length >= 2 && !_spinning)
                          ? () => _spin(items)
                          : null,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Spin hjulet'),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text('Felter: ${items.length}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// === ParticleField er uændret fra din kode ===
// === Partikelbaggrund (genindsæt) ===
class _ParticleField extends StatefulWidget {
  final Color glow; // ydre glød
  final Color core; // kerneprik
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

      // wrap
      if (p.x < -12) p.x = p.maxW + 12;
      if (p.x > p.maxW + 12) p.x = -12;
      if (p.y < -12) p.y = p.maxH + 12;
      if (p.y > p.maxH + 12) p.y = -12;

      p.alphaPhase += 0.02 * p.twinkleSpeed;
      p.alpha = 0.35 + 0.55 * (0.5 + 0.5 * sin(p.alphaPhase));
    }
    setState(() {});
  }

  void _initParticles(Size size) {
    const density = 0.10; // justér ved behov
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
      builder: (_, c) {
        final sz = Size(c.maxWidth, c.maxHeight);
        if (_particles.isEmpty) {
          _initParticles(sz);
        } else {
          for (final p in _particles) {
            p.maxW = sz.width;
            p.maxH = sz.height;
          }
        }
        return CustomPaint(
          painter: _ParticlePainter(_particles,
              glow: widget.glow, core: widget.core),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x, y, vx, vy, size, alpha, alphaPhase, twinkleSpeed, speed, maxW, maxH;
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
  final List<_Particle> ps;
  final Color glow;
  final Color core;
  _ParticlePainter(this.ps, {required this.glow, required this.core});

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()..blendMode = BlendMode.plus;
    for (final p in ps) {
      final rect = Rect.fromCircle(center: Offset(p.x, p.y), radius: p.size);
      glowPaint.shader = RadialGradient(
        colors: [glow.withOpacity(p.alpha), glow.withOpacity(0.0)],
      ).createShader(rect);
      canvas.drawCircle(Offset(p.x, p.y), p.size * 2, glowPaint);

      final corePaint = Paint()
        ..color = core.withOpacity(min(1.0, p.alpha + 0.2));
      canvas.drawCircle(Offset(p.x, p.y), max(0.5, p.size * 0.45), corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => true;
}
