import 'package:flutter/material.dart';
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
    final alerts = provider.getRecords('alerts');
    final records = provider.getRecords('allergies');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (alerts.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  right: BorderSide(color: Colors.orange.shade300, width: 4),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'تنبيهات هامة',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.warning, color: Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...alerts.map((alert) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: _buildAlertItem(context, alert['title'] ?? '', alert['subtitle'] ?? ''),
                  )),
                ],
              ),
            ),
          if (alerts.isNotEmpty) const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'الحساسيات المسجلة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.do_not_disturb_alt, color: AppTheme.softCrimson),
            ],
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            const Center(child: Text('لا توجد حساسيات مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildAllergyCard(
                context: context,
                id: record['id'] ?? '',
                title: 'حساسية من ${record['title']}',
                type: record['type'] ?? '',
                severity: record['severity'] ?? '',
                symptoms: record['symptoms'] ?? '',
                date: record['subtitle'] ?? '',
                treatment: record['treatment'] ?? '',
                notes: record['notes'] ?? '',
                status: record['severity'] ?? '',
                statusColor: (record['severity'] ?? '').toString().contains('خطيرة') ? AppTheme.softCrimson : Colors.orange,
                icon: Icons.remove_circle,
                iconColor: (record['severity'] ?? '').toString().contains('خطيرة') ? AppTheme.softCrimson : Colors.orange,
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddAllergyScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة حساسية جديدة'),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(BuildContext context, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.close, size: 16, color: Colors.black54),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.brown),
              children: [
                TextSpan(text: title, style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: ' - $description'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllergyCard({
    required BuildContext context,
    required String id,
    required String title,
    required String type,
    required String severity,
    required String symptoms,
    required String date,
    required String treatment,
    required String notes,
    required String status,
    required Color statusColor,
    IconData? icon,
    Color? iconColor,
    String? iconEmoji,
  }) {
    return HealthRecordCard(
      title: title,
      subtitle: date,
      status: status,
      statusColor: statusColor,
      icon: icon,
      iconColor: iconColor,
      iconEmoji: iconEmoji,
      details: {
        'نوع الحساسية': type,
        'درجة الشدة': severity,
        'الأعراض': symptoms,
        'تاريخ الاكتشاف': date,
        'العلاج المتبع': treatment,
        'ملاحظات إضافية': notes,
      },
      onEdit: () {
        showDialog(
          context: context,
          builder: (context) {
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  child: AddAllergyScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'title': title,
                      'type': type,
                      'severity': severity,
                      'symptoms': symptoms,
                      'date': date,
                      'treatment': treatment,
                      'notes': notes,
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('allergies', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الحساسية بنجاح')),
        );
      },
    );
  }
}
