import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الملف الطبي الشخصي',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.5,
          children: [
            _buildInfoCard(context, 'فصيلة الدم', 'O+', Icons.bloodtype, AppTheme.softCrimson),
            _buildInfoCard(context, 'الطول', '175 سم', Icons.height, AppTheme.azureBlue),
            _buildInfoCard(context, 'الوزن', '75 كجم', Icons.monitor_weight, AppTheme.emeraldGreen),
            _buildInfoCard(context, 'تاريخ الميلاد', '1990/05/15', Icons.cake, Colors.orange),
          ],
        ),
        const SizedBox(height: 16),
        MedicalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.medical_services, color: AppTheme.azureBlue),
                  const SizedBox(width: 8),
                  Text(
                    'التشخيصات الدائمة',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDiagnosisItem(context, 'السكري من النوع 1'),
              _buildDiagnosisItem(context, 'ارتفاع ضغط الدم'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisItem(BuildContext context, String diagnosis) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppTheme.azureBlue),
          const SizedBox(width: 8),
          Text(diagnosis, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
