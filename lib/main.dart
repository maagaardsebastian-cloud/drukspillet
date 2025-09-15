import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router.dart';
import 'app/theme.dart'; // <- brug dine temaer
import 'dart:io';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: DrukspilApp()));
}
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // RevenueCat init
  const iosKey = 'appl_RC_PUBLIC_API_KEY';
  const androidKey = 'goog_RC_PUBLIC_API_KEY';
  final apiKey = Platform.isIOS ? iosKey : androidKey;

  await Purchases.configure(PurchasesConfiguration(apiKey)
    ..appUserID = null // lad RC styre anonyme brugere
    ..observerMode = false // vi vil have RC til at fuldføre køb
  );

  runApp(const App()); // eller hvad din root hedder
}
class DrukspilApp extends ConsumerWidget {
  const DrukspilApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Drukspillet',
      // Brug dine temaer fra theme.dart
      themeMode: ThemeMode.dark, // <- tving mørkt tema
      theme: darkTheme, // <- primært tema
      darkTheme: darkTheme, // <- (kan være samme)
      // Hvis du vil støtte lyst tema i fremtiden:
      // lightTheme kan angives her også, men themeMode er stadig Dark.
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
