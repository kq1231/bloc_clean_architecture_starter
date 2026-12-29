> This starter is archived. Use [kq1231/flutter_riverpod_starter](https://github.com/kq1231/flutter_riverpod_starter) instead.

# BLoC Clean Architecture Starter

Start a Flutter app with Clean Architecture already wired up. Clone this, rename it, and add your first feature.

One small counter feature runs through every layer: data source, repository, use cases, Cubit and page. Copy it when you add your own.

Prefer Riverpod? [The same app with `AsyncNotifier` providers](https://github.com/kq1231/riverpod_architecture_starter) is its twin. Reading the two side by side is a quick way to compare the approaches.

## What you get

- **A domain layer that depends on nothing else in the app.** Repository interfaces live there, and the data layer implements them.
- **One class per use case**, such as `IncrementCounter`.
- **Cubit with sealed states**, so the compiler tells you when a screen forgets one.
- **get_it for dependencies**, registered in a single file: `lib/src/app/injection_container.dart`.
- **A startup flow** with loading, error and retry that keeps deep links working.
- **Dev and prod flavors**, generated with [flutter_flavorizr](https://pub.dev/packages/flutter_flavorizr).
- **Typed routes** with [auto_route](https://pub.dev/packages/auto_route).
- **Notes for AI assistants.** `ARCHITECTURE.md` and the skills in `.kif/` teach a coding assistant the project's conventions.

## How a tap travels

```mermaid
flowchart LR
  P[CounterPage] --> C[CounterCubit]
  C --> U[IncrementCounter<br/>use case]
  U --> I[CounterRepository<br/>interface]
  M[CounterRepositoryImpl] -.implements.-> I
  M --> S[CounterLocalDataSource]
  C -->|CounterState| P
```

| Layer | Holds | Depends on |
| :-- | :-- | :-- |
| Presentation | Pages, Cubits and states | Domain |
| Domain | Entities, use cases and repository interfaces | Nothing |
| Data | Repository implementations, data sources and DTOs | Domain |

A rule about one entity belongs in the entity. A use case runs one business operation. The Cubit only turns results into states for the screen.

[ARCHITECTURE.md](ARCHITECTURE.md) has the full reference.

## Run it

You need a Flutter release with Dart 3.11.5 or newer.

```bash
git clone https://github.com/kq1231/bloc_clean_architecture_starter.git
cd bloc_clean_architecture_starter
flutter pub get
dart run build_runner build
flutter run --flavor dev
```

The `build_runner` step generates the routes, which aren't kept in the repository. Use `--flavor prod` for the production version.

## Make it yours

The rename script uses the macOS version of `sed`, so run it on a Mac:

```bash
./scripts/rename.sh com.mycompany.myapp "My App"
```

The script points the Dart imports at `com_mycompany_myapp`. Set `name: com_mycompany_myapp` in `pubspec.yaml` to match, update the imports in `test/`, then rebuild:

```bash
flutter clean
flutter pub get
dart run build_runner build
dart analyze
```

## Add a feature

```
lib/src/features/my_feature/
├── data/
│   ├── datasources/      where the data comes from
│   ├── models/           DTOs that extend the entity
│   └── repositories/     implements the domain interface
├── domain/
│   ├── entities/         plain Dart, no Flutter
│   ├── repositories/     the interface
│   └── usecases/         one class per operation
└── presentation/
    ├── bloc/             Cubit and sealed states
    └── pages/            @RoutePage() widgets
```

1. Work from the inside out: entity, repository interface, then use cases.
2. Add the data source, the DTO and the repository implementation.
3. Add the Cubit with its states, then the page.
4. Register everything in `injection_container.dart` and add the route to `AppRouter`.
5. Run `dart run build_runner build`.

## License

MIT
