import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

class JwtUtils {
  static const String secretKey = 'doctor_appointment_secret_key_2026';

  // Generate JWT token
  static String generateToken(int userId, String email) {
    try {
      final jwt = JWT({
        'userId': userId,
        'email': email,
        'iat': DateTime.now().millisecondsSinceEpoch,
        'exp': DateTime.now().add(Duration(days: 30)).millisecondsSinceEpoch,
      });

      final token = jwt.sign(SecretKey(secretKey));
      return token;
    } catch (e) {
      throw Exception('Token generation failed: $e');
    }
  }

  // Verify JWT token
  static bool verifyToken(String token) {
    try {
      JWT.verify(token, SecretKey(secretKey));
      return true;
    } catch (e) {
      print('❌ Token verification error: $e');
      return false;
    }
  }

  // Decode JWT token
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      final decoded = JWT.verify(token, SecretKey(secretKey));
      return decoded.payload as Map<String, dynamic>;
    } catch (e) {
      print('❌ Token decode error: $e');
      return null;
    }
  }
}