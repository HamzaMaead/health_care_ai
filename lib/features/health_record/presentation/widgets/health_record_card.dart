import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class HealthRecordCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final Color statusColor;
  final IconData? icon;
  final Color? iconColor;
  final String? iconEmoji;
  final Map<String, String> details;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onViewFile;

  const HealthRecordCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusColor,
    this.icon,
    this.iconColor,
    this.iconEmoji,
    required this.details,
    this.onEdit,
    this.onDelete,
    this.onViewFile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: iconEmoji != null
                ? Text(iconEmoji!, style: const TextStyle(fontSize: 22))
                : Icon(icon, color: iconColor ?? statusColor, size: 24),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 16,
                        height: 1.2,
                      ),
                  softWrap: true,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 12,
                          children: details.entries.where((e) => e.value.isNotEmpty).map((entry) {
                            return Container(
                              constraints: BoxConstraints(
                                minWidth: MediaQuery.of(context).size.width * 0.4,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 2, height: 10, color: AppTheme.azureBlue.withOpacity(0.5)),
                                      const SizedBox(width: 6),
                                      Text(
                                        entry.key,
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    entry.value,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).colorScheme.onSurface,
                                      height: 1.4,
                                    ),
                                    softWrap: true,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      if (onEdit != null || onDelete != null)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              if (onEdit != null)
                                IconButton(
                                  icon: const Icon(Icons.edit_note, color: AppTheme.azureBlue, size: 22),
                                  onPressed: onEdit,
                                ),
                              if (onDelete != null)
                                IconButton(
                                  icon: const Icon(Icons.delete_sweep_outlined, color: AppTheme.softCrimson, size: 22),
                                  onPressed: () => _showDeleteConfirmation(context),
                                ),
                            ],
                          ),
                        )
                    ],
                  ),
                  if (onViewFile != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onViewFile,
                        icon: const Icon(Icons.open_in_new, size: 18, color: AppTheme.azureBlue),
                        label: const Text('عرض الملف المرفق', style: TextStyle(color: AppTheme.azureBlue, fontSize: 13, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.azureBlue, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف $title؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (onDelete != null) onDelete!();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم الحذف بنجاح')),
                );
              },
              child: const Text('حذف', style: TextStyle(color: AppTheme.softCrimson)),
            ),
          ],
        );
      },
    );
  }
}
