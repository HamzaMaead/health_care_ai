import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/reminders_provider.dart';
import 'add_reminder_screen.dart'; // Ensure correct import for the edit dialog


class RemindersScreen extends StatefulWidget {
  final int initialTabIndex;
  final String initialFilter;

  const RemindersScreen({
    super.key,
    this.initialTabIndex = 0,
    this.initialFilter = 'الكل',
  });

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'الكل';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTabIndex);
    _selectedFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('التذكيرات', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.azureBlue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.azureBlue,
          tabs: const [
            Tab(text: 'اليوم'),
            Tab(text: 'القادمة'),
            Tab(text: 'المكتملة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRemindersList(statusTab: 'today'),
          _buildRemindersList(statusTab: 'upcoming'),
          _buildRemindersList(statusTab: 'completed'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add_reminder'),
        backgroundColor: AppTheme.azureBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      extendBody: true,
      bottomNavigationBar:
          const BottomNavBar(currentIndex: 3), // Reminders is index 4
    );
  }

  Widget _buildRemindersList({required String statusTab}) {
    final provider = context.watch<RemindersProvider>();
    List<Map<String, dynamic>> records = provider.allReminders.where((r) {
      if (provider.getRecordTab(r) != statusTab) return false;
      if (_selectedFilter != 'الكل' && r['type'] != _selectedFilter) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('تصفية حسب:', style: Theme.of(context).textTheme.bodyLarge),
              DropdownButton<String>(
                value: _selectedFilter,
                underline: const SizedBox(),
                items: [
                  'الكل',
                  'الأدوية',
                  'المواعيد',
                  'القياسات',
                  'التحاليل',
                  'التطعيمات'
                ].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedFilter = newValue!;
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: records.isEmpty
              ? const Center(child: Text('لا توجد تذكيرات'))
              : ListView.separated(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
                  itemCount: records.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildReminderCard(records[index], statusTab);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(Map<String, dynamic> record, String currentTab) {
    bool isCompleted = record['status'] == 'completed';
    Color iconColor = record['iconColor'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            (record['type'] == 'ضغط الدم' ? Icons.favorite : (record['type'] == 'السكر' ? Icons.water_drop : (record['type'] == 'الوزن' ? Icons.monitor_weight : Icons.thermostat))),
            color: isCompleted ? Colors.grey : iconColor,
          ),
        ),
        title: Text(
          record['type'] ?? 'تذكير',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? Colors.grey : Colors.black,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          record['time'],
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: currentTab == 'completed' || isCompleted
            ? IconButton(
                icon: const Icon(Icons.check_circle, color: AppTheme.emeraldGreen),
                onPressed: () {
                  context.read<RemindersProvider>().toggleCompleted(record['id']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إلغاء تحديد التذكير كمكتمل')),
                  );
                },
              )
            : IconButton(
                icon: const Icon(Icons.circle_outlined, color: Colors.grey),
                onPressed: () {
                  context.read<RemindersProvider>().toggleCompleted(record['id']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تحديد التذكير كمكتمل')),
                  );
                },
              ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('النوع:', record['type'] ?? 'غير محدد'),
                      if (record.containsKey('rawTitle') && record['type'] == 'الأدوية')
                        _buildDetailRow('اسم الدواء:', record['rawTitle']),
                      if (record.containsKey('dose') && record['type'] == 'الأدوية')
                        _buildDetailRow('الجرعة / التعليمات:', record['dose']),
                      if (record.containsKey('doctorName'))
                        _buildDetailRow('الطبيب:', record['doctorName']),
                      if (record.containsKey('clinicName'))
                        _buildDetailRow('العيادة:', record['clinicName']),
                      if (record.containsKey('measurementType'))
                        _buildDetailRow('نوع القياس:', record['measurementType']),
                      if (record.containsKey('testName'))
                        _buildDetailRow('اسم الفحص:', record['testName']),
                      if (record.containsKey('labName'))
                        _buildDetailRow('المختبر:', record['labName']),
                      if (record.containsKey('vaccineName'))
                        _buildDetailRow('التطعيم:', record['vaccineName']),
                      if (record.containsKey('doseNumber'))
                        _buildDetailRow('رقم الجرعة:', record['doseNumber']),
                      
                      _buildDetailRow('التاريخ:', record['timestamp'] != null ? record['timestamp'].toString().substring(0, 16) : 'غير محدد'),
                      _buildDetailRow('الوقت:', record['time'] ?? 'غير محدد'),
                      _buildDetailRow('التكرار:', record['frequency'] ?? 'مرة واحدة'),
                      
                      if (record.containsKey('notes'))
                        _buildDetailRow('ملاحظات:', record['notes']),
                        
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: AppTheme.azureBlue),
                            onPressed: () {
                              _showEditDialog(record);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _showDeleteConfirmation(record);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Column(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.blueGrey,
                      child: Icon(Icons.person, size: 20, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف تذكير "${record['type']}"؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                context.read<RemindersProvider>().deleteReminder(record['id']);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حذف التذكير بنجاح')),
                );
              },
              child: const Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showEditDialog(Map<String, dynamic> record) {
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
              child: AddReminderScreen(
                isEditing: true,
                initialData: record,
              ),
            ),
          ),
        );
      },
    );
  }
}
