# Plan — BLoC Clean Architecture Starter App

## Goal

Create a starter Flutter app following **Clean Architecture** with **BLoC/Cubit** for state management. This is the BLoC counterpart to the Riverpod Architecture Starter — same concept, different architecture.

## Architecture: Clean Architecture with BLoC

### Layers

```
Presentation → Domain ← Data
```

| Layer | Contains | Depends On |
|-------|----------|------------|
| **Presentation** | Widgets, BLoC/Cubit, States, Events | Domain |
| **Domain** | Entities, Use Cases, Repository INTERFACES | Nothing (zero dependencies) |
| **Data** | Repository IMPLEMENTATIONS, Data Sources, DTOs | Domain |

**Key difference from Riverpod Architecture:** In Clean Architecture, the domain layer owns the repository **interfaces**. The data layer **implements** them. This enforces the dependency rule: dependencies point inward only.

### Dependency Rule

```
Presentation → Domain ← Data
                    ↑
              Data implements
              Domain's interfaces
```

The domain layer has ZERO external dependencies. It defines:
- **What things ARE** (entities)
- **What things DO** (use cases / business logic)
- **What data it NEEDS** (repository interfaces)

## Key Concepts

### Entities vs DTOs vs Models

| Concept | Layer | Description |
|---------|-------|-------------|
| **Entity** | Domain | Core business object, immutable, has identity, pure Dart |
| **DTO** | Data | Raw data shape from API (JSON/Map), converted to entity by repository |
| **Model** | Data | Sometimes used as the DTO class with `fromJson`/`toJson` |

### Use Cases

Use cases encapsulate **single business operations**. Each use case:
- Takes input → performs logic → returns output
- Depends on repository INTERFACES (from domain layer)
- Is completely testable with mocked repos
- Named as verbs: `GetCounter`, `IncrementCounter`, `SignInUser`

**When Riverpod Architecture would use a Service, Clean Architecture uses a Use Case.**

### Data Sources vs Repositories

| Component | Layer | Role |
|-----------|-------|------|
| **Data Source** | Data | Makes actual API/SDK calls (HTTP, Firebase, local DB) |
| **Repository (interface)** | Domain | Contract for what data the domain needs |
| **Repository (implementation)** | Data | Implements domain's interface, calls data sources, converts DTOs → entities |

**Key distinction from Riverpod Architecture:**
- In Riverpod Arch: Repository absorbs the data source, no separate data source class
- In Clean Architecture: Data Source is its own class, Repository coordinates data sources

### BLoC vs Cubit

| | Cubit | BLoC |
|---|---|---|
| **Events** | No events, just methods | Event-driven |
| **Complexity** | Simpler, fewer classes | More structured, more files |
| **When to use** | Simple state, UI-triggered | Complex flows, event sequencing |

**Recommendation for starter:** Use **Cubit** by default. Switch to BLoC only when event-driven patterns are needed (e.g., form validation with debounce, complex navigation flows).

## Project Structure

```
lib/
  main.dart
  src/
    app/                    # App widget, DI setup
    core/
      flavors/              # Flavor enum, FlavorConfig (same as Riverpod starter)
      widgets/              # Shared widgets
      errors/               # Failure/Exception classes
      usecases/             # Base UseCase class
    features/
      counter/
        data/
          datasources/      # LocalDataSource, RemoteDataSource
          models/           # DTOs (CounterModel with fromJson/toJson)
          repositories/     # CounterRepositoryImpl (implements domain interface)
        domain/
          entities/         # Counter entity (pure business logic)
          repositories/     # CounterRepository INTERFACE (abstract class)
          usecases/         # GetCounter, IncrementCounter, DecrementCounter
        presentation/
          bloc/             # CounterCubit, CounterState (or CounterBloc/Events/State)
          pages/            # CounterPage widget
          widgets/          # Feature-specific sub-widgets
    routing/                # AutoRoute
    start/                  # App startup (appStartupBloc/Cubit)
```

## Reference Feature: Counter

### Domain Layer

```dart
// entity — pure business object, zero dependencies
class Counter {
  const Counter([this.value = 0]);
  final int value;
  Counter increment() => Counter(value + 1);
  Counter decrement() => Counter(value > 0 ? value - 1 : 0);
  Counter reset() => const Counter(0);
}

// repository interface — contract defined in domain
abstract class CounterRepository {
  Future<Counter> getCounter();
  Future<void> saveCounter(Counter counter);
}

// use case — single business operation
class GetCounter {
  final CounterRepository repository;
  GetCounter(this.repository);
  Future<Counter> call() => repository.getCounter();
}

class IncrementCounter {
  final CounterRepository repository;
  IncrementCounter(this.repository);
  Future<void> call(Counter current) async {
    final updated = current.increment();
    await repository.saveCounter(updated);
  }
}
```

### Data Layer

