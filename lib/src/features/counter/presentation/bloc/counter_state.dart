import 'package:equatable/equatable.dart';
import '../../domain/entities/counter.dart';

/// State classes for the Counter feature.
///
/// Uses sealed class for exhaustive pattern matching in the UI:
///   - CounterInitial  → before any action
///   - CounterLoading  → during async operations
///   - CounterLoaded   → data available
///   - CounterError    → something went wrong
sealed class CounterState extends Equatable {
  const CounterState();

  @override
  List<Object> get props => [];
}

class CounterInitial extends CounterState {
  const CounterInitial();
}

class CounterLoading extends CounterState {
  const CounterLoading();
}

class CounterLoaded extends CounterState {
  const CounterLoaded(this.counter);

  final Counter counter;

  @override
  List<Object> get props => [counter];
}

class CounterError extends CounterState {
  const CounterError(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
