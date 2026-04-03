import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/alerts_provider.dart';

class AlertHistoryScreen extends StatelessWidget {
  const AlertHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'سجل التنبيهات',
      ),
      body: Consumer<AlertsProvider>(
        builder: (context, provider, child) {
          final alerts = provider.allAlerts;

          if (alerts.isEmpty) {
            return Center(
              child: Text(
                'لا توجد تنبيهات مسجلة',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: alerts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final alert = alerts[index];
              return _buildAlertTile(context, alert, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildAlertTile(BuildContext context, Map<String, dynamic> alert, AlertsProvider provider) {
    bool isUnread = alert['isUnread'] ?? false;
    String severity = alert['severity'] ?? 'Low';
    
    Color severityColor;
    IconData severityIcon;

    switch (severity.toLowerCase()) {
      case 'high':
        severityColor = AppTheme.softCrimson;
        severityIcon = Icons.warning; // Risk icon
        break;
      case 'medium':
        severityColor = Colors.orange;
        severityIcon = Icons.warning_amber;
        break;
      case 'low':
      default:
        severityColor = AppTheme.emeraldGreen;
        severityIcon = Icons.info_outline;
        break;
    }

    final date = alert['timestamp'] != null ? DateTime.parse(alert['timestamp'].toString()) : DateTime.now();
    
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final amPm = hour >= 12 ? 'مساءً' : 'صباحاً';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${hour12.toString().padLeft(2, '0')}:$minute $amPm';
    final alertId = alert['id'] ?? '';
    final title = alert['type'] ?? 'تنبيه';

    return Card(
      elevation: 0,
      color: isUnread ? Colors.blue.withValues(alpha: 0.05) : AppTheme.pureWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUnread ? AppTheme.azureBlue.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: InkWell(
        onTap: () {
          if (isUnread) {
            provider.markAsRead(alertId);
          }
          context.push('/early_warning_alerts');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: severityColor.withValues(alpha: 0.1),
                child: Icon(severityIcon, color: severityColor),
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
                            title,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: const BoxDecoration(
                              color: AppTheme.azureBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'المعرف: $alertId',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.subtitleColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppTheme.subtitleColor),
            ],
          ),
        ),
      ),
    );
  }
}
