import '../../../../core/usecases/usecase.dart';
import '../entities/counter.dart';
import '../repositories/counter_repository.dart';

/// Use case: increment the counter.
///
/// Takes the current counter, applies domain logic (increment),
/// then persists via the repository. The use case owns the
/// "fetch → transform → save" orchestration.
class IncrementCounter extends UseCase<void, Counter> {
  IncrementCounter(this.repository);
  final CounterRepository repository;

  @override
  Future<void> call(Counter current) async {
    final updated = current.increment();
    await repository.saveCounter(updated);
  }
}
