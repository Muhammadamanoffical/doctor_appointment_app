import 'package:shelf/shelf.dart';
import 'dart:convert';
import '../database/db_connection.dart';
import '../models/appointment.dart';
import '../utils/jwt_utils.dart';

class AppointmentController {
  // Book Appointment
  static Future<Response> bookAppointment(Request request) async {
    try {
      // Verify token
      final authHeader = request.headers['authorization'];
      if (authHeader == null || authHeader.isEmpty) {
        return Response(
          401,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Missing authorization token',
          }),
        );
      }

      final token = authHeader.replaceFirst('Bearer ', '').trim();
      if (!JwtUtils.verifyToken(token)) {
        return Response(
          401,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Invalid or expired token',
          }),
        );
      }

      final body = await request.readAsString();
      final json = jsonDecode(body);

      // Validate input
      if (json['user_id'] == null ||
          json['doctor_id'] == null ||
          json['appointment_date'] == null ||
          json['appointment_time'] == null ||
          json['reason'] == null) {
        return Response(
          400,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Missing required fields',
          }),
        );
      }

      final appointment = Appointment.fromJson(json);
      final conn = await DbConnection().getConnection();

      // Check if doctor is available at this time
      try {
        final existingAppointments = await conn.query(
          'SELECT id FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND appointment_time = ? AND status != "Cancelled"',
          [
            appointment.doctorId,
            appointment.appointmentDate,
            appointment.appointmentTime
          ],
        );

        if (existingAppointments.isNotEmpty) {
          return Response(
            409,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'success': false,
              'message': 'Doctor is not available at this time. Please select another slot.',
            }),
          );
        }

        // Insert appointment
        await conn.query(
          'INSERT INTO appointments (user_id, doctor_id, appointment_date, appointment_time, reason, status) VALUES (?, ?, ?, ?, ?, ?)',
          [
            appointment.userId,
            appointment.doctorId,
            appointment.appointmentDate,
            appointment.appointmentTime,
            appointment.reason,
            'Pending',
          ],
        );

        print('✅ Appointment booked successfully for user: ${appointment.userId}');
        return Response(
          201,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': true,
            'message': 'Appointment booked successfully',
          }),
        );
      } catch (e) {
        print('❌ Appointment booking error: $e');
        return Response(
          500,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Booking failed: ${e.toString()}',
          }),
        );
      }
    } catch (e) {
      print('❌ Book appointment error: $e');
      return Response(
        500,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'success': false,
          'message': 'Server error: ${e.toString()}',
        }),
      );
    }
  }

  // Get user appointments
  static Future<Response> getAppointments(Request request, String userId) async {
    try {
      // Verify token
      final authHeader = request.headers['authorization'];
      if (authHeader == null || authHeader.isEmpty) {
        return Response(
          401,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Missing authorization token',
          }),
        );
      }

      final token = authHeader.replaceFirst('Bearer ', '').trim();
      if (!JwtUtils.verifyToken(token)) {
        return Response(
          401,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Invalid or expired token',
          }),
        );
      }

      final userIdInt = int.tryParse(userId);
      if (userIdInt == null) {
        return Response(
          400,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Invalid user ID',
          }),
        );
      }

      final conn = await DbConnection().getConnection();

      try {
        final results = await conn.query(
          '''SELECT a.id, a.user_id, a.doctor_id, a.appointment_date, a.appointment_time, 
             a.reason, a.status, a.notes, d.name, d.specialization
             FROM appointments a
             JOIN doctors d ON a.doctor_id = d.id
             WHERE a.user_id = ?
             ORDER BY a.appointment_date DESC, a.appointment_time DESC''',
          [userIdInt],
        );

        print('✅ Found ${results.length} appointments for user: $userIdInt');

        final List<Map<String, dynamic>> appointments = [];

        for (var row in results) {
          final list = row.toList();

          // Extract and convert values
          final id = list[0];
          final userId = list[1];
          final doctorId = list[2];
          final appointmentDate = _formatDate(list[3]);
          final appointmentTime = _formatTime(list[4]);
          final reason = _convertToString(list[5]);
          final status = _convertToString(list[6]);
          final notes = list[7] != null ? _convertToString(list[7]) : null;
          final doctorName = _convertToString(list[8]);
          final specialization = _convertToString(list[9]);

          appointments.add({
            'id': id,
            'user_id': userId,
            'doctor_id': doctorId,
            'appointment_date': appointmentDate,
            'appointment_time': appointmentTime,
            'reason': reason,
            'status': status,
            'notes': notes,
            'doctor_name': doctorName,
            'specialization': specialization,
          });
        }

        print('✅ Successfully converted ${appointments.length} appointments to JSON');
        return Response.ok(
          jsonEncode(appointments),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        print('❌ Query error: $e');
        return Response(
          500,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Error fetching appointments: ${e.toString()}',
          }),
        );
      }
    } catch (e) {
      print('❌ Get appointments error: $e');
      return Response(
        500,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'success': false,
          'message': 'Server error: ${e.toString()}',
        }),
      );
    }
  }

  // Helper function to format date
  static String _formatDate(dynamic value) {
    if (value == null) return '';
    try {
      String dateStr = value.toString();
      // Remove time component if exists
      if (dateStr.contains('T')) {
        dateStr = dateStr.split('T')[0];
      }
      if (dateStr.contains(' ')) {
        dateStr = dateStr.split(' ')[0];
      }
      return dateStr;
    } catch (e) {
      print('Error formatting date: $e');
      return '';
    }
  }

  // Helper function to format time
  static String _formatTime(dynamic value) {
    if (value == null) return '';
    try {
      String timeStr = value.toString();
      // Extract only HH:mm
      if (timeStr.contains(':')) {
        List<String> parts = timeStr.split(':');
        if (parts.length >= 2) {
          return '${parts[0]}:${parts[1]}';
        }
      }
      return timeStr;
    } catch (e) {
      print('Error formatting time: $e');
      return '';
    }
  }

  // Helper function to convert any object to String
  static String _convertToString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    if (value is bool) return value.toString();
    if (value is DateTime) return value.toIso8601String();

    // For Blob or other unknown types
    return value.toString();
  }
}