import '../entities/counter.dart';

/// Repository interface defined in the DOMAIN layer.
///
/// This is the CONTRACT — the domain layer says "I need these operations".
/// The data layer will implement this interface with concrete classes.
///
/// By defining the interface here (not in data), we enforce the
/// dependency rule: data depends on domain, never the reverse.
abstract class CounterRepository {
  Future<Counter> getCounter();
  Future<void> saveCounter(Counter counter);
}
