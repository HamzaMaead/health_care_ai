import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _langKey = 'language_code';
  static const String _medRemindKey = 'medication_reminders';
  static const String _measRemindKey = 'measurement_reminders';
  static const String _apptRemindKey = 'appointment_reminders';
  static const String _abnormalAlertKey = 'abnormal_alerts';
  static const String _dailyTimeKey = 'daily_reminder_time';
  static const String _freqKey = 'reminder_frequency';
  static const String _backupKey = 'backup_option';
  
  // Privacy Keys
  static const String _doctorsAccessKey = 'doctors_access';
  static const String _emergencyAccessKey = 'emergency_access';
  static const String _researchAccessKey = 'research_access';

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('ar');

  // Notification Toggles
  bool _medicationReminders = true;
  bool _measurementReminders = true;
  bool _appointmentReminders = true;
  bool _abnormalAlerts = true;
  String _dailyReminderTime = '08:00';
  String _reminderFrequency = 'يومياً';
  String _backupOption = 'النسخ السحابي (يوصى به)';

  // Privacy Toggles
  bool _doctorsAccess = true;
  bool _emergencyAccess = true;
  bool _researchAccess = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get medicationReminders => _medicationReminders;
  bool get measurementReminders => _measurementReminders;
  bool get appointmentReminders => _appointmentReminders;
  bool get abnormalAlerts => _abnormalAlerts;
  String get dailyReminderTime => _dailyReminderTime;
  String get reminderFrequency => _reminderFrequency;
  String get backupOption => _backupOption;
  
  bool get doctorsAccess => _doctorsAccess;
  bool get emergencyAccess => _emergencyAccess;
  bool get researchAccess => _researchAccess;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load Theme
    final themeIndex = prefs.getInt(_themeKey);
    if (themeIndex != null && themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    } else {
      _themeMode = ThemeMode.light; // Default to Light instead of System
    }

    // Load Locale
    final langCode = prefs.getString(_langKey) ?? 'ar';
    _locale = Locale(langCode);

    // Load Notifications
    _medicationReminders = prefs.getBool(_medRemindKey) ?? true;
    _measurementReminders = prefs.getBool(_measRemindKey) ?? true;
    _appointmentReminders = prefs.getBool(_apptRemindKey) ?? true;
    _abnormalAlerts = prefs.getBool(_abnormalAlertKey) ?? true;
    _dailyReminderTime = prefs.getString(_dailyTimeKey) ?? '08:00';
    _reminderFrequency = prefs.getString(_freqKey) ?? 'يومياً';
    _backupOption = prefs.getString(_backupKey) ?? 'النسخ السحابي (يوصى به)';

    // Load Privacy
    _doctorsAccess = prefs.getBool(_doctorsAccessKey) ?? true;
    _emergencyAccess = prefs.getBool(_emergencyAccessKey) ?? true;
    _researchAccess = prefs.getBool(_researchAccessKey) ?? false;
    
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, _themeMode.index);
  }

  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, languageCode);
  }

  Future<void> setMedicationReminders(bool value) async {
    _medicationReminders = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_medRemindKey, value);
  }

  Future<void> setMeasurementReminders(bool value) async {
    _measurementReminders = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_measRemindKey, value);
  }

  Future<void> setAppointmentReminders(bool value) async {
    _appointmentReminders = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_apptRemindKey, value);
  }

  Future<void> setAbnormalAlerts(bool value) async {
    _abnormalAlerts = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_abnormalAlertKey, value);
  }

  Future<void> setDailyReminderTime(String value) async {
    _dailyReminderTime = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dailyTimeKey, value);
  }

  Future<void> setReminderFrequency(String value) async {
    _reminderFrequency = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_freqKey, value);
  }

  Future<void> setBackupOption(String value) async {
    _backupOption = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backupKey, value);
  }

  // Privacy Setters
  Future<void> setDoctorsAccess(bool value) async {
    _doctorsAccess = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doctorsAccessKey, value);
  }

  Future<void> setEmergencyAccess(bool value) async {
    _emergencyAccess = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_emergencyAccessKey, value);
  }

  Future<void> setResearchAccess(bool value) async {
    _researchAccess = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_researchAccessKey, value);
  }

  bool get isDarkMode => _themeMode == ThemeMode.dark;
}
