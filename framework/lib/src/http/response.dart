import 'dart:convert';
import 'dart:io';

class Response {
  final HttpResponse _res;

  Response(this._res);

  int get statusCode => _res.statusCode;
  set statusCode(int v) => _res.statusCode = v;

  void header(String name, String value) => _res.headers.set(name, value);

  Future<void> json(Object? data, {int status = 200}) async {
    header('content-type', 'application/json; charset=utf-8');
    _res.statusCode = status;
    _res.write(jsonEncode(data));
    await _res.close();
  }

  Future<void> text(String data, {int status = 200}) async {
    header('content-type', 'text/plain; charset=utf-8');
    _res.statusCode = status;
    _res.write(data);
    await _res.close();
  }
}
