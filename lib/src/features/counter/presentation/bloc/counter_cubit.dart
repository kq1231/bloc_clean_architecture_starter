import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/counter.dart';
import '../../domain/usecases/decrement_counter.dart';
import '../../domain/usecases/get_counter.dart';
import '../../domain/usecases/increment_counter.dart';
import '../../domain/usecases/reset_counter.dart';
import 'counter_state.dart';

/// Cubit for the Counter feature — manages state for all counter operations.
///
/// Each method calls a use case (not the repository directly).
/// The use cases encapsulate the business logic, and the cubit
/// only manages the UI state (loading/data/error).
///
/// Flow: Widget → Cubit → UseCase → Repository → DataSource
class CounterCubit extends Cubit<CounterState> {
  CounterCubit({
    required this.getCounter,
    required this.incrementCounter,
    required this.decrementCounter,
    required this.resetCounter,
  }) : super(const CounterInitial()) {
    // Auto-load on creation — no need for UI to trigger initial fetch
    loadCounter();
  }

  final GetCounter getCounter;
  final IncrementCounter incrementCounter;
  final DecrementCounter decrementCounter;
  final ResetCounter resetCounter;

  // MARK: - Operations

  /// Load the current counter value
  Future<void> loadCounter() async {
    emit(const CounterLoading());
    try {
      final counter = await getCounter(const NoParams());
      emit(CounterLoaded(counter));
    } catch (e) {
      emit(CounterError(e.toString()));
    }
  }

  /// Increment the counter
  Future<void> increment(Counter current) async {
    emit(const CounterLoading());
    try {
      await incrementCounter(current);
      // After mutation, reload to get the latest value
      final updated = await getCounter(const NoParams());
      emit(CounterLoaded(updated));
    } catch (e) {
      emit(CounterError(e.toString()));
    }
  }

  /// Decrement the counter
  Future<void> decrement(Counter current) async {
    emit(const CounterLoading());
    try {
      await decrementCounter(current);
      final updated = await getCounter(const NoParams());
      emit(CounterLoaded(updated));
    } catch (e) {
      emit(CounterError(e.toString()));
    }
  }

  /// Reset the counter to zero
  Future<void> reset() async {
    emit(const CounterLoading());
    try {
      await resetCounter(const NoParams());
      emit(const CounterLoaded(Counter()));
    } catch (e) {
      emit(CounterError(e.toString()));
    }
  }
}
