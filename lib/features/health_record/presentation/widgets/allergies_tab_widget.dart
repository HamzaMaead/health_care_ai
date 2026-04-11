import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/add_allergy_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class AllergiesTabWidget extends StatelessWidget {
  const AllergiesTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('allergies');
    
    // Potential AI alerts / severe allergies
    final highRiskAllergies = records.where((r) => (r['severity'] ?? '').toString().contains('شديد')).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 160), // Clear 120px BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (highRiskAllergies.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 20, top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.softCrimson.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.softCrimson.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppTheme.softCrimson, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'حسابات الحساسية الشديدة',
                        style: TextStyle(color: AppTheme.softCrimson, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...highRiskAllergies.map((a) => Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 6, color: AppTheme.softCrimson),
                        const SizedBox(width: 8),
                        Text(a['title'] ?? '', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          if (records.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40.0),
                child: Text('لا توجد حساسيات مسجلة', style: TextStyle(color: AppTheme.subtitleColor)),
              ),
            )
          else
            ...records.map((record) {
              final severity = record['severity'] ?? 'متوسطة';
              return HealthRecordCard(
                title: record['title'] ?? '',
                subtitle: record['reaction'] ?? 'تفاعل غير محدد',
                status: severity,
                statusColor: _getSeverityColor(severity),
                icon: Icons.do_not_disturb_alt,
                details: {
                  'المسبب': record['title'] ?? '',
                  'نوع التفاعل': record['reaction'] ?? '',
                  'الشدة': severity,
                  'تاريخ الاكتشاف': record['onsetDate'] ?? record['subtitle'] ?? '',
                  'ملاحظات': record['notes'] ?? '',
                },
                onEdit: () {
                  context.push('/add_allergy', extra: {
                    'isEditing': true,
                    'initialData': {
                      'id': record['id'],
                      'allergen': record['title'],
                      'reaction': record['reaction'],
                      'severity': severity,
                      'onsetDate': record['onsetDate'],
                      'notes': record['notes'],
                    },
                  });
                },
                onDelete: () {
                  context.read<HealthRecordProvider>().deleteRecord('allergies', record['id']);
                },
              );
            }),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/add_allergy'),
            icon: const Icon(Icons.add_circle_outline, size: 20),
            label: const Text('إضافة حساسية جديدة'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    if (severity.contains('شديد')) return AppTheme.softCrimson;
    if (severity.contains('متوسط')) return Colors.orange;
    return AppTheme.emeraldGreen;
  }
}
