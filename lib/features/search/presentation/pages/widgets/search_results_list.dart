import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/medical_card.dart';
import '../../../../../core/providers/health_record_provider.dart';
import '../../../../../core/providers/measurements_provider.dart';

class SearchResultsList extends StatelessWidget {
  final String query;

  const SearchResultsList({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    final healthRecordProvider = context.watch<HealthRecordProvider>();
    final measurementsProvider = context.watch<MeasurementsProvider>();
    
    final results = _performSearch(healthRecordProvider, measurementsProvider, query);

    if (results.isEmpty) {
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
        
        if (results.containsKey('medications') && results['medications']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'الأدوية',
            Icons.medication,
            AppTheme.azureBlue,
            results['medications']!,
            'medications',
          ),

        if (results.containsKey('diagnoses') && results['diagnoses']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'التشخيصات',
            Icons.healing,
            AppTheme.softCrimson,
            results['diagnoses']!,
            'diagnoses',
          ),

        if (results.containsKey('measurements') && results['measurements']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'القياسات الحيوية',
            Icons.monitor_heart,
            AppTheme.emeraldGreen,
            results['measurements']!,
            'measurements',
          ),

        if (results.containsKey('lab_results') && results['lab_results']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'النتائج المخبرية',
            Icons.science,
            Colors.purple,
            results['lab_results']!,
            'lab_results',
          ),

        if (results.containsKey('imaging_results') && results['imaging_results']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'نتائج التصوير',
            Icons.image_search,
            Colors.orange,
            results['imaging_results']!,
            'imaging_results',
          ),

        if (results.containsKey('vaccinations') && results['vaccinations']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'التطعيمات',
            Icons.vaccines,
            AppTheme.emeraldGreen,
            results['vaccinations']!,
            'vaccinations',
          ),

        if (results.containsKey('visits') && results['visits']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'الزيارات الطبية',
            Icons.calendar_month,
            Colors.teal,
            results['visits']!,
            'visits',
          ),

        if (results.containsKey('surgeries') && results['surgeries']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'العمليات الجراحية',
            Icons.medical_information,
            Colors.brown,
            results['surgeries']!,
            'surgeries',
          ),

        if (results.containsKey('allergies') && results['allergies']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'الحساسية',
            Icons.do_not_disturb_alt,
            Colors.red,
            results['allergies']!,
            'allergies',
          ),

        if (results.containsKey('files') && results['files']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'الملفات والمرفقات',
            Icons.attach_file,
            Colors.blueGrey,
            results['files']!,
            'files',
          ),
          
        if (results.containsKey('ai_insights') && results['ai_insights']!.isNotEmpty)
          _buildCategoryGroup(
            context,
            'تحليلات الذكاء الاصطناعي',
            Icons.auto_awesome,
            AppTheme.azureBlue,
            results['ai_insights']!,
            'ai_insights',
          ),
      ],
    );
  }

  Map<String, List<Map<String, dynamic>>> _performSearch(
    HealthRecordProvider provider, 
    MeasurementsProvider measurementsProvider,
    String query
  ) {
    final Map<String, List<Map<String, dynamic>>> results = {};
    final lowercaseQuery = query.toLowerCase();

    // 1. Search in Health Record categories
    final categories = [
      'diagnoses', 'medications', 'allergies', 'vaccinations', 
      'lab_results', 'imaging_results', 'surgeries', 'visits', 'ai_insights', 'files'
    ];

    for (var category in categories) {
      final records = provider.getRecords(category);
      final filtered = records.where((record) {
        final title = (record['title'] ?? record['summary'] ?? '').toString().toLowerCase();
        final subtitle = (record['subtitle'] ?? record['recommendation'] ?? '').toString().toLowerCase();
        final notes = (record['notes'] ?? '').toString().toLowerCase();
        final doctor = (record['doctor'] ?? record['doctorName'] ?? '').toString().toLowerCase();
        
        return title.contains(lowercaseQuery) || 
               subtitle.contains(lowercaseQuery) || 
               notes.contains(lowercaseQuery) ||
               doctor.contains(lowercaseQuery);
      }).toList();

      if (filtered.isNotEmpty) {
        results[category] = filtered;
      }
    }

    // 2. Search in Biometric Measurements
    final measurements = measurementsProvider.allMeasurements;
    final filteredMeasurements = measurements.where((m) {
      final type = m.type.toLowerCase();
      final value = m.value.toLowerCase();
      final notes = (m.notes ?? '').toLowerCase();
      
      return type.contains(lowercaseQuery) || 
             value.contains(lowercaseQuery) || 
             notes.contains(lowercaseQuery);
    }).map((m) => {
      'id': m.id,
      'title': '${m.type}: ${m.value}',
      'subtitle': m.timestamp.toString().substring(0, 10),
      'model': m, // Keep the model for navigation
    }).toList();

    if (filteredMeasurements.isNotEmpty) {
      results['measurements'] = filteredMeasurements;
    }

    return results;
  }

  Widget _buildCategoryGroup(
    BuildContext context,
    String categoryName,
    IconData icon,
    Color color,
    List<Map<String, dynamic>> items,
    String categoryKey,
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
                onTap: () => _handleItemTap(context, categoryKey, item),
                child: ListTile(
                  title: Text(item['title'] ?? 'بدون عنوان', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item['subtitle'] ?? '', 
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (item['status'] != null) ...[
                        const Icon(Icons.circle, size: 4, color: AppTheme.subtitleColor),
                        const SizedBox(width: 12),
                        Text(item['status'], style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                ),
              ),
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  void _handleItemTap(BuildContext context, String category, Map<String, dynamic> item) {
    switch (category) {
      case 'medications':
        context.push('/add_medication', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'diagnoses':
        context.push('/add_diagnosis', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'lab_results':
        context.push('/add_lab_result', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'imaging_results':
        context.push('/add_imaging_result', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'vaccinations':
        context.push('/add_vaccination', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'visits':
        context.push('/add_visit', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'surgeries':
        context.push('/add_surgery', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'allergies':
        context.push('/add_allergy', extra: {'isEditing': true, 'initialData': item});
        break;
      case 'measurements':
        context.push('/add_reading', extra: {'isEditing': true, 'initialData': item['model']});
        break;
      case 'ai_insights':
        context.push('/insight_report', extra: {'insight': item['model']});
        break;
      case 'files':
        context.push('/file_viewer', extra: {
          'fileName': item['title'],
          'fileUrl': item['url'],
          'fileType': item['type'],
        });
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('عرض تفاصيل: ${item['title']}')),
        );
    }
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
