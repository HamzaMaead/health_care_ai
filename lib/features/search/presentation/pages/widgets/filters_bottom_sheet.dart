import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme.dart';

class FiltersBottomSheet extends StatefulWidget {
  const FiltersBottomSheet({super.key});

  @override
  State<FiltersBottomSheet> createState() => _FiltersBottomSheetState();
}

class _FiltersBottomSheetState extends State<FiltersBottomSheet> {
  DateTime? _dateFrom;
  DateTime? _dateTo;
  
  final Map<String, bool> _dataTypes = {
    'الأدوية': false,
    'التشخيصات': false,
    'القياسات الحيوية': false,
    'النتائج المخبرية': false,
    'الزيارات الطبية': false,
    'المستندات': false,
  };

  String _selectedSort = 'الأحدث أولاً';
  final List<String> _sortOptions = ['الأحدث أولاً', 'الأقدم أولاً', 'الأكثر صلة'];

  Future<void> _selectDate(BuildContext context, bool isFrom) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _dateFrom = picked;
        } else {
          _dateTo = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: FractionallySizedBox(
        heightFactor: 0.85, 
        child: Column(
          children: [
            Container(
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تصفية نتائج البحث',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _dateFrom = null;
                      _dateTo = null;
                      _dataTypes.updateAll((key, value) => false);
                      _selectedSort = 'الأحدث أولاً';
                    });
                  },
                  child: const Text('إعادة تعيين'),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView(
                children: [
                  _buildSectionTitle('نطاق التاريخ'),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateSelector('من تاريخ', _dateFrom, true),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDateSelector('إلى تاريخ', _dateTo, false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  _buildSectionTitle('نوع البيانات'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _dataTypes.keys.map((String key) {
                      return FilterChip(
                        label: Text(key),
                        selected: _dataTypes[key]!,
                        selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                        checkmarkColor: AppTheme.azureBlue,
                        onSelected: (bool value) {
                          setState(() {
                            _dataTypes[key] = value;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle('مزود الرعاية الصحية / الطبيب'),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'مثال: مستشفى الأمل، د. خالد',
                      prefixIcon: const Icon(Icons.person_search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle('فرز حسب'),
                  Wrap(
                    spacing: 8,
                    children: _sortOptions.map((String option) {
                      return ChoiceChip(
                        label: Text(option),
                        selected: _selectedSort == option,
                        selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() {
                              _selectedSort = option;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close sheet & apply filters logic would trigger here
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تطبيق المرشحات بنجاح.')),
                  );
                },
                child: const Text('تطبيق التصفيات'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildDateSelector(String label, DateTime? date, bool isFrom) {
    return InkWell(
      onTap: () => _selectDate(context, isFrom),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              date != null ? "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}" : label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: date != null ? AppTheme.textColor : AppTheme.subtitleColor,
                  ),
            ),
            const Icon(Icons.calendar_today, size: 18, color: AppTheme.subtitleColor),
          ],
        ),
      ),
    );
  }
}
