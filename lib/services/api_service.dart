import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator uses 10.0.2.2 to reach host localhost.
  // For iOS simulator / desktop / web, use localhost directly.
  static String get baseUrl {
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {
      // Platform not available (e.g. web) – fall through to localhost.
    }
    return 'http://localhost:8000';
  }

  /// POST /login  →  returns userId on success, throws on failure.
  static Future<int> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.containsKey('user_id')) {
        return data['user_id'] as int;
      }
      throw Exception(data['error'] ?? 'Login failed');
    }
    throw Exception('Server error: ${response.statusCode}');
  }

  /// GET /crowd  →  returns current crowd count.
  static Future<int> getCrowd() async {
    final response = await http.get(Uri.parse('$baseUrl/crowd'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['current_crowd'] as int;
    }
    throw Exception('Failed to fetch crowd: ${response.statusCode}');
  }

  /// POST /enter  →  mark user as inside the gym.
  static Future<void> enterGym(int userId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/enter'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to enter gym: ${response.statusCode}');
    }
  }

  /// POST /leave  →  mark user as outside the gym.
  static Future<void> leaveGym(int userId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/leave'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to leave gym: ${response.statusCode}');
    }
  }
}
