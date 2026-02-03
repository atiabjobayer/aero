import 'dart:io';

import 'package:aero/aero.dart';

import 'package:demo_app/routes.dart';

Future<void> main() async {
  final app = Application();

  // Register global middleware (like Laravel's HTTP kernel)
  app.kernel.addMiddleware(LoggingMiddleware());

  // Register routes (from the demo project). Routes now accept a Router
  // directly so controllers and routes can be registered from a single file.
  registerRoutes(app.router);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  await app.start(port);
}
