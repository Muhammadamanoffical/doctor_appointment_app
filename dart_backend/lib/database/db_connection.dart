import 'package:mysql1/mysql1.dart';

class DbConnection {
  static final DbConnection _instance = DbConnection._internal();
  static MySqlConnection? _connection;

  factory DbConnection() {
    return _instance;
  }

  DbConnection._internal();

  Future<MySqlConnection> getConnection() async {
    try {
      // Create new connection each time (mysql1 doesn't support connection pooling well)
      // Remove the check for closed connection
      if (_connection != null) {
        try {
          // Test if connection is still alive with a simple query
          await _connection!.query('SELECT 1');
          return _connection!;
        } catch (e) {
          print('⚠️ Connection lost, creating new one...');
          _connection = null;
        }
      }

      final conn = await MySqlConnection.connect(
        ConnectionSettings(
          host: 'localhost',
          port: 3306,
          user: 'dart_user',
          password: '123456', // Leave empty if no password set in XAMPP
          db: 'doctor_appointment',
          timeout: Duration(seconds: 15),
        ),
      );

      _connection = conn;
      print('✅ Database connected successfully');
      return conn;
    } catch (e) {
      print('❌ Database connection error: $e');
      rethrow;
    }
  }

  Future<void> closeConnection() async {
    if (_connection != null) {
      try {
        await _connection!.close();
        _connection = null;
        print('✅ Database connection closed');
      } catch (e) {
        print('⚠️ Error closing connection: $e');
      }
    }
  }
}