# Read Architecture Before Working

Before making any changes to this project, read the architecture document:

```
@Kif READ ARCHITECTURE.md
```

This ensures you understand the layering, naming conventions, and where business logic belongs. The architecture follows Clean Architecture with BLoC/Cubit and must be followed consistently.

Key rules to remember:
- Repository interfaces live in the domain layer, implementations in data
- Use cases encapsulate business operations
- Only use `registerLazySingleton` and `registerCachedFactory` for DI (never `registerFactory`)
- Never use BlocProvider for DI — always use get_it
- Use Cubit by default, BLoC only when event-driven patterns are needed
