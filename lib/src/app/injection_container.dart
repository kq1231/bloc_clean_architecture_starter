import 'package:get_it/get_it.dart';

import '../features/counter/data/datasources/counter_local_data_source.dart';
import '../features/counter/data/repositories/counter_repository_impl.dart';
import '../features/counter/domain/repositories/counter_repository.dart';
import '../features/counter/domain/usecases/decrement_counter.dart';
import '../features/counter/domain/usecases/get_counter.dart';
import '../features/counter/domain/usecases/increment_counter.dart';
import '../features/counter/domain/usecases/reset_counter.dart';
import '../features/counter/presentation/bloc/counter_cubit.dart';
import '../start/app_startup_cubit.dart';

/// Global service locator instance.
///
/// All dependency registration happens in init() — called once in main()
/// before runApp(). This keeps the two starters distinct:
///   - Riverpod starter uses ProviderScope
///   - BLoC starter uses get_it
final sl = GetIt.instance;

/// Register all dependencies. Called once in main() before runApp().
///
/// Registration order matters:
///   1. Data sources (leaf dependencies)
///   2. Repositories (depend on data sources)
///   3. Use cases (depend on repository interfaces)
///   4. Cubits/BLoCs (depend on use cases)
///
/// Registration types:
///   - registerLazySingleton → one instance, lives for the app's lifetime
///     Used for: data sources, repositories, use cases
///   - registerCachedFactory → new instance each time, but cached per cubit
///     Used for: Cubits/BLoCs (each widget tree gets its own instance)
///
/// NEVER use registerFactory (no caching = no state preservation)
/// NEVER use BlocProvider for DI — always use get_it
Future<void> init() async {
  // MARK: - Features - Counter

  // Cubits — use CachedFactory so each BlocProvider gets its own instance
  // but the instance is cached and reused within the same widget subtree
  sl.registerCachedFactory(
    () => CounterCubit(
      getCounter: sl(),
      incrementCounter: sl(),
      decrementCounter: sl(),
      resetCounter: sl(),
    ),
  );

  // Use cases — LazySingleton (stateless, safe to share)
  sl.registerLazySingleton(() => GetCounter(sl()));
  sl.registerLazySingleton(() => IncrementCounter(sl()));
  sl.registerLazySingleton(() => DecrementCounter(sl()));
  sl.registerLazySingleton(() => ResetCounter(sl()));

  // Repository (interface → implementation binding)
  sl.registerLazySingleton<CounterRepository>(
    () => CounterRepositoryImpl(localDataSource: sl()),
  );

  // Data sources — LazySingleton (single source of truth for local data)
  sl.registerLazySingleton<CounterLocalDataSource>(
    () => CounterLocalDataSourceImpl(),
  );

  // MARK: - App Startup
  // LazySingleton — only one startup cubit needed, lives for the app's lifetime
  sl.registerLazySingleton(() => AppStartupCubit());

  // MARK: - Core
  // Add core dependencies here (e.g., SharedPreferences, http.Client)
}