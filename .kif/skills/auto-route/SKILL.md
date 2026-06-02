---
name: auto_route
description: "Guide for using AutoRoute in this project — adding routes, navigation, guards, and nested routes."
triggers:
  - add route
  - new route
  - navigation
  - auto route
  - autoroute
  - deep link
  - route guard
  - nested route
tools_required:
  - "@Kif READ"
  - "@Kif SEARCH_AND_REPLACE"
  - "@Kif CREATE"
  - "@Kif RUN"
tags: [routing, navigation, autoroute, deep-links]
---

# AutoRoute Skill

## Overview

This project uses [AutoRoute](https://pub.dev/packages/auto_route) for declarative routing with code generation. The router is configured in `lib/src/routing/app_router.dart`.

## Adding a New Route

### 1. Create your page widget with `@RoutePage()` annotation

```dart
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Products')));
  }
}
```

### 2. Register the route in AppRouter

```dart
@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: CounterRoute.page, path: '/', initial: true),
    AutoRoute(page: ProductRoute.page, path: '/products'),
  ];
}
```

### 3. Run code generation

```bash
dart run build_runner watch -d
```

### 4. Navigate to the route

```dart
context.router.push(const ProductRoute());
```

## Passing Arguments

Add parameters to the page widget:

```dart
@RoutePage()
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    @PathParam('id') required this.productId,
  });

  final String productId;
}
```

Navigate: `context.router.push(ProductDetailRoute(productId: '123'))`

## Navigation Methods

| Method | Description |
|--------|-------------|
| `context.router.push(Route())` | Push a route onto the stack |
| `context.router.replace(Route())` | Replace current route |
| `context.router.maybePop()` | Pop the current route |

## Gotchas

- Run `dart run build_runner build` after adding/modifying routes
- Generated file is `app_router.gr.dart` (use `part` directive, not `import`)
- `@RoutePage()` goes on the page widget, not the cubit
- Deep links work because router is initialized in the first frame via `MaterialApp.router`
