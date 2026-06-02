import '../../../../core/usecases/usecase.dart';
import '../entities/counter.dart';
import '../repositories/counter_repository.dart';

/// Use case: reset the counter to zero.
class ResetCounter extends UseCase<void, NoParams> {
  ResetCounter(this.repository);
  final CounterRepository repository;

  @override
  Future<void> call(NoParams params) async {
    await repository.saveCounter(const Counter());
  }
}
