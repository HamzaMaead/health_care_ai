import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/medical_card.dart';

class SearchResultsList extends StatelessWidget {
  final String query;

  const SearchResultsList({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    // Simulated search logic and mock results
    final bool hasResults = query.toLowerCase() != 'empty';

    if (!hasResults) {
      return _buildNoResultsState(context);
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text(
          'نتائج البحث لـ "$query"',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 16),
        _buildCategoryGroup(
          context,
          'الأدوية (Medications)',
          Icons.medication,
          AppTheme.azureBlue,
          [
            _MockResultItem(
              title: 'Metformin 500mg',
              type: 'Medication',
              date: '2025-03-10',
            ),
            _MockResultItem(
              title: 'Amoxicillin 250mg',
              type: 'Medication',
              date: '2024-11-05',
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCategoryGroup(
          context,
          'القياسات החيوية (Measurements)',
          Icons.monitor_heart,
          AppTheme.emeraldGreen,
          [
            _MockResultItem(
              title: 'قياس ضغط الدم (120/80)',
              type: 'Measurement',
              date: '2025-03-12',
            ),
            _MockResultItem(
              title: 'قراءة السكر (110 mg/dL)',
              type: 'Measurement',
              date: '2025-03-14',
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildCategoryGroup(
          context,
          'التشخيصات (Diagnoses)',
          Icons.healing,
          AppTheme.softCrimson,
          [
            _MockResultItem(
              title: 'ارتفاع ضغط الدم (Hypertension)',
              type: 'Diagnosis',
              date: '2023-01-20',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryGroup(
    BuildContext context,
    String categoryName,
    IconData icon,
    Color color,
    List<_MockResultItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              categoryName,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                items.length.toString(),
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: MedicalCard(
                padding: EdgeInsets.zero,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('الذهاب إلى تفاصيل: ${item.title}')),
                  );
                },
                child: ListTile(
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Row(
                    children: [
                      Text('النوع: ${item.type}', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(width: 12),
                      const Icon(Icons.circle, size: 4, color: AppTheme.subtitleColor),
                      const SizedBox(width: 12),
                      Text('التاريخ: ${item.date}', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'لم يتم العثور على نتائج لبحثك.',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'جرب استخدام كلمات مفتاحية أخرى أو إلغاء التصفيات.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MockResultItem {
  final String title;
  final String type;
  final String date;

  _MockResultItem({required this.title, required this.type, required this.date});
}
