import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/notification_provider.dart';
import '../../../../core/widgets/main_app_bar.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'الإشعارات',
        showSearch: false,
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          if (provider.notifications.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final n = provider.notifications[index];
              return _NotificationTile(notification: n);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'notifications_clear_fab',
        onPressed: () => context.read<NotificationProvider>().clearAll(),
        label: const Text('مسح الكل'),
        icon: const Icon(Icons.clear_all),
        backgroundColor: AppTheme.softCrimson,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('لا توجد إشعارات حالياً', style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.notifications;
    Color color = AppTheme.azureBlue;

    if (notification.type == 'ai_alert') {
      icon = Icons.auto_awesome;
      color = Colors.purple;
    } else if (notification.type == 'health_deterioration') {
      icon = Icons.warning_amber_rounded;
      color = AppTheme.softCrimson;
    } else if (notification.type == 'reminder') {
      icon = Icons.alarm;
      color = Colors.orange;
    } else if (notification.type == 'chat') {
      icon = Icons.chat_bubble_outline;
      color = AppTheme.emeraldGreen;
    }

    return Card(
      elevation: notification.isRead ? 0 : 2,
      color: notification.isRead ? Colors.grey.shade50 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: notification.isRead ? BorderSide.none : BorderSide(color: color.withOpacity(0.3)),
      ),
      child: ListTile(
        onTap: () {
          context.read<NotificationProvider>().markAsRead(notification.id);
          _handleNavigation(context);
        },
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(
              _formatTimestamp(notification.timestamp),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
        trailing: !notification.isRead 
            ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle))
            : null,
      ),
    );
  }

  String _formatTimestamp(DateTime ts) {
    final now = DateTime.now();
    final diff = now.difference(ts);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return '${ts.year}/${ts.month}/${ts.day}';
  }

  void _handleNavigation(BuildContext context) {
    if (notification.type == 'chat') {
      context.push('/chat_inbox');
    } else if (notification.type == 'ai_alert') {
      context.push('/ai_analytics_tab');
    } else if (notification.type == 'reminder') {
      context.push('/reminders');
    }
  }
}
