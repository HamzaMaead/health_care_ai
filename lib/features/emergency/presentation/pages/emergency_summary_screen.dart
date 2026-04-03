import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/health_record_provider.dart';

class EmergencySummaryScreen extends StatelessWidget {
  const EmergencySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().currentProfile;
    final healthRecordProvider = context.watch<HealthRecordProvider>();
    final allergies = healthRecordProvider.getRecords('allergies');
    final medications = healthRecordProvider.getRecords('medications');

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملخص الطبي للطوارئ'),
        backgroundColor: AppTheme.softCrimson,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileSection(context, profile),
            const SizedBox(height: 16),
            _buildCriticalInfoSection(context, profile, allergies),
            const SizedBox(height: 16),
            _buildMedicalHistorySection(context, profile, medications),
            const SizedBox(height: 16),
            _buildInsuranceSection(context),
            const SizedBox(height: 32),
            _buildActionButtons(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, dynamic profile) {
    int _calculateAge(DateTime? birthDate) {
      if (birthDate == null) return 0;
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age;
    }

    final int age = _calculateAge(profile?.birthDate);

    return MedicalCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.shade200,
            child: const Icon(Icons.person, size: 50, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile?.name ?? 'مستخدم',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.birthDate != null ? 'تاريخ الميلاد: ${profile.birthDate.year}/${profile.birthDate.month}/${profile.birthDate.day} ($age سنة)' : 'تاريخ الميلاد: غير محدد',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCriticalInfoSection(BuildContext context, dynamic profile, List<Map<String, dynamic>> allergies) {
    String allergiesText = allergies.isEmpty 
        ? 'لا توجد حساسيات مسجلة' 
        : allergies.map((a) => '${a['title']} (${a['severity']})').join('، ');

    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber, color: AppTheme.softCrimson),
              const SizedBox(width: 8),
              Text(
                'معلومات حيوية للطوارئ',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18, color: AppTheme.softCrimson),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow('فصيلة الدم:', profile?.bloodType ?? 'غير محدد', isCritical: true),
          const SizedBox(height: 12),
          _buildInfoRow('الحساسية:', allergiesText, isCritical: true),
        ],
      ),
    );
  }

  Widget _buildMedicalHistorySection(BuildContext context, dynamic profile, List<Map<String, dynamic>> medications) {
    List<String> conditions = [];
    if (profile?.hasDiabetes == true) conditions.add('السكري');
    if (profile?.hasHypertension == true) conditions.add('ارتفاع ضغط الدم');
    if (profile?.hasOtherConditions == true) conditions.add('حالات أخرى مسجلة');
    
    String conditionsText = conditions.isEmpty ? 'لا توجد أمراض مزمنة مسجلة' : conditions.join('، ');
    String medicationsText = medications.isEmpty 
        ? 'لا توجد أدوية مسجلة' 
        : medications.map((m) => '${m['title']} (${m['status']})').join('، ');

    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التاريخ الطبي والأدوية',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const Divider(height: 24),
          _buildInfoRow('الأدوية الحالية:', medicationsText),
          const SizedBox(height: 12),
          _buildInfoRow('الأمراض المزمنة:', conditionsText),
          const SizedBox(height: 12),
          _buildInfoRow('الوزن / الطول:', '${profile?.weight ?? "-"} كجم / ${profile?.height ?? "-"} سم'),
        ],
      ),
    );
  }

  Widget _buildInsuranceSection(BuildContext context) {
    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'معلومات التأمين',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const Divider(height: 24),
          _buildInfoRow('مقدم الخدمة:', 'التعاونية للتأمين'),
          const SizedBox(height: 8),
          _buildInfoRow('رقم البوليصة:', '10023456789'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isCritical = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: isCritical ? FontWeight.bold : FontWeight.normal,
              color: isCritical && label == 'الحساسية:' ? AppTheme.softCrimson : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.azureBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('عرض رمز الوصول الطارئ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          onPressed: () {
            context.push('/emergency_access_code');
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.azureBlue,
            side: const BorderSide(color: AppTheme.azureBlue),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          icon: const Icon(Icons.contact_phone),
          label: const Text('جهات اتصال الطوارئ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          onPressed: () {
            context.push('/emergency_contacts');
          },
        ),
      ],
    );
  }
}
