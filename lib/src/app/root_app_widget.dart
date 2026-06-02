import 'package:flutter/material.dart';

import '../core/flavors/flavor_config.dart';
import '../routing/app_router.dart';
import '../start/app_startup_page.dart';

/// Root widget that configures the router and handles app startup.
///
/// Same deep link pattern as the Riverpod starter, but using
/// get_it + Cubit instead of Riverpod's ProviderScope.
///
/// ## Why this pattern matters for deep links
///
/// MaterialApp.router is created IMMEDIATELY in the first frame.
/// The router is alive and can process deep links from the start.
/// AppStartupPage holds back the router's child until init completes.
/// Once ready, the router's child is released — deep link preserved!
///
/// ## Widget tree during loading (deep link received):
/// ```
/// MaterialApp.router        ← Router is ALIVE, matched the deep link
///   └── builder(context, ProductScreen(id: 123))
///         └── AppStartupPage
///               └── AppStartupLoadingWidget   ← User sees spinner
/// ```
///
/// ## Widget tree after initialization completes:
/// ```
/// MaterialApp.router
///   └── builder(context, ProductScreen(id: 123))
///         └── AppStartupPage
///               └── ProductScreen(id: 123)    ← Deep link works!
/// ```
class RootAppWidget extends StatelessWidget {
  const RootAppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = AppRouter();
    final flavorConfig = FlavorConfig.instance;

    return MaterialApp.router(
      title: 'BLoC Clean Architecture Starter',
      debugShowCheckedModeBanner: flavorConfig.isDev,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: flavorConfig.seedColor),
        useMaterial3: true,
      ),
      routerConfig: appRouter.config(),
      // The builder lets us intercept the router's output before it renders.
      // `child` = the screen the router wants to show (based on current URL).
      // We wrap it with AppStartupPage so initialization completes first.
      builder: (_, child) {
        return AppStartupPage(
          onLoaded: (_) => child!,
        );
      },
    );
  }
}
