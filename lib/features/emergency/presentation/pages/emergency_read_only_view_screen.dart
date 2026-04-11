import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../../core/providers/profile_provider.dart';

class EmergencyReadOnlyViewScreen extends StatelessWidget {
  const EmergencyReadOnlyViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().currentProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('وصول الطوارئ'), // Emergency Access
        backgroundColor: AppTheme.softCrimson,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Prevent back button since it's a dedicated session
        actions: [
          TextButton(
            onPressed: () {
              context.go('/login'); // Simulating closing the session
            },
            child: const Text('إنهاء الجلسة', style: TextStyle(color: Colors.white)), // End Session
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileSection(context, profile),
            const SizedBox(height: 16),
            _buildCriticalInfoSection(context, profile),
            const SizedBox(height: 16),
            _buildMedicalHistorySection(context, profile),
            const SizedBox(height: 16),
            _buildInsuranceSection(context),
            const SizedBox(height: 32),
            _buildDisclaimerFooter(),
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
            backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
            backgroundImage: SafeImage.avatarImage(profile?.photoUrl),
            child: profile?.photoUrl == null || SafeImage.avatarImage(profile?.photoUrl) == null
                ? const Icon(Icons.person, size: 50, color: Colors.grey)
                : null,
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

  Widget _buildCriticalInfoSection(BuildContext context, dynamic profile) {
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
          _buildInfoRow('الحساسية:', 'غير محدد بالملف الحالي', isCritical: true),
          const SizedBox(height: 12),
          _buildInfoRow('تعليمات خاصة:', 'الرجوع لسجل الطوارئ الشامل للتحقق', isCritical: true),
        ],
      ),
    );
  }

  Widget _buildMedicalHistorySection(BuildContext context, dynamic profile) {
    List<String> conditions = [];
    if (profile?.hasDiabetes == true) conditions.add('السكري');
    if (profile?.hasHypertension == true) conditions.add('ارتفاع ضغط الدم');
    if (profile?.hasOtherConditions == true) conditions.add('حالات أخرى مسجلة');
    
    String conditionsText = conditions.isEmpty ? 'لا توجد أمراض مزمنة مسجلة' : conditions.join('، ');

    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التاريخ الطبي والأدوية',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
          ),
          const Divider(height: 24),
          _buildInfoRow('الأدوية الحالية:', 'يرجى مراجعة قسم الأدوية في التطبيق'),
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

  Widget _buildDisclaimerFooter() {
    return Column(
      children: [
        const Icon(Icons.info_outline, color: Colors.grey),
        const SizedBox(height: 8),
        const Text(
          'تاريخ آخر تحديث للمعلومات: 10 مارس 2026، الساعة 09:30 صباحاً',
          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        const Text(
          'إخلاء مسؤولية: هذه البيانات مقدمة من قبل المريض وقد لا تكون شاملة. يرجى اتباع البروتوكولات الطبية المعتمدة للتحقق.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'ستُغلق هذه الجلسة تلقائياً بعد 15 دقيقة من عدم النشاط.',
            style: TextStyle(fontSize: 12, color: Colors.brown),
          ),
        ),
      ],
    );
  }
}
