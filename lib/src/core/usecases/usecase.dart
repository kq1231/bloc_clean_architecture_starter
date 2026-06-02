/// Base class for all use cases in Clean Architecture.
///
/// Each use case encapsulates a single business operation.
/// [T] is the return type on success.
/// [P] is the input type (use `NoParams` for no-input use cases).
///
/// Usage:
///   `class GetCounter extends UseCase<Counter, NoParams> { ... }`
///   `class IncrementCounter extends UseCase<void, Counter> { ... }`
abstract class UseCase<T, P> {
  Future<T> call(P params);
}

/// Use this when a use case doesn't need input parameters.
class NoParams {
  const NoParams();
}