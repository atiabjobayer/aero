import 'dart:async';

import 'request.dart';
import 'response.dart';

typedef RouteHandler = FutureOr<void> Function(Request req, Response res);

/// Represents a single route and its matching logic. Kept public so router
/// can construct and inspect routes easily.
class Route {
  final String method;
  final String path;
  final RouteHandler handler;
  final List<String> _segments;

  Route(this.method, this.path, this.handler)
      : _segments = path.split('/').where((s) => s.isNotEmpty).toList();

  Map<String, String>? match(String method, Uri uri) {
    if (this.method.toUpperCase() != method.toUpperCase()) return null;
    final uriSegs = uri.path.split('/').where((s) => s.isNotEmpty).toList();
    if (uriSegs.length != _segments.length) return null;
    final params = <String, String>{};
    for (var i = 0; i < _segments.length; i++) {
      final routeSeg = _segments[i];
      final uriSeg = uriSegs[i];
      if (routeSeg.startsWith(':')) {
        params[routeSeg.substring(1)] = Uri.decodeComponent(uriSeg);
      } else if (routeSeg != uriSeg) {
        return null;
      }
    }
    return params;
  }
}
