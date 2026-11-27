import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'ui/settings/settings_providers.dart';

class BidRadarApp extends ConsumerStatefulWidget {
  const BidRadarApp({super.key});

  @override
  ConsumerState<BidRadarApp> createState() => _BidRadarAppState();
}

class _BidRadarAppState extends ConsumerState<BidRadarApp> {
  /// Turns true the first time the session is known and stays true: later
  /// sign-ins and sign-outs are handled by the router's redirects.
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    _started = _started || ref.watch(sessionKnownProvider);
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    if (!_started) {
      // No restorationScopeId here: the saved page stack waits, untouched,
      // for the router below.
      return MaterialApp(
        key: const ValueKey('starting'),
        title: 'BidRadar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        home: const LoadingPage(),
      );
    }
    return MaterialApp.router(
      key: const ValueKey('router'),
      title: 'BidRadar',
      debugShowCheckedModeBanner: false,
      // Saves the page stack and the selected tab, so they come back after
      // Android kills the app in the background.
      restorationScopeId: 'app',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 300),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
