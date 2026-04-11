import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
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
      backgroundColor: Colors.grey[50], // Sligthly grey background for contrast
      appBar: AppBar(
        title: const Text('السجل الطبي الشامل', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final section = sections[index];
                final key = section['key'] as String;
                final title = section['title'] as String;
                final icon = section['icon'] as IconData;
                final color = section['color'] as Color;

                final records = provider.getRecords(key);

                return Card(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  elevation: 0, // Flat design
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                  ),
                  child: ExpansionTile(
                    initiallyExpanded: records.isNotEmpty && (key == 'medications' || key == 'diagnoses'),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    title: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                    ),
                    subtitle: Text(
                      records.isEmpty ? 'لا توجد سجلات' : '${records.length} سجلات محفوظة',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                    children: [
                      if (records.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('لا توجد بيانات مسجلة في هذا القسم بعد.'),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: records.length,
                          separatorBuilder: (context, _) => Divider(color: Colors.grey.withOpacity(0.1), height: 1),
                          itemBuilder: (context, recIndex) {
                            final rec = records[recIndex];
                            return _buildRecordItem(context, rec, color);
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildRecordItem(BuildContext context, Map<String, dynamic> rec, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  rec['title'] ?? rec['type'] ?? 'بدون عنوان',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              if (rec['status'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    rec['status'],
                    style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                rec['subtitle'] ?? '-',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Dynamic detailed tags
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (rec['dosage'] != null) _buildDetailTag('الجرعة: ${rec['dosage']}'),
              if (rec['frequency'] != null) _buildDetailTag('التكرار: ${rec['frequency']}'),
              if (rec['doctor'] != null || rec['doctorName'] != null)
                 _buildDetailTag('الطبيب: ${rec['doctor'] ?? rec['doctorName']}'),
              if (rec['result'] != null && rec['result'] != rec['status'])
                 _buildDetailTag('النتيجة: ${rec['result']}'),
              if (rec['severity'] != null) _buildDetailTag('الخطورة: ${rec['severity']}'),
              if (rec['hospital'] != null) _buildDetailTag('المستشفى: ${rec['hospital']}'),
            ],
          ),
          if (rec['notes'] != null && rec['notes'].toString().isNotEmpty && rec['notes'] != '-') ...[
             const SizedBox(height: 12),
             Container(
               width: double.infinity,
               padding: const EdgeInsets.all(12),
               decoration: BoxDecoration(
                 color: Colors.grey[100],
                 borderRadius: BorderRadius.circular(8),
               ),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('ملاحظات:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                   const SizedBox(height: 4),
                   Text(
                     rec['notes'],
                     style: const TextStyle(fontSize: 13, color: Colors.black87),
                   ),
                 ],
               ),
             ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.black54),
      ),
    );
  }
}
