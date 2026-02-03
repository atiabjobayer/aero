# Aero — Dart web framework (in active development) 🚧

**Status:** This project is in active development. APIs and behavior may change.

Aero is a small web framework for Dart focusing on clarity, developer ergonomics, and a minimal core that is easy to extend. It provides a lightweight routing system, controller patterns, middleware kernel, and simple validation out of the box.

---

## Quick highlights ✅

- Single import: `import 'package:aero/aero.dart';`
- Controller base class with automatic Request/Response injection
- Clean route declarations using controller references: `router.get('/items/:id', HomeController['show'])`
- Automatic route parameter parsing (int, double, bool, string)
- Middleware pipeline and simple HTTP kernel for request lifecycle control
- Lightweight validation helper used from controllers

---

## Getting started

1. Add the package (local path while in development):

```yaml
# demo/pubspec.yaml
dependencies:
  aero:
    path: ../framework
```

2. Import the public API barrel and register routes:

```dart
import 'package:aero/aero.dart';
import 'src/controllers/home_controller.dart';

void registerRoutes(Router router) {
  router.get('/', HomeController['index']);
  router.get('/items/:id1/:id2', HomeController['show']);
  router.post('/items', HomeController['store']);
}
```

3. Start the application:

```dart
final app = Application();
app.kernel.addMiddleware(LoggingMiddleware());
registerRoutes(app.router);
await app.start(8080);
```

---

## Controller basics

- Extend `Controller` and use `request` / `response` properties.
- Validation helper: `validate(requestData, rules)` throws `ValidationException` on failure.

Example:

```dart
class HomeController extends Controller {
  Future<void> show(int id) async {
    await response.json({'id': id});
  }
}
```

## Roadmap & recommended next steps ✨

- Add optional codegen to generate controller method maps (removes runtime mirrors, supports AOT)
- Add global exception middleware to standardize error responses (e.g., ValidationException -> 422)
- Expand validation rule set and add unit tests for core behavior
- Add more examples and integration tests

---

## Contributing

Contributions are welcome — please open issues for bugs and feature requests and send PRs with tests where possible.

---

## License

MIT
