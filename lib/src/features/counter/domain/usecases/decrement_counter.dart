import '../../../../core/usecases/usecase.dart';
import '../entities/counter.dart';
import '../repositories/counter_repository.dart';

/// Use case: decrement the counter.
///
/// Takes the current counter, applies domain logic (decrement),
/// then persists via the repository.
class DecrementCounter extends UseCase<void, Counter> {
  DecrementCounter(this.repository);
  final CounterRepository repository;

  @override
  Future<void> call(Counter current) async {
    final updated = current.decrement();
    await repository.saveCounter(updated);
  }
}
