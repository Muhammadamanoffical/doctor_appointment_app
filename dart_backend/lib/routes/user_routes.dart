import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';
import '../controllers/user_controller.dart';

final userRoutes = Router()
  ..post('/register', UserController.register)
  ..post('/login', UserController.login);