import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import '../lib/controllers/user_controller.dart';
import '../lib/controllers/appointment_controller.dart';

void main(List<String> args) async {
  final router = Router();

  // ========== USER ROUTES ==========
  router.post('/api/users/register', (shelf.Request request) async {
    return await UserController.register(request);
  });

  router.post('/api/users/login', (shelf.Request request) async {
    return await UserController.login(request);
  });

  // ========== APPOINTMENT ROUTES ==========
  router.post('/api/appointments/book', (shelf.Request request) async {
    return await AppointmentController.bookAppointment(request);
  });

  router.get('/api/appointments/user/<userId>', (shelf.Request request, String userId) async {
    return await AppointmentController.getAppointments(request, userId);
  });

  // ========== CORS PREFLIGHT ==========
  router.options('/<_|.*>', (shelf.Request request) {
    return shelf.Response.ok('', headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    });
  });

  // ========== 404 HANDLER ==========
  router.all('/<_|.*>', (shelf.Request request) {
    return shelf.Response.notFound(
      '{"success": false, "message": "Endpoint not found: ${request.url.path}"}',
      headers: {'Content-Type': 'application/json'},
    );
  });

  // ========== MIDDLEWARE ==========
  final handler = shelf.Pipeline()
      .addMiddleware(shelf.logRequests())
      .addMiddleware(_addCorsHeaders())
      .addHandler(router.call);

  // ========== START SERVER ==========
  final server = await shelf_io.serve(handler, '0.0.0.0', 3000);
  
  print('\n');
  print('█' * 80);
  print('█' + ' ' * 78 + '█');
  print('█  ' + '✅ DOCTOR APPOINTMENT BACKEND SERVER STARTED SUCCESSFULLY!'.padRight(76) + '█');
  print('█' + ' ' * 78 + '█');
  print('█' * 80);
  print('');
  print('  📍 Server URL: http://0.0.0.0:${server.port}');
  print('  🌐 Access from: http://192.168.1.5:${server.port} (replace IP)');
  print('  📊 Database: doctor_appointment (XAMPP MySQL)');
  print('  🔐 CORS: Enabled for all origins');
  print('');
  print('█' * 80);
  print('█' + ' ' * 78 + '█');
  print('█  📋 AVAILABLE ENDPOINTS:'.padRight(79) + '█');
  print('█' + ' ' * 78 + '█');
  print('█' * 80);
  print('');
  print('  1️⃣  REGISTER USER');
  print('      POST   http://192.168.1.5:${server.port}/api/users/register');
  print('');
  print('  2️⃣  LOGIN USER');
  print('      POST   http://192.168.1.5:${server.port}/api/users/login');
  print('');
  print('  3️⃣  BOOK APPOINTMENT');
  print('      POST   http://192.168.1.5:${server.port}/api/appointments/book');
  print('');
  print('  4️⃣  GET MY APPOINTMENTS');
  print('      GET    http://192.168.1.5:${server.port}/api/appointments/user/1');
  print('');
  print('█' * 80);
  print('');
}

// Add CORS headers middleware
shelf.Middleware _addCorsHeaders() {
  return (innerHandler) => (request) async {
    if (request.method == 'OPTIONS') {
      return shelf.Response.ok('', headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      });
    }

    final response = await innerHandler(request);
    return response.change(headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    });
  };
}