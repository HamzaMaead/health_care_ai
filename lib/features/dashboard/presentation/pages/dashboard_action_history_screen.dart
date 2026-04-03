import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/health_record_provider.dart';

class DashboardActionHistoryScreen extends StatelessWidget {
  const DashboardActionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch HealthRecordProvider to ensure dynamic UI updates
    final provider = context.watch<HealthRecordProvider>();

    final sections = [
      {'key': 'diagnoses', 'title': 'التشخيصات', 'icon': Icons.medical_information, 'color': Colors.blue},
      {'key': 'medications', 'title': 'الأدوية', 'icon': Icons.medication, 'color': Colors.orange},
      {'key': 'allergies', 'title': 'الحساسيات', 'icon': Icons.warning_amber, 'color': Colors.red},
      {'key': 'vaccinations', 'title': 'التطعيمات', 'icon': Icons.vaccines, 'color': Colors.green},
      {'key': 'lab_results', 'title': 'النتائج المخبرية', 'icon': Icons.science, 'color': Colors.purple},
      {'key': 'imaging_results', 'title': 'نتائج التصوير', 'icon': Icons.image, 'color': Colors.teal},
      {'key': 'surgeries', 'title': 'العمليات والإجراءات', 'icon': Icons.local_hospital, 'color': Colors.indigo},
      {'key': 'visits', 'title': 'الزيارات الطبية', 'icon': Icons.calendar_month, 'color': Colors.brown},
      {'key': 'files', 'title': 'عارض الملفات', 'icon': Icons.folder, 'color': Colors.blueGrey},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('عرض السجل', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final section = sections[index];
                final key = section['key'] as String;
                final title = section['title'] as String;
                final icon = section['icon'] as IconData;
                final color = section['color'] as Color;

                final latestRecord = provider.getLatestRecord(key);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                title,
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(fontSize: 16, color: color),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (latestRecord == null) ...[
                          Text(
                            'لا توجد سجلات مسجلة',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.grey.shade500),
                          ),
                        ] else ...[
                          Text(
                            latestRecord['type'] ?? 'بدون عنوان',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          if (latestRecord['subtitle'] != null)
                            Text(
                              latestRecord['subtitle'],
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey.shade600),
                            ),
                          if (latestRecord['status'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.azureBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  latestRecord['status'],
                                  style: const TextStyle(
                                      color: AppTheme.azureBlue,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
