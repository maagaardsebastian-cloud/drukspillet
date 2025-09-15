// lib/app/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'theme.dart'; // <- her ligger lightTheme og darkTheme

class DrukspilApp extends ConsumerWidget {
  const DrukspilApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Drukspillet',
      // Brug dine definerede temaer
      theme: lightTheme,
      darkTheme: darkTheme,
      // Tving mørkt tema (som før)
      themeMode: ThemeMode.dark,
      // GoRouter
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
