import 'package:aero/aero.dart';

class HomeController extends Controller {
  Future<void> index() async {
    await response
        .json({'message': 'Welcome to Aero — Modern Backend for Dart'});
  }

  Future<void> show(int id1, int id2) async {
    await response.json({'message': 'Showing item', 'id1': id1, 'id2': id2});
  }

  // Example of parameter validation on a store route.
  Future<void> store() async {
    final data = await request.bodyAsJson();
    try {
      final validated = validate(
          data, {'title': 'required|min:3', 'email': 'required|email'});

      await response.json({'success': true, 'data': validated}, status: 201);
    } on ValidationException catch (e) {
      await response.json({'errors': e.errors}, status: 422);
    }
  }
}
