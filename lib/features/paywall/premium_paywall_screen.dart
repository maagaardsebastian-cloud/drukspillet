// lib/features/paywall/premium_paywall_screen.dart
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/premium_provider.dart';

class PremiumPaywallScreen extends ConsumerStatefulWidget {
  const PremiumPaywallScreen({super.key});
  @override
  ConsumerState<PremiumPaywallScreen> createState() =>
      _PremiumPaywallScreenState();
}

class _PremiumPaywallScreenState extends ConsumerState<PremiumPaywallScreen> {
  static const String _secretCode = 'LegerLidtMedKatten';
  int _logoTaps = 0;
  DateTime _lastTap = DateTime.fromMillisecondsSinceEpoch(0);

  // TODO: Skift til dit rigtige package-id når du har sat listing op
  static final Uri _storeUri = Uri.parse(
    'https://play.google.com/store/apps/details?id=dk.maagaard.drukspillet',
  );
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // FAST flot BLÅ GRADIENT – ikke afhængig af temaet
          const Positioned.fill(child: _AnimatedBackdropStrongBlue()),

          // Luk (X)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  icon: const Icon(Icons.close),
                  color: Colors.white,
                  onPressed: _dismissAndGoHome,
                  tooltip: 'Luk',
                ),
              ),
            ),
          ),

          // Indhold
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final maxW = min<double>(560, c.maxWidth - 24);
                    final h = c.maxHeight;
                    final scale = (h / 780).clamp(0.86, 1.0);
                    double s(double v) => v * scale;

                    final headline =
                        Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontSize: s(28),
                              height: 1.22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            );
                    final title =
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: s(17),
                              fontWeight: FontWeight.w700,
                            );
                    final body =
                        Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: s(14),
                              fontWeight: FontWeight.w600,
                            );

                    return ConstrainedBox(
                      constraints: BoxConstraints.tightFor(width: maxW),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            padding:
                                EdgeInsets.fromLTRB(s(18), s(18), s(18), s(18)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              // Klarere glas med BLÅ nuance (mere gennemsigtigt end før)
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  // let blålig film + lidt hvid
                                  const Color(0xFF0D1B2A)
                                      .withOpacity(isDark ? 0.35 : 0.20),
                                  Colors.white
                                      .withOpacity(isDark ? 0.10 : 0.50),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white
                                    .withOpacity(isDark ? 0.18 : 0.26),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.18),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Logo (større — ingen blur/shadow)
                                Center(
                                  child: GestureDetector(
                                    onTap: _onLogoTap,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.asset(
                                        'assets/images/icon.png',
                                        width: s(148),
                                        height: s(148),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: s(14)),

                                // Heading – CENTRERET
                                Text(
                                  'Er du klar på endnu mere sjov?',
                                  textAlign: TextAlign.center,
                                  style:
                                      headline?.copyWith(color: Colors.white),
                                ),
                                SizedBox(height: s(10)),

                                // Fordele – i rækker
                                _benefitRow(
                                    context,
                                    title!,
                                    Icons.vpn_key_rounded,
                                    'Fuld adgang til alle spiltilstande',
                                    scale),
                                _benefitRow(
                                    context,
                                    title,
                                    Icons.no_adult_content_rounded,
                                    'Lås op for 18+ spørgsmål',
                                    scale),
                                _benefitRow(
                                    context,
                                    title,
                                    Icons.question_answer_rounded,
                                    'Hundredvis af ekstra spørgsmål og challenges',
                                    scale),
                                _benefitRow(context, title, Icons.block_rounded,
                                    'REKLAMEFRI', scale),

                                SizedBox(height: s(14)),
                                Center(
                                  child: Text(
                                    'Gratis i 3 dage, derefter 19,00 kr. ugentligt',
                                    style: title.copyWith(color: cs.secondary),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                SizedBox(height: s(6)),
                                Center(
                                  child: Text(
                                    'Afmeld når som helst – ingen binding',
                                    style:
                                        body?.copyWith(color: Colors.white70),
                                    textAlign: TextAlign.center,
                                  ),
                                ),

                                SizedBox(height: s(16)),

                                // START-knap
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: _startTrialOrOpenStore,
                                    style: FilledButton.styleFrom(
                                      padding:
                                          EdgeInsets.symmetric(vertical: s(16)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      backgroundColor: cs.primary,
                                      foregroundColor: Colors.white,
                                      textStyle: title.copyWith(
                                        fontSize: s(19),
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    child: const Text('START'),
                                  ),
                                ),

                                SizedBox(height: s(10)),
                                Center(
                                  child: TextButton(
                                    onPressed: _restore,
                                    child: Text('Gendan tidligere køb',
                                        style: title.copyWith(
                                            color: Colors.white)),
                                  ),
                                ),

                                SizedBox(height: s(4)),
                                Opacity(
                                  opacity: 0.9,
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 12,
                                    children: [
                                      Text('Betingelser for brug',
                                          style: body?.copyWith(
                                              color: Colors.white70)),
                                      Text('•',
                                          style: body?.copyWith(
                                              color: Colors.white54)),
                                      Text('Fortrolighedspolitik',
                                          style: body?.copyWith(
                                              color: Colors.white70)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _benefitRow(
    BuildContext context,
    TextStyle title,
    IconData icon,
    String label,
    double scale,
  ) {
    final cs = Theme.of(context).colorScheme;
    double s(double v) => v * scale;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: s(7)),
      child: Row(
        children: [
          Container(
            width: s(34),
            height: s(34),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: s(18), color: cs.secondary),
          ),
          SizedBox(width: s(10)),
          Expanded(
            child: Text(label,
                style: title.copyWith(color: Colors.white),
                textAlign: TextAlign.left),
          ),
        ],
      ),
    );
  }

  Future<void> _dismissAndGoHome() async {
    ref.read(paywallDismissedProvider.notifier).state = true;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/');
    }
  }

  void _onLogoTap() async {
    final now = DateTime.now();
    if (now.difference(_lastTap).inSeconds > 2) _logoTaps = 0;
    _lastTap = now;
    _logoTaps++;
    if (_logoTaps >= 10) {
      _logoTaps = 0;
      final ok = await _askForCode();
      if (!mounted) return;
      if (ok) {
        await ref.read(premiumProvider.notifier).grantForever();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Premium låst op – for altid 🍻')),
        );
        context.go('/');
      }
    }
  }

  Future<bool> _askForCode() async {
    final ctrl = TextEditingController();
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Indtast kode'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Skriv hemmelig kode…'),
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => Navigator.of(ctx).pop(true),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Annuller')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Lås op')),
        ],
      ),
    );
    if (res != true) return false;
    return ctrl.text.trim().toUpperCase() == _secretCode.toUpperCase();
  }

  Future<void> _startTrialOrOpenStore() async {
    HapticFeedback.lightImpact();
    try {
      final ok =
          await launchUrl(_storeUri, mode: LaunchMode.externalApplication);
      if (!ok) throw 'cannot launch';
    } catch (_) {
      // Fallback i debug: aktivér og gå hjem
      await ref.read(premiumProvider.notifier).activate();
      if (!mounted) return;
      context.go('/');
    }
  }

  Future<void> _restore() async {
    HapticFeedback.selectionClick();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Restore er ikke sat op endnu.')),
    );
  }
}

