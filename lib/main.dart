import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'src/app/injection_container.dart';
import 'src/app/root_app_widget.dart';
import 'src/core/flavors/flavor.dart';
import 'src/core/flavors/flavor_config.dart';

/// Entry point for the app.
///
/// Flutter's --flavor flag sets the global `appFlavor` variable,
/// which is set at compile time when running with --flavor.
///
/// Run with:
///   flutter run --flavor dev     (development)
///   flutter run --flavor prod    (production)
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use Flutter's built-in appFlavor from --flavor flag
  final flavor = Flavor.values.firstWhere(
    (f) => f.name == appFlavor,
    orElse: () => Flavor.dev,
  );

  // Initialize flavor config before anything else
  FlavorConfig.initialize(flavor);

  // Initialize get_it service locator (registers all dependencies)
  await init();

  runApp(const RootAppWidget());
}
