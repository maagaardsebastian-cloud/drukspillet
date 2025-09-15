import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/premium_provider.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _exitCtrl;
  late Animation<double> _fadeInAnim;
  late Animation<double> _fadeOutAnim;
  late Animation<double> _scaleOutAnim;

  Timer? _fadeTimer;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeInAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);

    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeOutAnim = CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn);
    _scaleOutAnim = Tween<double>(begin: 1.0, end: 1.3)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_exitCtrl);

    // Start fade-in efter 1s
    _fadeTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) _fadeCtrl.forward();
    });

    // Efter 3s: spil exit-anim, og router derefter
    _exitTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _exitCtrl.forward().whenComplete(() {
        if (!mounted) return;
        final isPremium = ref.read(premiumProvider);
        final dismissed = ref.read(paywallDismissedProvider);
        final next = (!isPremium && !dismissed) ? '/paywall' : '/';
        context.go(next);
      });
    });
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _exitTimer?.cancel();
    _fadeCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade900,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Baggrunds-gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF001F3F), Color(0xFF003F7F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Logo m. fade-in + scale/fade-out
          FadeTransition(
            opacity: _fadeInAnim,
            child: AnimatedBuilder(
              animation: _exitCtrl,
              builder: (_, child) {
                return Transform.scale(
                  scale: _scaleOutAnim.value,
                  child: Opacity(
                    opacity: 1 - _fadeOutAnim.value,
                    child: child,
                  ),
                );
              },
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 320,
                  height: 320,
                ),
              ),
            ),
          ),

          // “Drik ansvarligt”
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: Text(
                'Drik ansvarligt',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
