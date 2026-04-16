import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';
import '../models/appointment.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // ========== USER REGISTRATION ==========
  Future<Map<String, dynamic>> register(User user) async {
    try {
      print('📤 Registering user: ${user.email}');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.usersEndpoint}/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(user.toJson()),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      print('📥 Register Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Registration successful',
          'data': data
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed'
        };
      }
    } catch (e) {
      print('❌ Register Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ========== USER LOGIN ==========
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('📤 Logging in: $email');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.usersEndpoint}/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      print('📥 Login Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Save token and user info
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('userId', data['user']['id'].toString());
        await prefs.setString('userEmail', data['user']['email']);
        await prefs.setString('userFullname', data['user']['fullname']);

        return {'success': true, 'message': 'Login successful', 'data': data};
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed'
        };
      }
    } catch (e) {
      print('❌ Login Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ========== GET TOKEN ==========
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ========== BOOK APPOINTMENT ==========
  Future<Map<String, dynamic>> bookAppointment(Appointment appointment) async {
    try {
      final token = await getToken();
      
      print('📤 Booking appointment...');
      print('Token: $token');
      
      final response = await http
          .post(
            Uri.parse('${ApiConfig.appointmentsEndpoint}/book'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: jsonEncode(appointment.toJson()),
          )
          .timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      print('📥 Booking Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Appointment booked successfully',
          'data': data
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Booking failed'
        };
      }
    } catch (e) {
      print('❌ Booking Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ========== GET APPOINTMENTS ==========
  Future<Map<String, dynamic>> getAppointments() async {
    try {
      final token = await getToken();
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      print('📤 Fetching appointments for user: $userId');

      final response = await http.get(
        Uri.parse('${ApiConfig.appointmentsEndpoint}/user/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
      ).timeout(Duration(seconds: ApiConfig.timeoutSeconds));

      print('📥 Appointments Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': 'Failed to fetch appointments'};
      }
    } catch (e) {
      print('❌ Get Appointments Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ========== LOGOUT ==========
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('userEmail');
    await prefs.remove('userFullname');
    print('✅ User logged out');
  }
}