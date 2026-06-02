# BLoC Clean Architecture Starter

A Flutter starter app following [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) with [flutter_bloc](https://pub.dev/packages/flutter_bloc) for state management. Scaffold new projects with a proven, production-ready architecture.

## Architecture

```
Presentation → Domain ← Data
                    ↑
              Data implements
              Domain's interfaces
```

| Layer | Contains | Depends On |
|-------|----------|------------|
| **Presentation** | Widgets, Cubit/BLoC, States | Domain |
| **Domain** | Entities, Use Cases, Repository Interfaces | Nothing |
| **Data** | Repository Implementations, Data Sources, DTOs | Domain |

📖 See [ARCHITECTURE.md](ARCHITECTURE.md) for the full reference.

## What's Included

- ✅ **Feature-first project structure** — organized by domain, not UI
- ✅ **Counter feature** as a reference implementation (domain → data → presentation)
- ✅ **Clean Architecture** — use cases, repository interfaces in domain, data sources as separate classes
- ✅ **Cubit** for state management (BLoC when needed)
- ✅ **Robust app initialization** — loading/error/retry with deep link support
- ✅ **AutoRoute** — declarative routing with code generation
- ✅ **Flavors** — dev & prod via Flutter's `--flavor` flag
- ✅ **get_it** for dependency injection (LazySingleton + CachedFactory only)
- ✅ **No BlocProvider for DI** — always use get_it

## Getting Started

### Run the app

```bash
flutter run --flavor dev
flutter run --flavor prod
```

### Create a new project from this starter

```bash
cp -r bloc_clean_architecture_starter /path/to/my_new_app
cd /path/to/my_new_app
chmod +x scripts/rename.sh
./scripts/rename.sh com.mycompany.myapp "My App"

flutter clean
flutter pub get
dart run build_runner build
dart analyze lib/
```

## Adding a New Feature

Follow the counter feature as a template:

```
lib/src/features/my_feature/
├── data/
│   ├── datasources/       # LocalDataSource, RemoteDataSource
│   ├── models/            # DTOs (MyModel with fromJson/toJson, extends entity)
│   └── repositories/      # MyRepositoryImpl (implements domain interface)
├── domain/
│   ├── entities/          # MyEntity (pure business logic, zero dependencies)
│   ├── repositories/      # MyRepository INTERFACE (abstract class)
│   └── usecases/          # GetMyEntity, CreateMyEntity, etc.
└── presentation/
    ├── bloc/              # MyCubit, MyState (sealed class)
    └── pages/             # MyPage (@RoutePage)
```

1. Create the entity (pure, no dependencies)
2. Create the repository interface in domain
3. Create the use cases (one class per operation)
4. Create the data source
5. Create the model/DTO (extends entity, adds serialization)
6. Create the repository implementation
7. Create the cubit + state
8. Create the page with `@RoutePage()`
9. Register everything in `injection_container.dart`
10. Add route in `AppRouter` and run `dart run build_runner build`

## Where Does Business Logic Go?

1. **Entity** — pure transformations (`counter.increment()`)
2. **Use Case** — single business operation, depends on repo interface
3. **Cubit** — only manages UI state, delegates to use cases

## KIF Integration

| Type | File | Purpose |
|------|------|---------|
| Rule | `.kif/rules/read_architecture.md` | Auto-read ARCHITECTURE.md at conversation start |
| Skill | `.kif/skills/flavors/` | Add/remove flavor configurations |
| Skill | `.kif/skills/rename-starter/` | Clone and rename the starter app |
| Skill | `.kif/skills/auto-route/` | AutoRoute patterns and usage guide |
| Skill | `.kif/skills/bloc_patterns/` | BLoC/Cubit + get_it DI conventions |

## License

MIT