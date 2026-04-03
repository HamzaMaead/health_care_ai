import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 120.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'نتائج التصوير المسجلة',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.image_search, color: AppTheme.azureBlue),
            ],
          ),
          const SizedBox(height: 16),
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
                radiologistName: record['radiologist'] ?? '',
                notes: record['notes'] ?? '',
                fileUrl: record['url'] ?? '',
                isDicom: (record['url'] ?? '').toString().contains('dicom'),
              ),
            )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddImagingResultScreen(),
                ),
              );
            },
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
    required bool isDicom,
  }) {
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
        if (notes.isNotEmpty) 'ملاحظات': notes,
      },
      onViewFile: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FileViewerScreen(
              fileName: imagingType,
              fileUrl: fileUrl,
              fileType: isDicom ? 'dicom' : 'pdf',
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
                  child: AddImagingResultScreen(
                    isEditing: true,
                    initialData: {
                      'id': id,
                      'imagingType': imagingType,
                      'date': date,
                      'findings': findings,
                      'radiologistName': radiologistName,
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
        context.read<HealthRecordProvider>().deleteRecord('imaging_results', id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف النتيجة بنجاح')),
        );
      },
    );
  }
}
