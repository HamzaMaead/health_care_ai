import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/file_viewer_screen.dart';
import '../pages/add_lab_result_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class LabResultsTabWidget extends StatelessWidget {
  const LabResultsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('lab_results');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120), // Exact height of BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد نتائج مخبرية مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildLabResultCard(
                context: context,
                id: record['id'] ?? '',
                testName: record['title'] ?? '',
                date: record['subtitle'] ?? '',
                status: record['status'] ?? '',
                statusColor: Colors.blue,
                resultValue: record['result'] ?? '',
                referenceRange: record['referenceRange'] ?? '',
                notes: record['notes'] ?? '',
                fileUrl: record['url'] ?? '',
                fileType: record['fileType'] ?? 'pdf',
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_lab_result'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة نتيجة مخبرية جديدة'),
          ),
        ],
      ),
    );
  }

  Widget _buildLabResultCard({
    required BuildContext context,
    required String id,
    required String testName,
    required String date,
    required String status,
    required Color statusColor,
    required String resultValue,
    required String referenceRange,
    required String notes,
    required String fileUrl,
    required String fileType,
  }) {
    final labName = context.read<HealthRecordProvider>().getRecords('lab_results').firstWhere((r) => r['id'] == id)['labName'] ?? '';
    final doctor = context.read<HealthRecordProvider>().getRecords('lab_results').firstWhere((r) => r['id'] == id)['doctor'] ?? 'غير محدد';

    return HealthRecordCard(
      title: testName,
      subtitle: date,
      status: status,
      statusColor: statusColor,
      icon: Icons.science,
      iconColor: AppTheme.azureBlue,
      details: {
        'تاريخ التحليل': date,
        'قيمة النتيجة': resultValue.isNotEmpty ? resultValue : '-',
        if (labName.isNotEmpty) 'المختبر': labName,
        if (referenceRange.isNotEmpty) 'المعدل الطبيعي': referenceRange,
        'الطبيب المسؤول': doctor,
        if (notes.isNotEmpty) 'الملاحظات': notes,
      },
      onViewFile: fileUrl.isNotEmpty
          ? () {
              context.push('/file_viewer', extra: {
                'fileName': testName,
                'fileUrl': fileUrl,
                'fileType': fileType,
              });
            }
          : null,
      onEdit: () {
        context.push('/add_lab_result', extra: {
          'isEditing': true,
          'initialData': {
            'id': id,
            'testName': testName,
            'date': date,
            'resultValue': resultValue,
            'labName': labName,
            'referenceRange': referenceRange,
            'notes': notes,
            'fileUrl': fileUrl,
            'fileType': fileType,
          },
        });
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('lab_results', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف النتيجة بنجاح')),
        );
      },
    );
  }
}
