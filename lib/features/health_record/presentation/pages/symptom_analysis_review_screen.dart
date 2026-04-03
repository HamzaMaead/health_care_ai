import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class SymptomAnalysisReviewScreen extends StatelessWidget {
  const SymptomAnalysisReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة تحليل الأعراض'),
        backgroundColor: AppTheme.emeraldGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPatientContext(context),
            const SizedBox(height: 24),
            Text(
              'الأعراض المبلغ عنها',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            _buildSymptomsList(context),
            const SizedBox(height: 24),
            Text(
              'نتائج تقييم الذكاء الاصطناعي',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            _buildAiEvaluation(context),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () => context.pop(),
              child: const Text('العودة للسجل الصحي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientContext(BuildContext context) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.access_time, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'تاريخ التقييم: 14 أكتوبر 2026, 09:30 صباحاً',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomsList(BuildContext context) {
    final symptoms = ['صداع نصفي مستمر منذ يومين', 'غثيان خفيف', 'حساسية للضوء'];
    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: symptoms.map((symptom) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.coronavirus, size: 20, color: AppTheme.softCrimson),
              const SizedBox(width: 8),
              Expanded(child: Text(symptom, style: const TextStyle(fontSize: 16))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildAiEvaluation(BuildContext context) {
    return MedicalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.amber),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مستوى الخطورة: متوسط (يتطلب تقييم طبي)',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'التشخيصات المحتملة بناءً على الوصف:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• نوبة صداع نصفي (شقيقة)'),
                Text('• إجهاد بصري مرتبط بالشاشات'),
                Text('• جفاف خفيف'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'توصيات أولية:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'يُنصح بالتواجد في غرفة هادئة ومظلمة، تناول مسكنات الألم الموصوفة مسبقاً، وشرب السوائل. في حال تفاقم الأعراض أو ظهور تنميل يجب التوجه للطوارئ المباشرة.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
