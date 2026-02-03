import 'dart:async';

import '../request.dart';
import '../response.dart';
import 'next_middleware.dart';
import 'middleware.dart';

class LoggingMiddleware implements Middleware {
  @override
  FutureOr<void> handle(Request req, Response res, NextMiddleware next) async {
    final start = DateTime.now();
    print('→ ${req.method} ${req.uri.path}');
    final result = next();
    if (result is Future) await result;
    final elapsed = DateTime.now().difference(start);
    print('← ${req.method} ${req.uri.path} (${elapsed.inMilliseconds} ms)');
  }
}
