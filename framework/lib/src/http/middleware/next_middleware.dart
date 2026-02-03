import 'dart:async';

/// Type alias for the callback that resumes the middleware pipeline.
typedef NextMiddleware = FutureOr<void> Function();
