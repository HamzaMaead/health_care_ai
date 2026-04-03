import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'النتائج المخبرية المسجلة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.science, color: AppTheme.azureBlue),
            ],
          ),
          const SizedBox(height: 16),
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
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddLabResultScreen(),
                ),
              );
            },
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
  }) {
    return HealthRecordCard(
      title: testName,
      subtitle: date,
      status: status,
      statusColor: statusColor,
      icon: Icons.picture_as_pdf,
      iconColor: AppTheme.azureBlue,
      details: {
        'تاريخ النتيجة': date,
        if (resultValue.isNotEmpty) 'قيمة النتيجة': resultValue,
        if (referenceRange.isNotEmpty) 'المعدل الطبيعي': referenceRange,
        if (notes.isNotEmpty) 'الملاحظات': notes,
      },
      onViewFile: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FileViewerScreen(
              fileName: testName,
              fileUrl: fileUrl,
              fileType: 'pdf',
            ),
          ),
        );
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
                  child: AddLabResultScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'testName': testName,
                      'date': date,
                      'status': status,
                      'resultValue': resultValue,
                      'referenceRange': referenceRange,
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
        context.read<HealthRecordProvider>().deleteRecord('lab_results', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف النتيجة بنجاح')),
        );
      },
    );
  }
}
