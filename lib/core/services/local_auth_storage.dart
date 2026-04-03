import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthStorage {
  static const String _keyIsFirstLogin = 'is_first_login';
  static const String _keyUserId = 'user_id';
  static const String _keyUserRole = 'user_role';

  // حفظ بيانات تسجيل الدخول لأول مرة
  static Future<void> saveLoginInfo({required String userId, required String userRole}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsFirstLogin, false);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserRole, userRole);
  }

  // التحقق إذا كان أول تسجيل دخول
  static Future<bool> isFirstLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsFirstLogin) ?? true;
  }

  // جلب بيانات المستخدم المخزنة
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserRole);
  }

  // حذف بيانات المستخدم (عند تسجيل الخروج)
  static Future<void> clearLoginInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsFirstLogin);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserRole);
  }
}
