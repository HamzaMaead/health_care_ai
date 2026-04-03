import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class DocumentsSection extends StatelessWidget {
  const DocumentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'المستندات والتقارير',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload_file),
              label: const Text('إضافة'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        MedicalCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 2,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final documents = [
                {'title': 'تقرير تحليل الدم الشامل', 'date': '2023/10/12', 'type': 'PDF'},
                {'title': 'صورة أشعة للصدر', 'date': '2023/08/05', 'type': 'IMG'},
              ];
              final doc = documents[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.azureBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    doc['type'] == 'PDF' ? Icons.picture_as_pdf : Icons.image,
                    color: AppTheme.azureBlue,
                  ),
                ),
                title: Text(doc['type']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(doc['date']!),
                trailing: const Icon(Icons.download, color: AppTheme.subtitleColor),
                onTap: () {},
              );
            },
          ),
        ),
      ],
    );
  }
}
