import 'dart:async';

import '../request.dart';
import '../response.dart';
import 'next_middleware.dart';

/// Implement this to create middleware that can participate in the request
/// handling pipeline. The `next` callback resumes execution of the pipeline.
abstract class Middleware {
  FutureOr<void> handle(Request req, Response res, NextMiddleware next);
}
