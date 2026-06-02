import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app/injection_container.dart';
import 'app_startup_cubit.dart';

/// Manages the app's asynchronous initialization flow using BLoC.
///
/// Shows three states:
///   - Loading → AppStartupLoadingWidget (matches native splash)
///   - Error   → AppStartupErrorWidget (with retry)
///   - Loaded  → The onLoaded callback (main app UI)
///
/// This widget is placed inside MaterialApp.builder so that
/// the router is initialized first (needed for deep links).
/// See RootAppWidget for the deep link explanation.
///
/// Uses get_it (sl) for DI — no BlocProvider for creating cubits.
class AppStartupPage extends StatelessWidget {
  const AppStartupPage({super.key, required this.onLoaded});

  /// Called when initialization succeeds — renders the main app
  final WidgetBuilder onLoaded;

  @override
  Widget build(BuildContext context) {
    // Cubit auto-initializes in its constructor
    final startupCubit = sl<AppStartupCubit>();

    return BlocBuilder<AppStartupCubit, AppStartupState>(
      bloc: startupCubit,
      builder: (context, state) {
        return switch (state) {
          AppStartupLoading() => const AppStartupLoadingWidget(),
          AppStartupError(:final message) => AppStartupErrorWidget(
              message: message,
              onRetry: startupCubit.retry,
            ),
          AppStartupLoaded() => onLoaded(context),
        };
      },
    );
  }
}

/// Loading screen shown during app initialization.
class AppStartupLoadingWidget extends StatelessWidget {
  const AppStartupLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Error screen with retry button shown when initialization fails.
class AppStartupErrorWidget extends StatelessWidget {
  const AppStartupErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}