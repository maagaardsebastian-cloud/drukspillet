import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DiceScreen extends StatefulWidget {
  const DiceScreen({super.key});

  @override
  State<DiceScreen> createState() => _DiceScreenState();
}

class _DiceScreenState extends State<DiceScreen> with TickerProviderStateMixin {
  static const int _maxDice = 10;
  final Random _rng = Random();

  late final AnimationController _rollCtrl;
  late final Animation<double> _rollCurve;

  // Kort, diskret bounce efter rul
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounce; // 0..1

  int _count = 1; // starter med 1 terning
  late List<int> _faces; // viste værdier (under rul)
  late List<int> _targetFaces; // endelige værdier efter rul
  bool _rolling = false;
  bool _lockedTargets = false; // sikrer vi kun “låser” én gang pr. rul

  @override
  void initState() {
    super.initState();
    _faces = List<int>.generate(_count, (_) => _rng.nextInt(6) + 1);
    _targetFaces = List<int>.from(_faces);

    _rollCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _rollCurve = CurvedAnimation(
      parent: _rollCtrl,
      curve: Curves.easeInOutCubicEmphasized,
    );

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _bounce = CurvedAnimation(
      parent: _bounceCtrl,
      curve: Curves.easeOutBack, // lille, clean “puf”
    );

    _rollCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _rolling = false;
          _faces = List<int>.from(_targetFaces);
          _lockedTargets = false;
        });
        _rollCtrl.reset();

        // Lidt haptics + bounce når de “lander”
        HapticFeedback.lightImpact();
        _bounceCtrl.forward(from: 0);
      }
    });

    _rollCtrl.addListener(() {
      if (!_rolling) return;

      // Når rul nærmer sig slut (ca. 82%), “låser” vi til mål-værdier
      if (!_lockedTargets && _rollCtrl.value >= 0.82) {
        setState(() {
          _faces = List<int>.from(_targetFaces);
          _lockedTargets = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _rollCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  void _addDie() {
    if (_count >= _maxDice || _rolling) return;
    setState(() {
      _count++;
      final v = _rng.nextInt(6) + 1;
      _faces.add(v);
      _targetFaces.add(v);
    });
  }

  void _removeDie() {
    if (_count <= 1 || _rolling) return;
    setState(() {
      _count--;
      _faces.removeLast();
      _targetFaces.removeLast();
    });
  }

  void _roll() {
    if (_rolling) return;

    // Forbered nye, endelige værdier – vises først sidst i rul
    _targetFaces = List<int>.generate(_count, (_) => _rng.nextInt(6) + 1);
    _lockedTargets = false;

    // Nulstil evt. rest-bounce
    _bounceCtrl.stop();
    _bounceCtrl.value = 0;

    setState(() => _rolling = true);
    _rollCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Terninger')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: AnimatedBuilder(
                animation: Listenable.merge([_rollCurve, _bounceCtrl]),
                builder: (context, _) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      int cross = 3; // kompakt grid → renere look
                      if (w > 520) cross = 4;
                      if (w > 780) cross = 5;

                      return GridView.builder(
                        padding: const EdgeInsets.all(6),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cross,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: _faces.length,
                        itemBuilder: (context, i) {
                          // CLEAN RUL + STAGGER
                          final globalT = _rollCurve.value;
                          final delay = (i * 0.06)
                              .clamp(0.0, 0.4); // max 0.4s forsinkelse
                          final localT =
                              ((globalT - delay) / 0.6).clamp(0.0, 1.0);

                          // Subtil wobble/scale/lift under rul
                          final wobble =
                              _rolling ? sin(localT * pi) * 0.16 : 0.0;
                          final baseScale =
                              _rolling ? (0.9 + 0.07 * sin(localT * pi)) : 0.9;
                          final lift = _rolling ? -5.0 * sin(localT * pi) : 0.0;

                          // Lille bounce til sidst — multipliceres ovenpå baseScale
                          final bounceScale = 1.0 + 0.06 * _bounce.value;

                          // Skyggen følger løftet en anelse
                          final shadowBlur =
                              (_rolling || _bounce.value > 0) ? 14.0 : 10.0;
                          final shadowOffset =
                              (_rolling || _bounce.value > 0) ? 6.0 : 4.0;

                          // Ansigt: indtil ~82% vis de gamle; derefter mål
                          final face = (_rolling && localT < 0.82)
                              ? _faces[i]
                              : _targetFaces[i];

                          return Transform.translate(
                            offset: Offset(0, lift),
                            child: Transform.rotate(
                              angle: wobble,
                              child: Transform.scale(
                                scale: baseScale * bounceScale,
                                child: DiceTile(
                                  value: face,
                                  shadowBlur: shadowBlur,
                                  shadowOffsetY: shadowOffset,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_count > 1 && !_rolling) ? _removeDie : null,
                    icon: const Icon(Icons.remove),
                    label: const Text('Fjern'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _rolling ? null : _roll,
                    icon: const Icon(Icons.casino),
                    label: const Text('Rul'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        (_count < _maxDice && !_rolling) ? _addDie : null,
                    icon: const Icon(Icons.add),
                    label: const Text('Tilføj'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Antal terninger: $_count (maks $_maxDice)',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.onSurface.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hvid terning med sorte pips og blød skygge.
class DiceTile extends StatelessWidget {
  final int value; // 1..6
  final double shadowBlur;
  final double shadowOffsetY;

  const DiceTile({
    super.key,
    required this.value,
    this.shadowBlur = 10,
    this.shadowOffsetY = 4,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(16);
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: br,
          boxShadow: [
            BoxShadow(
              color: const Color(0x33000000),
              blurRadius: shadowBlur,
              offset: Offset(0, shadowOffsetY),
            ),
          ],
          border: Border.all(color: const Color(0x14000000)),
        ),
        padding: const EdgeInsets.all(12),
        child: _Pips(value: value),
      ),
    );
  }
}

/// Pips på 3x3 grid (store og tydelige).
class _Pips extends StatelessWidget {
  final int value;
  const _Pips({required this.value});

  Widget _pip(int r, int c) {
    return Align(
      alignment: Alignment(
        (c - 1) * 0.92,
        (r - 1) * 0.92,
      ),
      child: Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  List<Widget> _layoutFor(int v) {
    switch (v) {
      case 1:
        return [_pip(1, 1)];
      case 2:
        return [_pip(0, 0), _pip(2, 2)];
      case 3:
        return [_pip(0, 0), _pip(1, 1), _pip(2, 2)];
      case 4:
        return [_pip(0, 0), _pip(0, 2), _pip(2, 0), _pip(2, 2)];
      case 5:
        return [_pip(0, 0), _pip(0, 2), _pip(1, 1), _pip(2, 0), _pip(2, 2)];
      case 6:
        return [
          _pip(0, 0),
          _pip(0, 2),
          _pip(1, 0),
          _pip(1, 2),
          _pip(2, 0),
          _pip(2, 2)
        ];
      default:
        return [_pip(1, 1)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: _layoutFor(value.clamp(1, 6)));
  }
}
