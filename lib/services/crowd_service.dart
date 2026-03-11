import 'api_service.dart';

class CrowdService {
  /// Fetches the live crowd count from the backend.
  static Future<int> getCrowd() async {
    return await ApiService.getCrowd();
  }

  /// Marks the user as inside the gym via the backend.
  static Future<void> enterGym(int userId) async {
    await ApiService.enterGym(userId);
  }

  /// Marks the user as outside the gym via the backend.
  static Future<void> leaveGym(int userId) async {
    await ApiService.leaveGym(userId);
  }
}