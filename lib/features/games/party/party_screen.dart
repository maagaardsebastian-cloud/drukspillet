import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers/session_provider.dart' as sess;
import 'party_prompts.dart';

class PartyGameScreen extends ConsumerStatefulWidget {
  const PartyGameScreen({super.key});

  @override
  ConsumerState<PartyGameScreen> createState() => _PartyGameScreenState();
}

class _PartyGameScreenState extends ConsumerState<PartyGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();

  late List<String> _order;
  int _index = 0;
  String? _current;

  // Toggle for voksen-spørgsmål
  bool _adultEnabled = false;

  // Knap-bounce
  late final AnimationController _btnCtrl;

  // Tekst-vibration
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shake;

  final GlobalKey _buttonKey = GlobalKey();
  final GlobalKey<_PressWavesState> _wavesKey = GlobalKey<_PressWavesState>();

  @override
  void initState() {
    super.initState();

    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: -3), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -3, end: 3), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 3, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.linear));

    _reshuffle();
  }

  @override
  void dispose() {
    _btnCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _reshuffle() {
    // Byg listen ud fra togglen (defineret i party_prompts.dart)
    final source = buildPartyPrompts(includeAdult: _adultEnabled);
    _order = List<String>.from(source);
    _order.shuffle(_rng);
    _index = 0;
  }

  void _next() {
    final players = ref.read(sess.playersProvider);
    if (players.isEmpty) return;

    if (_index >= _order.length) {
      _reshuffle();
    }
    final template = _order[_index++];
    final rendered = _renderWithPlayers(template, players);

    setState(() => _current = rendered);

    // Micro-feedback
    HapticFeedback.selectionClick();
    _btnCtrl.forward(from: 0); // bounce

    // Ryst teksten
    _shakeCtrl.forward(from: 0);

    // Subtil bølge fra knappen – null-safe
    final rb = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    Offset? centerGlobal;
    if (rb != null) {
      centerGlobal = rb.localToGlobal(rb.size.center(Offset.zero));
    }
    if (centerGlobal != null) {
      _wavesKey.currentState?.rippleFromGlobal(centerGlobal);
    }
  }

  String _renderWithPlayers(String template, List players) {
    final matches = RegExp(r'\{p(\d+)\}').allMatches(template).toList();
    if (matches.isEmpty) return template;

    // Fastsæt hvor mange navne der behøves – null-sikkert
    int need = 0;
    for (final m in matches) {
      final n = int.tryParse(m.group(1) ?? '0') ?? 0;
      if (n > need) need = n;
    }

    final bag = List.from(players)..shuffle(_rng);
    String nameOf(dynamic p) => (p as dynamic).name as String;

    final names = <String>[];
    for (int i = 0; i < need; i++) {
      names.add(nameOf(bag[i % bag.length]));
    }

    return template.replaceAllMapped(RegExp(r'\{p(\d+)\}'), (m) {
      final ix = (int.tryParse(m.group(1) ?? '1') ?? 1) - 1;
      if (ix >= 0 && ix < names.length) return names[ix];
      return nameOf(players[_rng.nextInt(players.length)]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(sess.playersProvider);
    final cs = Theme.of(context).colorScheme;

    if (players.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Party Mode')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.group_off, size: 56),
                const SizedBox(height: 12),
                const Text(
                  'Ingen spillere i lobbyen',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tilføj spillere i lobbyen for at starte party mode.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.push('/lobby'),
                  icon: const Icon(Icons.edit),
                  label: const Text('Gå til lobby'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final bounce = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.96), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.06), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.06, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Party Mode'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _adultEnabled ? '18+: Til' : '18+: Fra',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(width: 8),
                Switch.adaptive(
                  value: _adultEnabled,
                  onChanged: (v) {
                    setState(() {
                      _adultEnabled = v;
                      _current = null; // “nyt sæt”
                      _reshuffle();
                    });
                    HapticFeedback.lightImpact();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: _AnimatedBackdrop()),
          const Positioned.fill(child: AmbientParticles()),
          Positioned.fill(child: PressWaves(key: _wavesKey)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final p in players)
                          Chip(
                            label: Text((p as dynamic).name as String),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.98, end: 1.0)
                                  .animate(anim),
                              child: child,
                            ),
                          ),
                          child: AnimatedBuilder(
                            animation: _shakeCtrl,
                            builder: (context, child) => Transform.translate(
                              offset: Offset(_shake.value, 0),
                              child: child,
                            ),
                            child: Text(
                              _current ??
                                  'Tryk på knappen for at få første udfordring ✨',
                              key: ValueKey(_current ?? '__intro'),
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(0, 1),
                                    blurRadius: 6,
                                    color: cs.primary.withOpacity(0.25),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ScaleTransition(
                    scale: bounce,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: _buttonKey,
                        onPressed: _next,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Næste'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 16),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Drik ansvarligt 🍻',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurface.withOpacity(0.7)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtil animeret gradient i baggrunden.
class _AnimatedBackdrop extends StatefulWidget {
  const _AnimatedBackdrop();
  @override
  State<_AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<_AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _t = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final c1 =
            Color.lerp(cs.surface, cs.primaryContainer, _t.value) ?? cs.surface;
        final c2 = Color.lerp(cs.surface, cs.tertiaryContainer, 1 - _t.value) ??
            cs.surface;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c1, c2],
            ),
          ),
        );
      },
    );
  }
}

/// Konstant, rolig partikelbaggrund over hele skærmen.
class AmbientParticles extends StatefulWidget {
  const AmbientParticles({super.key});

  @override
  State<AmbientParticles> createState() => _AmbientParticlesState();
}

class _AmbientParticlesState extends State<AmbientParticles>
    with SingleTickerProviderStateMixin {
  static const int _count = 80; // roligt niveau
  static const double _speed = 14; // px/sek

  late final Ticker _ticker;
  final Random _rng = Random();

  Size? _size; // opdateres første gang vi har layout
  double _lastT = 0;
  final List<_Dot> _dots = [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    final dt = _lastT == 0 ? 1 / 60 : (t - _lastT).clamp(0.0, 1 / 15);
    _lastT = t;

    if (_size == null) return; // venter på første paint

    // init dots første gang
    if (_dots.isEmpty) {
      for (int i = 0; i < _count; i++) {
        final x = _rng.nextDouble() * _size!.width;
        final y = _rng.nextDouble() * _size!.height;
        final dir = _rng.nextDouble() * pi * 2;
        final vx = cos(dir) * _speed;
        final vy = sin(dir) * _speed;
        final r = 1.0 + _rng.nextDouble() * 2.4;
        final drift = 6 + _rng.nextDouble() * 10;
        final phase = _rng.nextDouble() * pi * 2;
        _dots.add(_Dot(x, y, vx, vy, r, drift, phase));
      }
    }

    for (final p in _dots) {
      p.phase += dt * 0.8;
      p.x += (p.vx + sin(p.phase) * p.drift) * dt;
      p.y += (p.vy + cos(p.phase * 0.9) * p.drift) * dt;

      // wrap-around så de fortsætter uden reset
      if (p.x < -10) p.x = _size!.width + 10;
      if (p.x > _size!.width + 10) p.x = -10;
      if (p.y < -10) p.y = _size!.height + 10;
      if (p.y > _size!.height + 10) p.y = -10;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          _size = Size(constraints.maxWidth, constraints.maxHeight);
          return CustomPaint(
            painter: _DotsPainter(_dots, cs),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  final List<_Dot> dots;
  final ColorScheme cs;
  _DotsPainter(this.dots, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;
    for (final a in dots) {
      p.color = cs.onSurface.withOpacity(0.10 + (a.r / 3.2) * 0.15);
      canvas.drawCircle(Offset(a.x, a.y), a.r, p);
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter oldDelegate) => true;
}

class _Dot {
  double x, y, vx, vy, r, drift, phase;
  _Dot(this.x, this.y, this.vx, this.vy, this.r, this.drift, this.phase);
}

/// Pæn, subtil bølge/"bloom" fra trykpunkt (ingen partikler).
class PressWaves extends StatefulWidget {
  const PressWaves({super.key});

  @override
  State<PressWaves> createState() => _PressWavesState();
}

class _PressWavesState extends State<PressWaves>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _lastT = 0;
  final List<_Wave> _waves = [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final t = elapsed.inMicroseconds / 1e6;
      final dt = _lastT == 0 ? 1 / 60 : (t - _lastT).clamp(0.0, 1 / 15);
      _lastT = t;
      _waves.removeWhere((w) => w.life <= 0);
      for (final w in _waves) {
        w.life -= dt / w.duration;
        w.radius += w.speed * dt;
      }
      if (mounted) setState(() {});
    })
      ..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void rippleFromGlobal(Offset global) {
    final rb = context.findRenderObject() as RenderBox?;
    if (rb == null) return;
    final local = rb.globalToLocal(global);
    _waves.add(_Wave(
      center: local,
      radius: 0,
      speed: 700, // px/sek
      duration: 0.7, // sek
      colorT: Random().nextDouble(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: CustomPaint(
        painter: _WavePainter(_waves, cs),
        size: Size.infinite,
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final List<_Wave> waves;
  final ColorScheme cs;
  _WavePainter(this.waves, this.cs);

  @override
  void paint(Canvas canvas, Size size) {
    for (final w in waves) {
      final alpha = (w.life.clamp(0.0, 1.0));
      final radius = w.radius + 40; // blød kant
      final rect = Rect.fromCircle(center: w.center, radius: radius);
      final shader = RadialGradient(
        colors: [
          _mix(cs.primary, cs.secondary, w.colorT).withOpacity(0.20 * alpha),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);
      final p = Paint()
        ..shader = shader
        ..blendMode = BlendMode.plus; // lækker additiv glow
      canvas.drawCircle(w.center, radius, p);
    }
  }

  Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t) ?? a;

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

class _Wave {
  Offset center;
  double radius;
  double speed;
  double duration; // total levetid i sek.
  double life; // 1 -> 0
  double colorT; // til farvevariation

  _Wave({
    required this.center,
    required this.radius,
    required this.speed,
    required this.duration,
    required this.colorT,
  }) : life = 1;
}
