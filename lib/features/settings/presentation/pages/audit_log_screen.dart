import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/audit_log_provider.dart';
import '../../../models/audit_log_model.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditLogProvider>().fetchLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuditLogProvider>();
    final logs = provider.logs;

    return Scaffold(
      appBar: const MainAppBar(
        title: 'سجل النشاطات (Audit Log)',
      ),
      body: Column(
        children: [
          _buildFilterBar(context),
          if (provider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (logs.isEmpty)
            const Expanded(child: Center(child: Text('لا توجد سجلات نشاط مسجلة')))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.fetchLogs(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: logs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildLogCard(context, logs[index]);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Theme.of(context).cardTheme.color,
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

  Widget _buildLogCard(BuildContext context, AuditLogModel log) {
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
        color = Theme.of(context).colorScheme.onSurfaceVariant;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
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
                          log.title,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        DateFormat('yyyy/MM/dd HH:mm').format(log.time),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    log.details,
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
