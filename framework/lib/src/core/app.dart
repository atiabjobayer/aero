library aero.core.app;

import 'package:aero/src/http/router.dart';
import 'package:aero/src/http/server.dart';
import 'package:aero/src/http/kernel.dart';

/// The Application is the central IoC container and entry point.
/// Keep it small for now — it owns the router, kernel (middleware pipeline) and the server engine.
class Application {
  late final Router router;
  final Kernel kernel = Kernel();
  final _engine = HttpServerEngine();

  Application() {
    router = Router(this);
  }

  final Map<Type, _ControllerRegistration> _controllers = {};

  /// Register a controller factory and optional method mappings. Method map
  /// should map method name to a function of signature `(controller, ...args)`.
  void registerController<T>(T Function() factory,
      {Map<String, Function>? methods}) {
    _controllers[T] = _ControllerRegistration(factory, methods ?? {});
  }

  _ControllerRegistration? controllerRegistration(Type t) => _controllers[t];

  void bind<T>(T instance) {
    // Simple manual container binding could go here.
    // For now it's a placeholder to follow Laravel's bind/service container idea.
    // e.g. _bindings[T] = instance;
    // Extend as needed later.
  }

  Future<void> start(int port) async {
    print('Starting Darty server on http://localhost:$port');
    await _engine.start(port, this);
  }
}

class _ControllerRegistration<T> {
  final T Function() factory;
  final Map<String, Function> methods;
  _ControllerRegistration(this.factory, this.methods);
}
