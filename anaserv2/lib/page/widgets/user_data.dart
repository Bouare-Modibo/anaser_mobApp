import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  static Future<void> storeUserData(String token, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('AgentToken', token);
    await prefs.setString('email', email);
  }

  static Future<String?> getAgentToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('AgentToken');
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email');
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('AgentToken');
    await prefs.remove('email');
  }
}
