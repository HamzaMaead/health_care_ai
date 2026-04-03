import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';


class DoctorPrivacySettingsScreen extends StatefulWidget {
  const DoctorPrivacySettingsScreen({super.key});

  @override
  State<DoctorPrivacySettingsScreen> createState() => _DoctorPrivacySettingsScreenState();
}

class _DoctorPrivacySettingsScreenState extends State<DoctorPrivacySettingsScreen> {
  final List<Map<String, dynamic>> _patients = [
    {
      'name': 'يوسف أحمد',
      'id': 'PAT-10293',
      'accessType': 'السجلات الطبية، نتائج المختبر',
      'grantedDate': '2025-03-12',
    },
    {
      'name': 'ليلى محمد',
      'id': 'PAT-94821',
      'accessType': 'الروشتات الشهرية فقط',
      'grantedDate': '2025-02-28',
    },
    {
      'name': 'عمر حسن',
      'id': 'PAT-38472',
      'accessType': 'وصول كامل (طوارئ وعادي)',
      'grantedDate': '2025-01-15',
    },
  ];

  void _revokeAccess(int index) {
    final patientName = _patients[index]['name'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الوصول'),
        content: Text('هل أنت متأكد من رغبتك في إزالة وصولك لسجلات المريض "$patientName"؟ المريض سيتم إشعاره بذلك ولن تتمكن من رؤية ملفه بعد الآن.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تراجع', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.softCrimson, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _patients.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم إنهاء صلاحية القراءة لملف $patientName')),
              );
            },
            child: const Text('إلغاء الوصول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'الخصوصية وصلاحيات المرضى',
      ),
      body: _patients.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.privacy_tip_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('لا يوجد مرضى منحوك صلاحية حالياً.', style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _patients.length,
              itemBuilder: (context, index) {
                final patient = _patients[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: MedicalCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppTheme.emeraldGreen.withValues(alpha: 0.1),
                              child: const Icon(Icons.person, color: AppTheme.emeraldGreen),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    patient['name'],
                                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
                                  ),
                                  Text(
                                    'رقم الملف: ${patient['id']}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _revokeAccess(index),
                              icon: const Icon(Icons.person_remove, color: AppTheme.softCrimson),
                              tooltip: 'إلغاء الوصول',
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.admin_panel_settings, size: 16, color: AppTheme.subtitleColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'نوع الصلاحية: ${patient['accessType']}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: AppTheme.subtitleColor),
                            const SizedBox(width: 8),
                            Text(
                              'تاريخ المنح: ${patient['grantedDate']}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
