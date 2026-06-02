import 'package:equatable/equatable.dart';

/// Immutable counter entity with pure business logic.
///
/// This is the core domain object. It knows nothing about
/// data sources, repositories, or UI — only how a counter transforms.
/// It lives in the domain layer and has ZERO external dependencies
/// (equatable is the only exception for value equality).
class Counter extends Equatable {
  const Counter([this.value = 0]);

  final int value;

  // MARK: - Business Logic

  /// Increment by one
  Counter increment() => Counter(value + 1);

  /// Decrement by one (won't go below zero)
  Counter decrement() => Counter(value > 0 ? value - 1 : 0);

  /// Reset to zero
  Counter reset() => const Counter(0);

  /// Set to a specific value
  Counter setValue(int newValue) => Counter(newValue);

  @override
  List<Object> get props => [value];

  @override
  String toString() => 'Counter($value)';
}