```dart
// data source — makes the actual calls
abstract class CounterLocalDataSource {
  Future<CounterModel> getCounter();
  Future<void> saveCounter(CounterModel model);
}

class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  // Uses SharedPreferences, Hive, etc.
}

// DTO/model — data shape from storage
class CounterModel extends Counter {
  CounterModel([super.value = 0]);
  factory CounterModel.fromJson(Map<String, dynamic> json) =>
      CounterModel(json['value'] as int);
  Map<String, dynamic> toJson() => {'value': value};
}

// repository implementation — implements domain's interface
class CounterRepositoryImpl implements CounterRepository {
  final CounterLocalDataSource localDataSource;
  CounterRepositoryImpl(this.localDataSource);

  @override
  Future<Counter> getCounter() async {
    final model = await localDataSource.getCounter();
    return model; // CounterModel IS-A Counter (extends it)
  }

  @override
  Future<void> saveCounter(Counter counter) async {
    final model = CounterModel(counter.value);
    await localDataSource.saveCounter(model);
  }
}
```

### Presentation Layer

```dart
// state
sealed class CounterState {}
class CounterInitial extends CounterState {}
class CounterLoading extends CounterState {}
class CounterLoaded extends CounterState {
  final Counter counter;
  CounterLoaded(this.counter);
}
class CounterError extends CounterState {
  final String message;
  CounterError(this.message);
}

// cubit
class CounterCubit extends Cubit<CounterState> {
  final GetCounter getCounter;
  final IncrementCounter incrementCounter;
  final DecrementCounter decrementCounter;

  CounterCubit({
    required this.getCounter,
    required this.incrementCounter,
    required this.decrementCounter,
  }) : super(CounterInitial());

  Future<void> loadCounter() async { ... }
  Future<void> increment(Counter current) async { ... }
  Future<void> decrement(Counter current) async { ... }
}
```

## App Initialization

Same pattern as Riverpod starter but with BLoC:
- `AppStartupCubit` manages loading/error/loaded states
- `AppStartupPage` shows loading → error (retry) → main app
- Router initialized first for deep link support
- Dependency injection via `get_it` (common with BLoC) or Riverpod's ProviderScope

**Recommendation:** Use `get_it` for DI since this is a BLoC project (Riverpod DI is for the Riverpod starter). This keeps the two starters clearly distinct.

## Flavors

Same as Riverpod starter:
- `dev` (orange) and `prod` (blue)
- Flutter's `--flavor` flag + `appFlavor` variable
- `FlavorConfig` singleton

## Routing

Same AutoRoute setup as Riverpod starter.

## Deliverables

### Code Files
- [ ] Core: flavors, widgets, errors, usecases base class
- [ ] Feature: counter (full domain → data → presentation)
- [ ] App initialization with AppStartupCubit
- [ ] AutoRoute setup
- [ ] DI setup with get_it
- [ ] main.dart with flavor support

### Documentation
- [ ] ARCHITECTURE.md — concise LLM reference
- [ ] .kif/rules/read_architecture.md — auto-read rule
- [ ] README.md — project overview

### KIF Skills
- [ ] .kif/skills/flavors/ — add/remove flavors
- [ ] .kif/skills/rename-starter/ — clone + rename (with script)
- [ ] .kif/skills/auto-route/ — routing guide
- [ ] .kif/skills/bloc-patterns/ — BLoC/Cubit patterns for this architecture

## Key Differences from Riverpod Starter

| Aspect | Riverpod Starter | BLoC Clean Architecture Starter |
|--------|-----------------|-------------------------------|
| State management | AsyncNotifier (Riverpod) | Cubit/BLoC |
| DI | ProviderScope (Riverpod) | get_it + injectable |
| Business logic | Lives in models + services + providers | Lives in use cases + entities |
| Repository interface | Data layer (optional abstract) | Domain layer (required abstract) |
| Data source | Absorbed into repository | Separate class |
| Service layer | Application layer (optional) | Replaced by use cases |
| Naming | Provider, Service, Repository | Cubit, UseCase, Repository (interface) |

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^9.1.0
  get_it: ^8.0.0
  auto_route: ^11.1.0
  equatable: ^2.0.7

dev_dependencies:
  auto_route_generator: ^10.5.0
  build_runner: ^2.15.0
  bloc_test: ^10.0.0
  mocktail: ^1.0.4
```

## Order of Implementation

1. Set up pubspec.yaml with dependencies
2. Create core infrastructure (flavors, errors, base usecase)
3. Create domain layer (entity, repository interface, use cases)
4. Create data layer (data source, DTO/model, repository implementation)
5. Create presentation layer (cubit, states, page)
6. Wire up DI with get_it
7. Set up AutoRoute
8. Implement app initialization
9. Create architecture doc + KIF rules/skills
10. Run dart analyze, fix issues
11. Push to GitHub
