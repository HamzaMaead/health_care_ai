import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/reminders_provider.dart';

class UpcomingReadingRemindersScreen extends StatelessWidget {
  const UpcomingReadingRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RemindersProvider>();
    final upcomingReadings = provider.upcomingReminders.toList();

    return Scaffold(
      appBar: const MainAppBar(title: 'التذكيرات القادمة', showSearch: false),
      body: upcomingReadings.isEmpty
          ? const Center(child: Text('لا توجد قياسات مجدولة قريباً'))
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: upcomingReadings.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      'قياسات مجدولة قريباً',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
                    ),
                  );
                }
                final record = upcomingReadings[index - 1];
                return _buildMeasurementReminderCard(
                  context: context,
                  title: record['type'] ?? 'قياس',
                  value: record['time'] ?? 'غير محدد',
                  date: record['timestamp'] != null ? record['timestamp'].toString().substring(0, 16) : 'غير محدد',
                  icon: (record['type'] == 'ضغط الدم' ? Icons.favorite : (record['type'] == 'السكر' ? Icons.water_drop : (record['type'] == 'الوزن' ? Icons.monitor_weight : Icons.thermostat))),
                  color: record['iconColor'] ?? AppTheme.azureBlue,
                );
              },
            ),
    );
  }

  Widget _buildMeasurementReminderCard({
    required BuildContext context,
    required String title,
    required String value,
    required String date,
    required IconData icon,
    required Color color,
  }) {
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
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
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
                      title,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16),
                    ),
                    const Text(
                      'مجدول',
                      style: TextStyle(
                        color: AppTheme.azureBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
