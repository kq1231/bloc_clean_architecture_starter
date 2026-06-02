import '../models/counter_model.dart';

/// Abstract interface for the counter's local data source.
///
/// The data source is responsible for the actual I/O operations
/// (reading/writing to SharedPreferences, Hive, etc.).
/// The repository implementation calls the data source and
/// converts DTOs ↔ entities.
abstract class CounterLocalDataSource {
  Future<CounterModel> getCounter();
  Future<void> saveCounter(CounterModel model);
}

/// In-memory fake implementation — perfect for the starter app.
/// Replace with a real implementation (SharedPreferences, Hive, etc.) as needed.
class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  CounterModel _counter = const CounterModel();

  @override
  Future<CounterModel> getCounter() async {
    // Simulate I/O delay
    await Future.delayed(const Duration(milliseconds: 300));
    return _counter;
  }

  @override
  Future<void> saveCounter(CounterModel model) async {
    // Simulate I/O delay
    await Future.delayed(const Duration(milliseconds: 300));
    _counter = model;
  }
}
