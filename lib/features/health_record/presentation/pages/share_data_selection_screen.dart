import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';

class ShareDataSelectionScreen extends StatefulWidget {
  const ShareDataSelectionScreen({super.key});

  @override
  State<ShareDataSelectionScreen> createState() => _ShareDataSelectionScreenState();
}

class _ShareDataSelectionScreenState extends State<ShareDataSelectionScreen> {
  // Mock list of selectable sections
  final List<Map<String, dynamic>> _sections = [
    {'id': 'diagnoses', 'title': 'التشخيصات السابقة', 'icon': Icons.medical_information, 'color': Colors.blue, 'selected': true},
    {'id': 'medications', 'title': 'الأدوية الحالية', 'icon': Icons.medication, 'color': Colors.orange, 'selected': true},
    {'id': 'allergies', 'title': 'الحساسية', 'icon': Icons.warning_amber, 'color': Colors.red, 'selected': true},
    {'id': 'vaccinations', 'title': 'التطعيمات', 'icon': Icons.vaccines, 'color': Colors.green, 'selected': false},
    {'id': 'measurements', 'title': 'القياسات الحيوية', 'icon': Icons.monitor_heart, 'color': Colors.pink, 'selected': false},
    {'id': 'lab_results', 'title': 'نتائج المختبر', 'icon': Icons.science, 'color': Colors.purple, 'selected': false},
    {'id': 'imaging_results', 'title': 'نتائج التصوير', 'icon': Icons.image, 'color': Colors.indigo, 'selected': false},
    {'id': 'surgeries', 'title': 'العمليات والإجراءات', 'icon': Icons.healing, 'color': Colors.amber, 'selected': false},
    {'id': 'visits', 'title': 'الزيارات الطبية', 'icon': Icons.event, 'color': Colors.teal, 'selected': false},
    {'id': 'documents', 'title': 'المرفقات الطبية', 'icon': Icons.folder, 'color': Colors.brown, 'selected': false},
    {'id': 'ai_insights', 'title': 'تحليلات الذكاء الاصطناعي', 'icon': Icons.auto_awesome, 'color': AppTheme.azureBlue, 'selected': false},
  ];

  bool get _allSelected => _sections.every((s) => s['selected'] as bool);
  bool get _anySelected => _sections.any((s) => s['selected'] as bool);

  void _toggleAll(bool? val) {
    if (val == null) return;
    setState(() {
      for (var section in _sections) {
        section['selected'] = val;
      }
    });
  }

  void _toggleSection(int index, bool? val) {
    if (val == null) return;
    setState(() {
      _sections[index]['selected'] = val;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'تحديد البيانات للمشاركة',
        hasNotification: false,
      ),
      body: Column(
        children: [
          // Header info
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'اختر الأقسام التي ترغب بمشاركتها. الأقسام المحددة فقط ستكون مرئية للطرف الآخر.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ),
          
          // Select/Deselect All Toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الأقسام المتاحة',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
                ),
                TextButton.icon(
                  onPressed: () => _toggleAll(!_allSelected),
                  icon: Icon(
                    _allSelected ? Icons.deselect : Icons.select_all,
                    color: AppTheme.azureBlue,
                  ),
                  label: Text(
                    _allSelected ? 'إلغاء تحديد الكل' : 'تحديد الكل',
                    style: const TextStyle(color: AppTheme.azureBlue, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // List of sections
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              itemCount: _sections.length,
              itemBuilder: (context, index) {
                final section = _sections[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: CheckboxListTile(
                      value: section['selected'] as bool,
                      onChanged: (val) => _toggleSection(index, val),
                      activeColor: AppTheme.azureBlue,
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (section['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(section['icon'] as IconData, color: section['color'] as Color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            section['title'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      controlAffinity: ListTileControlAffinity.trailing,
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.grey.shade700,
                    ),
                    onPressed: () => context.pop(),
                    child: const Text('رجوع'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    onPressed: _anySelected
                        ? () {
                            final selectedIds = _sections.where((s) => s['selected'] == true).map((s) => s['id'] as String).toList();
                            context.push('/share_duration', extra: {'selectedModules': selectedIds});
                          }
                        : null, // Disable if none selected
                    child: const Text('التالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
