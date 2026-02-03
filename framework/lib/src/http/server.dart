import 'dart:io';

import 'request.dart';
import 'response.dart';
import 'router.dart';
import 'kernel.dart';

class HttpServerEngine {
  HttpServer? _server;

  Future<void> start(int port, dynamic app) async {
    final router = app.router as Router;
    final kernel = app.kernel as Kernel;

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);

    await for (final httpReq in _server!) {
      final req = Request(httpReq);
      final res = Response(httpReq.response);

      // Run through middleware pipeline then dispatch
      await kernel.run(req, res, () => router.dispatch(req, res));
    }
  }

  Future<void> stop() async => await _server?.close();
}