/// Kraftig, smuk BLÅ gradient i bevægelse + diskrete lyspletter.
/// UAFHÆNGIG af temaets farver (så den aldrig ender grå).
// === Drop-in: mere levende blå baggrund ===

class _AnimatedBackdropStrongBlue extends StatefulWidget {
  const _AnimatedBackdropStrongBlue();
  @override
  State<_AnimatedBackdropStrongBlue> createState() =>
      _AnimatedBackdropStrongBlueState();
}

class _AnimatedBackdropStrongBlueState
    extends State<_AnimatedBackdropStrongBlue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    // LAAANGSOM, rolig bevægelse
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 18))
          ..repeat(); // kører rundt og rundt
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fast blå palet (så den aldrig bliver grå)
    const deepNavy = Color(0xFF0D1B2A);
    const royalBlue = Color(0xFF1E3A8A);
    const azure = Color(0xFF2563EB);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        // t går 0..1 – gør den mere “organisk”
        final t = Curves.easeInOutSine.transform(_ctrl.value);

        // Lad begyndelses- og slut-punktet for gradienten bevæge sig i en cirkel
        // (meget små udsving så det er roligt og lækkert)
        final dx = 0.35 * sin(2 * pi * t);
        final dy = 0.30 * cos(2 * pi * t);

        // mix farver en anelse over tid
        final a =
            Color.lerp(deepNavy, royalBlue, 0.35 + 0.15 * sin(2 * pi * t))!;
        final b = Color.lerp(royalBlue, azure, 0.35 + 0.15 * cos(2 * pi * t))!;
        final c = Color.lerp(azure, royalBlue, 0.25 + 0.10 * sin(4 * pi * t))!;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Hoved-gradient der driver langsomt
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.8 + dx, -0.9 + dy * 0.6),
                  end: Alignment(0.9 - dx * 0.5, 0.9 - dy * 0.4),
                  colors: [a, b, c],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),

            // Diskrete “glows” der flyder lidt rundt
            CustomPaint(painter: _BlueSpotsPainter(t)),
          ],
        );
      },
    );
  }
}

class _BlueSpotsPainter extends CustomPainter {
  final double t;
  _BlueSpotsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..blendMode = BlendMode.plus;

    void spot(Offset c, double r, Color color, double o) {
      final rect = Rect.fromCircle(center: c, radius: r);
      paint.shader = RadialGradient(
        colors: [color.withOpacity(o), Colors.transparent],
      ).createShader(rect);
      canvas.drawCircle(c, r, paint);
    }

    final s = size.shortestSide;

    // Bevæg tre pletter i hver deres “bane”
    final p1 = Offset(
      size.width * (0.22 + 0.05 * sin(2 * pi * (t + 0.00))),
      size.height * (0.22 + 0.04 * cos(2 * pi * (t + 0.10))),
    );
    final p2 = Offset(
      size.width * (0.82 + 0.04 * cos(2 * pi * (t + 0.25))),
      size.height * (0.18 + 0.04 * sin(2 * pi * (t + 0.35))),
    );
    final p3 = Offset(
      size.width * (0.18 + 0.04 * sin(2 * pi * (t + 0.50))),
      size.height * (0.82 + 0.03 * cos(2 * pi * (t + 0.65))),
    );

    spot(p1, s * 0.46, const Color(0xFF60A5FA), 0.14); // lyseblå
    spot(p2, s * 0.36, const Color(0xFF93C5FD), 0.10); // meget lys blå
    spot(p3, s * 0.42, const Color(0xFF3B82F6), 0.12); // stærk blå
  }

  @override
  bool shouldRepaint(covariant _BlueSpotsPainter oldDelegate) => true;
}
