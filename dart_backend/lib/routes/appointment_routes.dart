import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';
import '../controllers/appointment_controller.dart';

final appointmentRoutes = Router()
  ..post('/book', AppointmentController.bookAppointment)
  ..get('/user/<userId>', AppointmentController.getAppointments);