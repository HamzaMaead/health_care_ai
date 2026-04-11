import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthStorage {
  static const String _keyIsFirstLogin = 'is_first_login';
  static const String _keyUserId = 'user_id';
  static const String _keyUserRole = 'user_role';
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyAppLockEnabled = 'app_lock_enabled';

  // حفظ بيانات تسجيل الدخول
  static Future<void> saveLoginInfo({required String userId, required String userRole}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserRole, userRole);
  }

  // تمييز انتهاء أول تسجيل دخول
  static Future<void> setFirstLoginStatus(bool isFirst) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsFirstLogin, isFirst);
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

  // إعدادات البصمة وقفل التطبيق
  static Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometricEnabled, enabled);
  }

  static Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBiometricEnabled) ?? false;
  }

  static Future<void> setAppLockEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAppLockEnabled, enabled);
  }

  static Future<bool> isAppLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAppLockEnabled) ?? false;
  }

  // حذف بيانات المستخدم (عند تسجيل الخروج)
  static Future<void> clearLoginInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserRole);
    // Note: We might want to keep biometric/lock settings if they are device-specific,
    // but usually, it's safer to clear on logout.
    await prefs.remove(_keyBiometricEnabled);
    await prefs.remove(_keyAppLockEnabled);
  }
}
