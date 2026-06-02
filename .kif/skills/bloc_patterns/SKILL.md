---
name: bloc_patterns
description: "BLoC/Cubit patterns for Clean Architecture — DI, state management, and testing conventions."
triggers:
  - cubit
  - bloc
  - state management
  - bloc pattern
  - cubit pattern
  - get_it
  - di
  - dependency injection
tools_required:
  - "@Kif READ"
  - "@Kif SEARCH_AND_replace"
  - "@Kif CREATE"
tags: [bloc, cubit, state, get_it, di, patterns]
---

# BLoC Patterns Skill

## Cubit vs BLoC

| | Cubit | BLoC |
|---|---|---|
| **Events** | No events, just methods | Event-driven |
| **When to use** | Simple state, UI-triggered | Complex flows, event sequencing |

**Default: use Cubit.** Switch to BLoC only when you need event-driven patterns (e.g., form validation with debounce, complex navigation sequences).

## DI Rules — get_it Only

**Only two registration types:**

| Type | Behavior | When to Use |
|------|----------|-------------|
| `registerLazySingleton` | One instance, lives for app lifetime, never disposed | Data sources, repositories, use cases |
| `registerCachedFactory` | Same instance while alive, GC'd when no references | Cubits, BLoCs |

**Never use:**
- `registerFactory` — no caching, state is lost between accesses
- `BlocProvider` for DI — always use get_it instead

**For parameterized instances** (like Riverpod's Family): use `registerCachedFactoryParam`

## Using Cubits in Widgets

Use `BlocBuilder` with the `bloc:` property — never BlocProvider for DI:

```dart
class CounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = sl<CounterCubit>()..loadCounter();

    return BlocBuilder<CounterCubit, CounterState>(
      bloc: cubit,
      builder: (context, state) {
        return switch (state) {
          CounterInitial() => ...,
          CounterLoading() => ...,
          CounterLoaded(:final counter) => ...,
          CounterError(:final message) => ...,
        };
      },
    );
  }
}
```

## State Conventions

Use sealed classes for exhaustive pattern matching:

```dart
sealed class CounterState extends Equatable {
  const CounterState();
}

class CounterInitial extends CounterState { }
class CounterLoading extends CounterState { }
class CounterLoaded extends CounterState {
  final Counter counter;
}
class CounterError extends CounterState {
  final String message;
}
```

## Cubit Conventions

Cubits delegate to use cases, never call repositories directly:

```dart
class CounterCubit extends Cubit<CounterState> {
  final GetCounter getCounter;
  final IncrementCounter incrementCounter;

  CounterCubit({required this.getCounter, required this.incrementCounter})
      : super(const CounterInitial());

  Future<void> loadCounter() async {
    emit(const CounterLoading());
    try {
      final counter = await getCounter(const NoParams());
      emit(CounterLoaded(counter));
    } catch (e) {
      emit(CounterError(e.toString()));
    }
  }
}
```

## Testing

Use `bloc_test` for cubit testing and `mocktail` for mocking:

```dart
blocTest<CounterCubit, CounterState>(
  'emits [Loading, Loaded] when loadCounter succeeds',
  build: () {
    when(() => mockGetCounter(any())).thenAnswer((_) async => const Counter(5));
    return CounterCubit(getCounter: mockGetCounter, ...);
  },
  act: (cubit) => cubit.loadCounter(),
  expect: () => [CounterLoading(), CounterLoaded(Counter(5))],
);
```
