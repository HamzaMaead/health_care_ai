import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class VaccinationsSection extends StatelessWidget {
  const VaccinationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'التطبيقات والتطعيمات',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('إضافة'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        MedicalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVaccinationItem(context, 'لقاح الأنفلونزا السنوي', '2023/11/01', 'مستشفى الملك فهد'),
              const Divider(height: 24),
              _buildVaccinationItem(context, 'لقاح كوفيد-19 (الجرعة الثالثة)', '2022/05/10', 'مركز لقاحات الرياض'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVaccinationItem(BuildContext context, String name, String date, String location) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.emeraldGreen.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.health_and_safety, color: AppTheme.emeraldGreen, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 14, color: AppTheme.subtitleColor),
                  const SizedBox(width: 4),
                  Text(date, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(width: 12),
                  const Icon(Icons.location_on, size: 14, color: AppTheme.subtitleColor),
                  const SizedBox(width: 4),
                  Expanded(child: Text(location, style: Theme.of(context).textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
