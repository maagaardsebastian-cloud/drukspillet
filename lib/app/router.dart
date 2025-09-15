import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/intro/intro_screen.dart';
import '../features/paywall/premium_paywall_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lobby/lobby_screen.dart';
import '../features/games/party/party_screen.dart';
import '../features/games/never/never_screen.dart';
import '../features/games/categories/categories_screen.dart';
import '../features/games/wheel/wheel_screen.dart';
import '../features/games/wheel/wheel_edit_screen.dart';
import '../features/games/dice/dice_screen.dart';
import '../features/games/back_to_back/back_to_back_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/intro',
    routes: [
      // Intro (styrer selv om den sender til /paywall eller /)
      GoRoute(
        path: '/intro',
        pageBuilder: (context, state) => _fadePage(state, const IntroScreen()),
      ),

      // Paywall (fuldskærm)
      GoRoute(
        path: '/paywall',
        pageBuilder: (context, state) =>
            _fadePage(state, const PremiumPaywallScreen()),
      ),

      // App-rod + undersider
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            _slidePage(state, const HomeScreen(), begin: Offset.zero),
        routes: [
          GoRoute(
            path: 'lobby',
            pageBuilder: (context, state) =>
                _slidePage(state, const LobbyScreen()),
          ),
          GoRoute(
            path: 'game/party',
            pageBuilder: (context, state) =>
                _slidePage(state, const PartyGameScreen()),
          ),
          GoRoute(
            path: 'game/never',
            pageBuilder: (context, state) =>
                _slidePage(state, const NeverHaveIEverScreen()),
          ),
          GoRoute(
            path: 'game/categories',
            pageBuilder: (context, state) =>
                _slidePage(state, const CategoriesScreen()),
          ),
          GoRoute(
            path: 'game/wheel',
            pageBuilder: (context, state) =>
                _slidePage(state, const WheelScreen()),
          ),
          GoRoute(
            path: 'game/back-to-back',
            builder: (context, state) => const BackToBackScreen(),
          ),
          GoRoute(
            path: 'game/dice',
            builder: (context, state) => const DiceScreen(),
          ),
          GoRoute(
            path: 'game/wheel/edit',
            pageBuilder: (context, state) => _slidePage(
              state,
              const WheelEditScreen(),
              begin: const Offset(0, 1),
              duration: const Duration(milliseconds: 220),
            ),
          ),
        ],
      ),
    ],
  );
});

CustomTransitionPage _slidePage(
  GoRouterState state,
  Widget child, {
  Offset begin = const Offset(1, 0),
  Duration duration = const Duration(milliseconds: 260),
  Curve curve = Curves.easeInOutCubic,
}) {
  final tween = Tween<Offset>(begin: begin, end: Offset.zero)
      .chain(CurveTween(curve: curve));
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, _, child) =>
        SlideTransition(position: animation.drive(tween), child: child),
    transitionDuration: duration,
    reverseTransitionDuration: duration,
  );
}

CustomTransitionPage _fadePage(
  GoRouterState state,
  Widget child, {
  Duration duration = const Duration(milliseconds: 250),
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    transitionDuration: duration,
    reverseTransitionDuration: duration,
  );
}
