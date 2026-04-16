import 'package:shelf/shelf.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../database/db_connection.dart';
import '../models/user.dart';
import '../utils/jwt_utils.dart';

class UserController {
  // User Registration
  static Future<Response> register(Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body);

      // Validate input
      if (json['fullname'] == null ||
          json['email'] == null ||
          json['phone'] == null ||
          json['password'] == null) {
        return Response(
          400,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Missing required fields',
          }),
        );
      }

      final user = User.fromJson(json);

      // Get database connection
      final conn = await DbConnection().getConnection();

      // Check if email already exists
      try {
        final results = await conn.query(
          'SELECT id FROM users WHERE email = ?',
          [user.email],
        );

        if (results.isNotEmpty) {
          return Response(
            409,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'success': false,
              'message': 'Email already registered',
            }),
          );
        }
      } catch (e) {
        print('❌ Query error: $e');
      }

      // Hash password using SHA256
      final hashedPassword =
          sha256.convert(utf8.encode(user.password)).toString();

      // Insert user
      try {
        await conn.query(
          'INSERT INTO users (fullname, email, phone, password, gender, age, address) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [
            user.fullname,
            user.email,
            user.phone,
            hashedPassword,
            user.gender ?? 'Other',
            user.age,
            user.address,
          ],
        );

        print('✅ User registered successfully: ${user.email}');
        return Response(
          201,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': true,
            'message': 'User registered successfully. Please login.',
          }),
        );
      } catch (e) {
        print('❌ Insert error: $e');
        return Response(
          500,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Registration failed: ${e.toString()}',
          }),
        );
      }
    } catch (e) {
      print('❌ Registration error: $e');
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

  // User Login
  static Future<Response> login(Request request) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body);

      final email = json['email']?.toString().trim();
      final password = json['password']?.toString();

      if (email == null || password == null || email.isEmpty) {
        return Response(
          400,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Email and password are required',
          }),
        );
      }

      final conn = await DbConnection().getConnection();

      // Get user by email
      try {
        final results = await conn.query(
          'SELECT id, fullname, email, phone, password FROM users WHERE email = ?',
          [email],
        );

        if (results.isEmpty) {
          return Response(
            401,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'success': false,
              'message': 'Invalid email or password',
            }),
          );
        }

        final row = results.first.toList();
        final userId = row[0];
        final fullname = _convertToString(row[1]);
        final userEmail = _convertToString(row[2]);
        final phone = _convertToString(row[3]);
        final storedHash = _convertToString(row[4]);

        // Hash input password and compare
        final inputHash = sha256.convert(utf8.encode(password)).toString();

        if (inputHash != storedHash) {
          return Response(
            401,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'success': false,
              'message': 'Invalid email or password',
            }),
          );
        }

        // Generate JWT token
        final token = JwtUtils.generateToken(userId, userEmail);

        print('✅ User logged in successfully: $userEmail');
        return Response.ok(
          jsonEncode({
            'success': true,
            'message': 'Login successful',
            'token': token,
            'user': {
              'id': userId,
              'fullname': fullname,
              'email': userEmail,
              'phone': phone,
            },
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        print('❌ Query error: $e');
        return Response(
          500,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'success': false,
            'message': 'Login error: ${e.toString()}',
          }),
        );
      }
    } catch (e) {
      print('❌ Login error: $e');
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

  // Helper function to convert Blob or any object to String
  static String _convertToString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is int) return value.toString();
    if (value is double) return value.toString();
    if (value is bool) return value.toString();
    if (value is DateTime) return value.toString();
    
    // For Blob or other types, convert to string
    return value.toString();
  }
}