import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../../core/l10n/app_localizations.dart';

class LanguageThemeScreen extends StatefulWidget {
  const LanguageThemeScreen({super.key});

  @override
  State<LanguageThemeScreen> createState() => _LanguageThemeScreenState();
}

class _LanguageThemeScreenState extends State<LanguageThemeScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final l10n = AppLocalizations(settings.locale);

    return Scaffold(
      appBar: MainAppBar(
        title: l10n.languageTheme,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader(l10n.appLanguage),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                RadioListTile<String>(
                  title: Text(l10n.arabic),
                  value: 'ar',
                  groupValue: settings.locale.languageCode,
                  activeColor: AppTheme.azureBlue,
                  onChanged: (String? value) {
                    if (value != null) {
                      settings.setLocale(value);
                    }
                  },
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  title: Text(l10n.english),
                  value: 'en',
                  groupValue: settings.locale.languageCode,
                  activeColor: AppTheme.azureBlue,
                  onChanged: (String? value) {
                    if (value != null) {
                      settings.setLocale(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(l10n.translate('theme_header') != 'theme_header' ? l10n.translate('theme_header') : 'Theme'),
          SwitchListTile(
            title: Text(l10n.darkMode),
            subtitle: Text(l10n.darkModeSubtitle),
            value: settings.isDarkMode,
            activeColor: AppTheme.azureBlue,
            secondary: Icon(
              settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: AppTheme.azureBlue,
            ),
            onChanged: (val) {
              settings.toggleTheme(val);
            },
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              l10n.translate('theme_note'),
              style: const TextStyle(color: AppTheme.subtitleColor, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
      ),
    );
  }
}
