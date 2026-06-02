/// Base exception class for data-layer errors.
///
/// Exceptions are thrown by data sources when something goes wrong
/// (network failure, cache corruption, etc.). The repository catches
/// these and converts them into Failures for the domain layer.
///
/// This separation keeps the domain layer free of implementation details —
/// it only knows about Failures, never about HTTP errors or cache misses.
class ServerException implements Exception {
  const ServerException({this.message = 'A server error occurred'});
  final String message;
}

class CacheException implements Exception {
  const CacheException({this.message = 'A cache error occurred'});
  final String message;
}
