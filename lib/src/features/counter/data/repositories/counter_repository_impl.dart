import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/counter.dart';
import '../../domain/repositories/counter_repository.dart';
import '../datasources/counter_local_data_source.dart';
import '../models/counter_model.dart';

/// Concrete implementation of the domain's CounterRepository interface.
///
/// This class lives in the DATA layer and implements the contract
/// defined in the DOMAIN layer. It:
///   1. Calls the data source for raw I/O
///   2. Catches data-layer exceptions
///   3. Converts them to domain-layer Failures
///   4. Converts DTOs (CounterModel) to entities (Counter)
///
/// The domain layer never knows about exceptions, data sources,
/// or JSON — it only sees Failures and entities.
class CounterRepositoryImpl implements CounterRepository {
  CounterRepositoryImpl({required this.localDataSource});

  final CounterLocalDataSource localDataSource;

  @override
  Future<Counter> getCounter() async {
    try {
      final model = await localDataSource.getCounter();
      // CounterModel IS-A Counter (extends it), so we can return it directly
      return model;
    } on CacheException {
      throw const CacheFailure(message: 'Failed to load counter from cache');
    } on ServerException {
      throw const ServerFailure(message: 'Failed to load counter from server');
    }
  }

  @override
  Future<void> saveCounter(Counter counter) async {
    try {
      // Convert entity to DTO for the data source
      final model = CounterModel(counter.value);
      await localDataSource.saveCounter(model);
    } on CacheException {
      throw const CacheFailure(message: 'Failed to save counter to cache');
    } on ServerException {
      throw const ServerFailure(message: 'Failed to save counter to server');
    }
  }
}
