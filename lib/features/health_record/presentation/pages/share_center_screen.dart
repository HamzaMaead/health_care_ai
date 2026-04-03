import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';

class ShareCenterScreen extends StatelessWidget {
  const ShareCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'مركز المشاركة والتصدير',
        hasNotification: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'مشاركة السجل الصحي',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'شارك بياناتك الطبية بشكل آمن مع الأطباء والمختصين مع التحكم الكامل في الصلاحيات ومدة الوصول.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            
            // Share Options
            _buildShareOptionCard(
              context,
              title: 'مشاركة مع طبيب (رمز QR)',
              subtitle: 'السماح للطبيب بمسح الرمز للوصول الفوري',
              icon: Icons.qr_code_scanner,
              color: AppTheme.azureBlue,
              onTap: () => _confirmShare(context, ShareType.qr),
            ),
            
            const SizedBox(height: 32),
            Text(
              'إدارة المرفقات والمشاركات',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 16),
            
            // Management Options
            _buildManagementOptionTile(
              context,
              title: 'الروابط النشطة',
              subtitle: 'إدارة وإلغاء الروابط التي قمت بمشاركتها سابقاً',
              icon: Icons.history,
              onTap: () => context.push('/active_shares'),
            ),
            const SizedBox(height: 12),
            _buildManagementOptionTile(
              context,
              title: 'تصدير كملف (PDF)',
              subtitle: 'تحميل وطباعة ملخص لبياناتك الطبية',
              icon: Icons.picture_as_pdf,
              onTap: () => context.push('/export_pdf'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return MedicalCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManagementOptionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.grey.shade800),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _confirmShare(BuildContext context, ShareType type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.azureBlue),
            SizedBox(width: 8),
            Text('تأكيد المشاركة'),
          ],
        ),
        content: const Text(
          'أنت على وشك البدء في مشاركة أجزاء من سجلك الطبي. في الخطوات التالية، ستقوم بتحديد البيانات التي ترغب بمشاركتها وتحديد مدة صلاحية الوصول.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.azureBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context); // Close dialog
              context.push('/share_data_selection');
            },
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
  }
}

enum ShareType { qr, link }
