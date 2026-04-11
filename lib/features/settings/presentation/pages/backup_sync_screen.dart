import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/settings_provider.dart';

class BackupSyncScreen extends StatefulWidget {
  const BackupSyncScreen({super.key});

  @override
  State<BackupSyncScreen> createState() => _BackupSyncScreenState();
}

class _BackupSyncScreenState extends State<BackupSyncScreen> {
  bool _isSyncing = false;

  void _syncNow() {
    setState(() {
      _isSyncing = true;
    });
    
    // Simulate sync
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تمت المزامنة والنسخ الاحتياطي بنجاح.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: const MainAppBar(
        title: 'النسخ الاحتياطي والمزامنة',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusCard(),
            const SizedBox(height: 32),
            _buildSectionHeader('المزامنة اليدوية'),
            ElevatedButton.icon(
              onPressed: _isSyncing ? null : _syncNow,
              icon: _isSyncing 
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: AppTheme.pureWhite, strokeWidth: 2))
                  : const Icon(Icons.sync),
              label: Text(_isSyncing ? 'جارِ المزامنة...' : 'مزامنة البيانات الآن'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader('خيارات النسخ الاحتياطي'),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('النسخ السحابي (يوصى به)'),
                    subtitle: const Text('حفظ البيانات بأمان على الخوادم السحابية للوصول إليها من أي جهاز.'),
                    value: 'النسخ السحابي (يوصى به)',
                    groupValue: settings.backupOption,
                    activeColor: AppTheme.azureBlue,
                    onChanged: (String? value) {
                      if (value != null) settings.setBackupOption(value);
                    },
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    title: const Text('النسخ المحلي فقط'),
                    subtitle: const Text('الاحتفاظ بالبيانات على وحدة تخزين جهازك فقط. يحذرك هذا الخيار من فقدان البيانات في حال ضياع الجهاز.'),
                    value: 'النسخ المحلي فقط',
                    groupValue: settings.backupOption,
                    activeColor: AppTheme.azureBlue,
                    onChanged: (String? value) {
                      if (value != null) settings.setBackupOption(value);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.emeraldGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.emeraldGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_done, color: AppTheme.emeraldGreen, size: 48),
          const SizedBox(height: 12),
          Text(
            'حالة الاتصال: متصل (Online)',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: AppTheme.emeraldGreen,
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'آخر مزامنة: اليوم، 09:10 صباحاً',
            style: Theme.of(context).textTheme.bodyMedium,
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
