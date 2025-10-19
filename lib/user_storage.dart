import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class UserStorage {
  static const _userIdKey = 'user_id';
  static const _usernameKey = 'username';
  static const _pointsKey = 'points';

  static Future<void> initializeUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_userIdKey)) {
      final id = const Uuid().v4();
      await prefs.setString(_userIdKey, id);
      await prefs.setInt(_pointsKey, 0);
      await prefs.setString(_usernameKey, '');
    }
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey);
  }

  static Future<int> getPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  static Future<void> setUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
  }

  static Future<void> setPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pointsKey, points);
  }
}
