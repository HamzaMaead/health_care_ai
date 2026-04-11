import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const _localizedValues = {
    'en': {
      'settings': 'Settings',
      'language_theme': 'Language & Theme',
      'app_language': 'App Language',
      'dark_mode': 'Dark Mode',
      'dark_mode_subtitle': 'Enable dark interface to save battery and reduce eye strain',
      'arabic': 'Arabic',
      'english': 'English',
      'theme_note': 'Note: Some theme settings will be applied as part of a later update.',
      'save': 'Save',
    },
    'ar': {
      'settings': 'الإعدادات',
      'language_theme': 'اللغة والمظهر',
      'app_language': 'لغة التطبيق',
      'dark_mode': 'الوضع الليلي (Dark Mode)',
      'dark_mode_subtitle': 'تفعيل الواجهة الداكنة المريحة للعين وتقليل استهلاك البطارية',
      'arabic': 'العربية',
      'english': 'English',
      'theme_note': 'ملاحظة: سيتم تطبيق بعض الإعدادات الخاصة بالمظهر كجزء من التحديث الشامل لاحقاً.',
      'save': 'حفظ',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Common getters for convenience
  String get settings => translate('settings');
  String get languageTheme => translate('language_theme');
  String get appLanguage => translate('app_language');
  String get darkMode => translate('dark_mode');
  String get darkModeSubtitle => translate('dark_mode_subtitle');
  String get arabic => translate('arabic');
  String get english => translate('english');
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
