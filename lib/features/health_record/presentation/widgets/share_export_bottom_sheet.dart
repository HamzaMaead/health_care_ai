import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/export_pdf_screen.dart';

class ShareExportBottomSheet extends StatelessWidget {
  const ShareExportBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'مركز المشاركة والتصدير',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: AppTheme.softCrimson, size: 32),
            title: const Text('تصدير بصيغة PDF', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('إنشاء تقرير شامل أو مخصص للسجل الصحي'),
            onTap: () {
              Navigator.pop(context); // Close bottom sheet
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExportPdfScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.share, color: AppTheme.azureBlue, size: 32),
            title: const Text('مشاركة رابط مؤمن', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('مشاركة السجل عبر رابط مؤقت'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
