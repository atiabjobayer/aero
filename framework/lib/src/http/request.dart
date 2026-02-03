import 'dart:convert';
import 'dart:io';

class Request {
  final HttpRequest _req;
  final Map<String, String> params = {};

  Request(this._req);

  String get method => _req.method;
  Uri get uri => _req.uri;
  HttpHeaders get headers => _req.headers;

  Future<String> bodyAsString() =>
      _req.cast<List<int>>().transform(utf8.decoder).join();
  Future<Map<String, dynamic>> bodyAsJson() async {
    final s = await bodyAsString();
    return s.isEmpty ? {} : jsonDecode(s) as Map<String, dynamic>;
  }
}
