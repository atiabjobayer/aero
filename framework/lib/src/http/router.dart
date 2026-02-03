import 'dart:async';

import 'dart:mirrors';

import 'request.dart';
import 'response.dart';
import 'route.dart';
import 'controller.dart';
import 'package:aero/aero.dart';

class Router {
  final Application _app;
  final List<Route> _routes = [];

  Router(this._app);

  void get(String path, dynamic handler) =>
      _add('GET', path, _normalize(handler));
  void post(String path, dynamic handler) =>
      _add('POST', path, _normalize(handler));
  void put(String path, dynamic handler) =>
      _add('PUT', path, _normalize(handler));
  void delete(String path, dynamic handler) =>
      _add('DELETE', path, _normalize(handler));

  /// Convenience to register a controller from the Router side so user code
  /// can register controllers in the same file as routes (single place).
  void registerController<T>(T Function() factory,
          {Map<String, Function>? methods}) =>
      _app.registerController<T>(factory, methods: methods);

  RouteHandler _normalize(dynamic handler) {
    // Already a RouteHandler (Request, Response)
    if (handler is RouteHandler) return handler;

    // A ControllerRef like `HomeController['show']`
    if (handler is ControllerRef) {
      final reg = _app.controllerRegistration(handler.type);

      // If a registration exists use it (allows custom factories), otherwise
      // fall back to mirrors to instantiate the controller dynamically.
      if (reg != null) {
        final method = reg.methods[handler.method];
        if (method == null) {
          throw Exception(
              'Controller ${handler.type} has no registered method mapping for "${handler.method}".');
        }

        return (Request req, Response res) async {
          final ctrl = reg.factory() as Controller;
          ctrl.setContext(req, res);
          final parsed = req.params.values.map((v) => _autoParse(v)).toList();
          final args = [ctrl, ...parsed];
          for (var len = args.length; len >= 1; len--) {
            try {
              final result = Function.apply(method, args.sublist(0, len));
              if (result is Future) await result;
              return;
            } on TypeError {
              continue;
            }
          }
          final result = Function.apply(method, [ctrl]);
          if (result is Future) await result;
        };
      }

      // No registration found: use mirrors to reflectively instantiate and
      // call the requested method. This allows one-line controller route
      // declarations without explicit registration (requires controllers
      // to have a zero-argument constructor and to be runnable on the VM).
      return (Request req, Response res) async {
        try {
          final cm = reflectClass(handler.type);
          // default constructor
          final im = cm.newInstance(Symbol(''), []) as InstanceMirror;

          // Try to set request/response context on the instance. Use a
          // try/catch rather than checking declarations so inherited methods
          // (e.g. Controller.setContext) are also detected.
          try {
            im.invoke(Symbol('setContext'), [req, res]);
          } catch (_) {
            // ignore if the method doesn't exist
          }

          final parsed = req.params.values.map((v) => _autoParse(v)).toList();

          // Attempt to invoke with different arities, preferring exact
          // argument counts (controller instance is the receiver in mirrors).
          for (var len = parsed.length; len >= 0; len--) {
            try {
              final args = parsed.sublist(0, len);
              final result = im.invoke(Symbol(handler.method), args).reflectee;
              if (result is Future) await result;
              return;
            } on NoSuchMethodError {
              continue;
            }
          }

          // If nothing matched, attempt calling without params.
          final result = im.invoke(Symbol(handler.method), []).reflectee;
          if (result is Future) await result;
        } catch (e, st) {
          throw Exception(
              'Error invoking controller ${handler.type}.${handler.method}: $e\n$st');
        }
      };
    }

    throw Exception('Unsupported handler type: ${handler.runtimeType}');
  }

  static dynamic _autoParse(String s) {
    final lower = s.toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
    final intVal = int.tryParse(s);
    if (intVal != null) return intVal;
    final doubleVal = double.tryParse(s);
    if (doubleVal != null) return doubleVal;
    return Uri.decodeComponent(s);
  }

  void _add(String method, String path, RouteHandler handler) {
    _routes.add(Route(method, path, handler));
  }

  Future<void> dispatch(Request req, Response res) async {
    for (final r in _routes) {
      final params = r.match(req.method, req.uri);
      if (params != null) {
        req.params.addAll(params);
        final maybe = r.handler(req, res);
        if (maybe is Future) await maybe;
        return;
      }
    }
    // No route matched
    await res.text('Not Found', status: 404);
  }
}
