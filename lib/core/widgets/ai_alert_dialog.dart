import 'package:flutter/material.dart';
import '../../features/models/health_insight_model.dart';
import '../theme/app_theme.dart';

class AIAlertDialog extends StatelessWidget {
  final HealthInsightModel insight;
  final VoidCallback onDismiss;

  const AIAlertDialog({
    super.key,
    required this.insight,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isCritical = insight.severityLevel == 'critical';
    final accentColor = isCritical ? AppTheme.softCrimson : Colors.orange;
    final icon = isCritical ? Icons.emergency : Icons.warning_rounded;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 10,
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 40),
              ),
              const SizedBox(height: 16),
              
              // Title
              Text(
                isCritical ? 'تنبيه طبي حرج للغاية' : 'تحذير طبي هام',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Summary
              Text(
                insight.summary,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Recommendation (Detailed Guidance Box)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.medical_services_outlined, size: 14, color: Colors.blueGrey),
                        SizedBox(width: 6),
                        Text(
                          'الإرشادات الطبية الموصى بها:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      insight.recommendation,
                      style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Call to Action
              ElevatedButton(
                onPressed: () {
                  onDismiss();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'فهمت الإرشاد والخطورة',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('إغلاق مؤقت', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
