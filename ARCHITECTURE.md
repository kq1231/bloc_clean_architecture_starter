# BLoC Clean Architecture — Quick Reference

Based on [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) with [flutter_bloc](https://pub.dev/packages/flutter_bloc) for state management.

## Layers

```
Presentation → Domain ← Data
                    ↑
              Data implements
              Domain's interfaces
```

| Layer | Contains | Depends On |
|-------|----------|------------|
| **Presentation** | Widgets, Cubit/BLoC, States | Domain |
| **Domain** | Entities, Use Cases, Repository INTERFACES | Nothing (zero dependencies) |
| **Data** | Repository IMPLEMENTATIONS, Data Sources, DTOs | Domain |

**The dependency rule:** Dependencies point inward only. Domain has zero external dependencies. It defines repository interfaces; the data layer implements them.

## Where Does Business Logic Go?

1. **Entity (Domain)** — Pure transformations with zero dependencies
   - Example: `counter.increment()`, `cart.addItem()`
   - Easiest to test, no mocking needed

2. **Use Case (Domain)** — Single business operation depending on repository interface
   - Example: `IncrementCounter` fetches → transforms → saves via repo
   - When Riverpod Architecture uses a Service, Clean Architecture uses a Use Case

3. **Cubit (Presentation)** — Only manages UI state (loading/data/error)
   - Delegates all logic to use cases, never calls repositories directly
   - Flow: Widget → Cubit → UseCase → Repository → DataSource

## Key Classes

| Term | Layer | Role |
|------|-------|------|
| **Entity** | Domain | Immutable business object with pure logic |
| **Use Case** | Domain | Single business operation, depends on repo interface |
| **Repository Interface** | Domain | Contract for what data the domain needs |
| **Data Source** | Data | Makes actual API/SDK/IO calls |
| **DTO/Model** | Data | Data shape from API (extends entity, adds `fromJson`/`toJson`) |
| **Repository Impl** | Data | Implements domain interface, calls data sources, converts DTOs ↔ entities |
| **Cubit** | Presentation | Manages UI state, delegates to use cases |
| **State** | Presentation | Sealed class representing UI state |

## Data Sources vs Repositories

| Component | Layer | Role |
|-----------|-------|------|
| **Data Source** | Data | Own class that makes actual I/O calls |
| **Repository (interface)** | Domain | Contract — "what data I need" |
| **Repository (implementation)** | Data | Implements the contract, calls data sources, catches exceptions → converts to Failures |

**Key difference from Riverpod Architecture:** In Clean Architecture, Data Source is a separate class. In Riverpod Architecture, the repository absorbs the data source directly.

## BLoC vs Cubit

| | Cubit | BLoC |
|---|---|---|
| **Events** | No events, just methods | Event-driven |
| **When to use** | Simple state, UI-triggered | Complex flows, event sequencing |

**Default: use Cubit.** Switch to BLoC only when event-driven patterns are needed.

## Dependency Injection — get_it

This project uses `get_it` (not Riverpod's ProviderScope) to keep it distinct from the Riverpod starter.

**Registration types — only two allowed:**

| Type | When to Use | Example |
|------|-------------|---------|
| `registerLazySingleton` | Stateless services, one instance app-wide | Data sources, repositories, use cases |
| `registerCachedFactory` | Stateful objects, one per widget subtree | Cubits, BLoCs |

**Never use:**
- `registerFactory` — no caching, state is lost between accesses
- `BlocProvider` for DI — always use get_it instead

```dart
// Stateless -> LazySingleton
sl.registerLazySingleton<CounterRepository>(() => CounterRepositoryImpl(...));

// Stateful -> CachedFactory (each BlocProvider gets its own, cached instance)
sl.registerCachedFactory(() => CounterCubit(...));
```

Access cubits from widgets using `BlocBuilder` with the `bloc:` parameter + get_it:
```dart
// In your page's build method:
final cubit = sl<CounterCubit>();

BlocBuilder<CounterCubit, CounterState>(
  bloc: cubit,
  builder: (context, state) { ... },
)
```

**Cubit auto-initialization:** Cubits load their data in the constructor — no need for the UI to trigger initial fetches:
```dart
class CounterCubit extends Cubit<CounterState> {
  CounterCubit({...}) : super(const CounterInitial()) {
    loadCounter(); // Auto-load on creation
  }
}
```

**Never use `BlocProvider` for DI.** Always use `sl<CounterCubit>()` from get_it. `BlocProvider` is only for providing the cubit down the widget tree if needed — but prefer passing `bloc:` directly.
## Project Structure

```
lib/
  main.dart
  src/
    app/
      injection_container.dart  # get_it setup
      root_app_widget.dart      # MaterialApp.router + startup
    core/
      errors/                   # Failures, Exceptions
      flavors/                  # Flavor enum, FlavorConfig
      usecases/                 # Base UseCase class, NoParams
    features/
      counter/
        data/
          datasources/          # CounterLocalDataSource (abstract + impl)
          models/               # CounterModel (DTO, extends entity)
          repositories/         # CounterRepositoryImpl
        domain/
          entities/             # Counter (pure business logic)
          repositories/         # CounterRepository INTERFACE
          usecases/             # GetCounter, IncrementCounter, etc.
        presentation/
          bloc/                 # CounterCubit, CounterState
          pages/                # CounterPage (@RoutePage)
    routing/                    # AppRouter (AutoRoute)
    start/                      # AppStartupCubit, AppStartupPage
```

## App Initialization

Same deep link pattern as the Riverpod starter, but with Cubit:
1. `RootAppWidget` creates `MaterialApp.router` (router ready for deep links)
2. `AppStartupPage` wraps router child in `MaterialApp.builder`
3. `AppStartupCubit` manages loading/error/loaded states
4. Shows loading/error/retry before main app loads

## Flavors

Two flavors: **dev** (orange) and **prod** (blue).

```bash
flutter run --flavor dev
flutter run --flavor prod
```

Uses Flutter's `appFlavor` variable → `FlavorConfig` singleton.

Native platform configs (Android productFlavors, iOS schemes + xcconfigs) are generated by [flutter_flavorizr](https://pub.dev/packages/flutter_flavorizr). Configuration lives in `flavorizr.yaml` at the project root.

To regenerate native configs after changing flavors:
```bash
dart run flutter_flavorizr -p assets:download,assets:extract,android:androidManifest,android:flavorizrGradle,android:buildGradle,android:dummyAssets,ios:xcconfig,ios:buildTargets,ios:schema,ios:dummyAssets,ios:plist,ios:launchScreen,assets:clean -f
```


## Routing (AutoRoute)

1. Annotate page with `@RoutePage()`
2. Add `AutoRoute(page: YourRoute.page)` in `AppRouter`
3. Run `dart run build_runner watch -d`
4. Navigate: `context.router.push(YourRoute())`

## Rules

- **Use Cubit by default**, BLoC only when needed
- **Entities are immutable** — mutations return new instances
- **Repository interfaces live in domain**, implementations in data
- **Data sources are separate classes**, not absorbed into repositories
- **Use cases encapsulate business operations**, one class per operation
- **Exceptions → Failures** at the repository boundary
- **Use `dart analyze`**, not `flutter analyze`