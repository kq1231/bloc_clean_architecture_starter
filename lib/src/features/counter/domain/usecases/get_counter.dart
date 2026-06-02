import '../../../../core/usecases/usecase.dart';
import '../entities/counter.dart';
import '../repositories/counter_repository.dart';

/// Use case: retrieve the current counter value.
///
/// Encapsulates the business operation of fetching the counter.
/// Depends only on the domain's repository interface — never on
/// concrete implementations or data sources.
class GetCounter extends UseCase<Counter, NoParams> {
  GetCounter(this.repository);
  final CounterRepository repository;

  @override
  Future<Counter> call(NoParams params) => repository.getCounter();
}
