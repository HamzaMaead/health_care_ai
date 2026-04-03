import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class AuditLogScreen extends StatelessWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthRecordProvider>();
    final logs = provider.getRecords('audit_logs');

    return Scaffold(
      appBar: const MainAppBar(
        title: 'سجل النشاطات (Audit Log)',
      ),
      body: Column(
        children: [
          _buildFilterBar(context),
          if (logs.isEmpty)
            const Expanded(child: Center(child: Text('لا توجد سجلات نشاط مسجلة')))
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16.0),
                itemCount: logs.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildLogCard(context, Map<String, String>.from(logs[index]));
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: AppTheme.pureWhite,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.date_range, size: 18),
              label: const Text('تصفية بالتاريخ'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.filter_list, size: 18),
              label: const Text('نوع النشاط'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(BuildContext context, Map<String, String> log) {
    IconData icon;
    Color color;

    switch (log['type']) {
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
        color = AppTheme.subtitleColor;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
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
                      Expanded(
                        child: Text(
                          log['title']!,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        log['time']!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    log['details']!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
