class ApiConfig {
  // ⚠️ IMPORTANT: Change this to your machine's IP address
  // For Android Emulator: http://10.0.2.2:3000
  // For Physical Device: http://YOUR_PC_IP:3000
  // To find your IP: Open Command Prompt and type: ipconfig
  
  static const String baseUrl = 'http://192.168.218.124:3000/api';
  
  static const String usersEndpoint = '$baseUrl/users';
  static const String appointmentsEndpoint = '$baseUrl/appointments';
  
  static const int timeoutSeconds = 30;
}