import 'package:aero/aero.dart';
import 'src/controllers/home_controller.dart';

void registerRoutes(Router router) {
  // Routes are now single-line references and do not need explicit
  // controller registration — router will instantiate controllers reflectively.
  router.get('/', HomeController['index']);
  router.get('/items/:id1/:id2', HomeController['show']);

  // Example POST route that uses validation in the controller.
  router.post('/items', HomeController['store']);
}
