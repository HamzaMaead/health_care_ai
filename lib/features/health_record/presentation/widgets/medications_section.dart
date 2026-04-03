import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class MedicationsSection extends StatelessWidget {
  const MedicationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأدوية والوصفات الطبية',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        MedicalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.medication, color: AppTheme.azureBlue),
                  const SizedBox(width: 8),
                  Text(
                    'قائمة الأدوية الحالية',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildMedicationItem(context, 'جلوكوفاج 500 ملغ', 'مرتين يومياً'),
              _buildMedicationItem(context, 'ليسينوبريل 10 ملغ', 'مرة يومياً'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(
                    'تنبيهات الحساسية',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildAllergyItem(context, 'البنسلين'),
              _buildAllergyItem(context, 'الفول السوداني'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMedicationItem(BuildContext context, String name, String dosage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.vaccines, color: AppTheme.azureBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(dosage, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergyItem(BuildContext context, String allergy) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(Icons.dangerous, size: 16, color: Colors.amber.shade800),
          const SizedBox(width: 8),
          Text(allergy, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.amber.shade900)),
        ],
      ),
    );
  }
}
