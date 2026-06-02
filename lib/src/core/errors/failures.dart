import 'package:equatable/equatable.dart';

/// Base failure class for domain-layer errors.
///
/// In Clean Architecture, failures represent business-level errors
/// that flow from the data layer through the domain to the presentation.
/// Each feature can define its own specific failures by extending this class.
abstract class Failure extends Equatable {
  const Failure({required this.message});

  final String message;

  @override
  List<Object> get props => [message];
}

/// Generic server/network failure
class ServerFailure extends Failure {
  const ServerFailure({super.message = 'A server error occurred'});
}

/// Generic cache/local storage failure
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'A cache error occurred'});
}

/// Generic unexpected failure
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'An unexpected error occurred'});
}
