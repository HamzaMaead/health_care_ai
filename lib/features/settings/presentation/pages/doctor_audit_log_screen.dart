import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/audit_log_provider.dart';
import '../../../models/audit_log_model.dart';

class DoctorAuditLogScreen extends StatefulWidget {
  const DoctorAuditLogScreen({super.key});

  @override
  State<DoctorAuditLogScreen> createState() => _DoctorAuditLogScreenState();
}

class _DoctorAuditLogScreenState extends State<DoctorAuditLogScreen> {
  String _selectedDateFilter = 'الكل';
  String _selectedTypeFilter = 'الكل';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditLogProvider>().fetchLogs();
    });
  }

  List<AuditLogModel> get _filteredLogs {
    final provider = context.watch<AuditLogProvider>();
    return provider.logs.where((log) {
      // Type Filter
      if (_selectedTypeFilter != 'الكل') {
        // Map localized names to action keys if needed, or just compare title/action
        if (log.title != _selectedTypeFilter && log.action != _selectedTypeFilter) {
          return false;
        }
      }
      
      // Date Filter
      if (_selectedDateFilter != 'الكل') {
        final DateTime logDate = log.time;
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
    final provider = context.watch<AuditLogProvider>();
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
      body: provider.isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
            child: RefreshIndicator(
              onRefresh: () => provider.fetchLogs(),
              child: filtered.isEmpty
                  ? Center(
                      child: ListView( // Wrap in ListView for RefreshIndicator to work
                        shrinkWrap: true,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.history, size: 80, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text('لا توجد سجلات مطابقة للبحث.', style: Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final log = filtered[index];
                        IconData icon;
                        Color color;

                        switch (log.action) {
                          case 'view':
                            icon = Icons.visibility;
                            color = AppTheme.azureBlue;
                            break;
                          case 'update':
                            icon = Icons.edit;
                            color = Colors.orange;
                            break;
                          case 'share':
                            icon = Icons.share;
                            color = Colors.purple;
                            break;
                          case 'security':
                            icon = Icons.security;
                            color = AppTheme.emeraldGreen;
                            break;
                          default:
                            icon = Icons.info_outline;
                            color = AppTheme.emeraldGreen;
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: color.withOpacity(0.1),
                                  child: Icon(icon, color: color),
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
                                            log.title,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          Text(
                                            DateFormat('yyyy/MM/dd').format(log.time),
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'النشاط: ${log.title}',
                                        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        log.details,
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        DateFormat('yyyy/MM/dd HH:mm').format(log.time),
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
          ),
        ],
      ),
    );
  }
}
