import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';


class DoctorAuditLogScreen extends StatefulWidget {
  const DoctorAuditLogScreen({super.key});

  @override
  State<DoctorAuditLogScreen> createState() => _DoctorAuditLogScreenState();
}

class _DoctorAuditLogScreenState extends State<DoctorAuditLogScreen> {
  String _selectedDateFilter = 'الكل';
  String _selectedTypeFilter = 'الكل';

  final List<Map<String, dynamic>> _auditLogs = [
    {
      'type': 'عرض سجل',
      'title': 'عرض سجل المريض',
      'details': 'تم عرض الملف الطبي لـ "يوسف أحمد".',
      'timestamp': '2025-03-27 10:15 ص',
      'icon': Icons.visibility,
      'color': AppTheme.azureBlue,
      'dateObj': DateTime.now(),
    },
    {
      'type': 'تعديل بيانات',
      'title': 'تحديث الملف الشخصي',
      'details': 'تم تحديث رقم الهاتف والبريد الإلكتروني للعيادة.',
      'timestamp': '2025-03-26 09:30 ص',
      'icon': Icons.edit,
      'color': Colors.orange,
      'dateObj': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'type': 'تسجيل الدخول',
      'title': 'تسجيل دخول ناجح',
      'details': 'تم تسجيل الدخول من جهاز جديد (iPad Pro).',
      'timestamp': '2025-03-25 08:45 م',
      'icon': Icons.login,
      'color': AppTheme.emeraldGreen,
      'dateObj': DateTime.now().subtract(const Duration(days: 2)),
    },
    {
      'type': 'إضافة تشخيص',
      'title': 'إضافة تقرير طبي',
      'details': 'تمت إضافة تشخيص جديد في ملف المريض "ليلى محمد".',
      'timestamp': '2025-03-20 11:20 ص',
      'icon': Icons.note_add,
      'color': AppTheme.azureBlue,
      'dateObj': DateTime.now().subtract(const Duration(days: 7)),
    },
    {
      'type': 'عرض الاستجابة السريعة',
      'title': 'مسح رمز QR',
      'details': 'تم إجراء مسح لرمز مريض للوصول السريع إلى طوارئ سجلاته.',
      'timestamp': '2025-03-15 02:10 م',
      'icon': Icons.qr_code_scanner,
      'color': Colors.purple,
      'dateObj': DateTime.now().subtract(const Duration(days: 12)),
    },
  ];

  List<Map<String, dynamic>> get _filteredLogs {
    return _auditLogs.where((log) {
      // Type Filter
      if (_selectedTypeFilter != 'الكل' && log['type'] != _selectedTypeFilter) {
        return false;
      }
      
      // Date Filter
      if (_selectedDateFilter != 'الكل') {
        final DateTime logDate = log['dateObj'];
        final DateTime now = DateTime.now();
        final difference = now.difference(logDate).inDays;
        
        if (_selectedDateFilter == 'اليوم' && difference > 0) return false;
        if (_selectedDateFilter == 'آخر 7 أيام' && difference > 7) return false;
        if (_selectedDateFilter == 'آخر 30 يوم' && difference > 30) return false;
      }
      return true;
    }).toList();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('تصفية السجل'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('حسب التاريخ:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _selectedDateFilter,
                    isExpanded: true,
                    items: ['الكل', 'اليوم', 'آخر 7 أيام', 'آخر 30 يوم']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      setStateDialog(() => _selectedDateFilter = val!);
                      setState(() => _selectedDateFilter = val!);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('حسب نوع النشاط:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: _selectedTypeFilter,
                    isExpanded: true,
                    items: ['الكل', 'عرض سجل', 'تعديل بيانات', 'تسجيل الدخول', 'إضافة تشخيص', 'عرض الاستجابة السريعة']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      setStateDialog(() => _selectedTypeFilter = val!);
                      setState(() => _selectedTypeFilter = val!);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق', style: TextStyle(color: AppTheme.emeraldGreen)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLogs;

    return Scaffold(
      appBar: MainAppBar(
        title: 'سجل التدقيق والنشاطات',
        additionalActions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppTheme.emeraldGreen),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedDateFilter != 'الكل' || _selectedTypeFilter != 'الكل')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.emeraldGreen.withValues(alpha: 0.1),
              width: double.infinity,
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: AppTheme.emeraldGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تصفية نشطة: $_selectedDateFilter - $_selectedTypeFilter',
                      style: const TextStyle(color: AppTheme.emeraldGreen, fontWeight: FontWeight.bold),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _selectedDateFilter = 'الكل';
                        _selectedTypeFilter = 'الكل';
                      });
                    },
                    child: const Icon(Icons.close, size: 16, color: AppTheme.emeraldGreen),
                  ),
                ],
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 80, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text('لا توجد سجلات مطابقة للبحث.', style: Theme.of(context).textTheme.bodyLarge),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final log = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: log['color'].withOpacity(0.1),
                                child: Icon(log['icon'], color: log['color']),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          log['type'],
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        Text(
                                          log['timestamp'].split(' ')[0], // Extract just the date part for small space if needed
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'النشاط: ${log['type']}',
                                      style: TextStyle(color: log['color'], fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      log['details'],
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      log['timestamp'],
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
