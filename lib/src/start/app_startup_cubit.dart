import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// State for the app startup flow.
///
/// Same three states as the Riverpod starter's AppStartupWidget,
/// but implemented as a Cubit since we're using BLoC here.
sealed class AppStartupState extends Equatable {
  const AppStartupState();

  @override
  List<Object> get props => [];
}

class AppStartupLoading extends AppStartupState {
  const AppStartupLoading();
}

class AppStartupError extends AppStartupState {
  const AppStartupError(this.message);
  final String message;

  @override
  List<Object> get props => [message];
}

class AppStartupLoaded extends AppStartupState {
  const AppStartupLoaded();
}

/// Cubit that manages the app initialization flow.
///
/// Same concept as the Riverpod starter's appStartupProvider,
/// but implemented as a Cubit:
///   - Loading → show spinner
///   - Error → show error with retry
///   - Loaded → show the main app
///
/// All async startup tasks (SharedPreferences, database init, etc.)
/// go in the _initializeApp method.
class AppStartupCubit extends Cubit<AppStartupState> {
  AppStartupCubit() : super(const AppStartupLoading()) {
    // Auto-initialize on creation — no need for UI to trigger startup
    initializeApp();
  }

  /// Start the initialization process
  Future<void> initializeApp() async {
    emit(const AppStartupLoading());
    try {
      // Eagerly initialize all async dependencies here.
      // Independent initializations can run in parallel with Future.wait.
      //
      // Example:
      //   await Future.wait([
      //     sl.isReady<SharedPreferences>(),
      //     sl.isReady<Database>(),
      //   ]);
      //
      // For now, there are no async deps to initialize
      emit(const AppStartupLoaded());
    } catch (e) {
      emit(AppStartupError(e.toString()));
    }
  }

  /// Retry initialization after a failure
  Future<void> retry() async {
    await initializeApp();
  }
}
