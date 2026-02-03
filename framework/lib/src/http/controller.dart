import 'request.dart';
import 'response.dart';
import 'package:aero/src/validation/validation.dart' as validation;

/// Reference to a controller and method name used in route definitions.
class ControllerRef {
  final Type type;
  final String method;
  ControllerRef(this.type, this.method);
}

extension ControllerRefExt on Type {
  /// Allow syntax like `HomeController['show']` in route declarations.
  ControllerRef operator [](String method) => ControllerRef(this, method);
}

/// Base controller class. Controllers extending this class will receive
/// the current [Request] and [Response] via [setContext].
abstract class Controller {
  late Request request;
  late Response response;

  void setContext(Request req, Response res) {
    request = req;
    response = res;
  }

  /// Wrapper for validation helper to keep controllers ergonomic.
  Map<String, dynamic> validate(
          Map<String, dynamic> data, Map<String, String> rules) =>
      validation.validate(data, rules);
}
