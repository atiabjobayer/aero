import 'dart:async';

import '../core/errors.dart';
import 'request.dart';
import 'response.dart';
import 'middleware/middleware.dart';

/// Simple HTTP kernel that executes middleware in order.
class Kernel {
  final List<Middleware> _middleware = [];

  /// Adds a single [Middleware] to the pipeline.
  void addMiddleware(Middleware m) => _middleware.add(m);

  /// Adds multiple [Middleware] instances to the pipeline.
  void addMiddlewares(Iterable<Middleware> ms) => _middleware.addAll(ms);

  /// Returns an unmodifiable view of the registered middleware.
  List<Middleware> get middlewares => List.unmodifiable(_middleware);

  /// Removes all registered middleware.
  void clearMiddleware() => _middleware.clear();

  /// Runs the middleware pipeline with a snapshot of the current middleware
  /// list to avoid concurrent modification while executing.
  Future<void> run(
      Request req, Response res, FutureOr<void> Function() finalHandler) async {
    final snapshot = List<Middleware>.from(_middleware);
    var currentIndex = 0;

    Future<void> runner() async {
      try {
        if (currentIndex >= snapshot.length) {
          await finalHandler();
          return;
        }

        final middleware = snapshot[currentIndex++];
        final result = middleware.handle(req, res, runner);
        if (result is Future) await result;
      } catch (e, st) {
        final failedIndex = currentIndex > 0 ? currentIndex - 1 : 0;
        final failed =
            failedIndex < snapshot.length ? snapshot[failedIndex] : null;
        throw KernelException(
            'Error executing middleware at index $failedIndex (${failed?.runtimeType})',
            e,
            st);
      }
    }

    await runner();
  }
}
