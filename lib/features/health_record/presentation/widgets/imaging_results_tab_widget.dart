import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../pages/file_viewer_screen.dart';
import '../pages/add_imaging_result_screen.dart';
import 'health_record_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class ImagingResultsTabWidget extends StatelessWidget {
  const ImagingResultsTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final records = provider.getRecords('imaging_results');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 160), // Clear 120px BottomNavBar
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (records.isEmpty)
            const Center(child: Text('لا توجد نتائج تصوير مسجلة'))
          else
            ...records.map((record) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _buildImagingResultCard(
                context: context,
                id: record['id'] ?? '',
                imagingType: record['title'] ?? '',
                date: record['subtitle'] ?? '',
                findings: record['result'] ?? '',
                radiologistName: record['radiologistName'] ?? record['radiologist'] ?? '',
                notes: record['notes'] ?? '',
                fileUrl: record['url'] ?? '',
                fileType: record['fileType'] ?? 'pdf',
                isDicom: (record['url'] ?? '').toString().contains('dicom'),
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/add_imaging_result'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('+ إضافة نتيجة تصوير جديدة'),
          ),
        ],
      ),
    );
  }

  Widget _buildImagingResultCard({
    required BuildContext context,
    required String id,
    required String imagingType,
    required String date,
    required String findings,
    required String radiologistName,
    required String notes,
    required String fileUrl,
    required String fileType,
    required bool isDicom,
  }) {
    final doctor = context.read<HealthRecordProvider>().getRecords('imaging_results').firstWhere((r) => r['id'] == id)['doctor'] ?? 'غير محدد';

    return HealthRecordCard(
      title: imagingType,
      subtitle: date,
      status: 'حفظ', // Mock status
      statusColor: AppTheme.azureBlue,
      icon: isDicom ? Icons.medical_services : Icons.picture_as_pdf,
      iconColor: isDicom ? Colors.purple : AppTheme.azureBlue,
      details: {
        'تاريخ التصوير': date,
        if (findings.isNotEmpty) 'النتائج (Findings)': findings,
        if (radiologistName.isNotEmpty) 'طبيب الأشعة': radiologistName,
        'الطبيب المعالج': doctor,
        if (notes.isNotEmpty) 'ملاحظات': notes,
      },
      onViewFile: fileUrl.isNotEmpty ? () {
        context.push('/file_viewer', extra: {
          'fileName': imagingType,
          'fileUrl': fileUrl,
          'fileType': isDicom ? 'dicom' : fileType,
        });
      } : null,
      onEdit: () {
        context.push('/add_imaging_result', extra: {
          'isEditing': true,
          'initialData': {
            'id': id,
            'imagingType': imagingType,
            'date': date,
            'findings': findings,
            'radiologistName': radiologistName,
            'notes': notes,
            'fileUrl': fileUrl,
            'fileType': fileType,
          },
        });
      },
      onDelete: () {
        context.read<HealthRecordProvider>().deleteRecord('imaging_results', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف النتيجة بنجاح')),
        );
      },
    );
  }
}
