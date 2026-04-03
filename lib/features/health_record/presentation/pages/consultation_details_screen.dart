import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class ConsultationDetailsScreen extends StatelessWidget {
  const ConsultationDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('تفاصيل الاستشارة الطبية'),
        backgroundColor: AppTheme.azureBlue,
        foregroundColor: Colors.white,
        leading: BackButton(
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildReportCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Center(
            child: Text(
              'تقرير الاستشارة',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E88E5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'تاريخ ووقت الاستشارة: 28 مارس 2026، 10:00 صباحاً',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(thickness: 1),
          const SizedBox(height: 24),

          // Patient Info
          const Text(
            'بيانات المريض',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C2B39),
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('الاسم:', 'أحمد محمد'),
          _buildInfoRow('العمر:', '35 سنة'),
          _buildInfoRow('التاريخ الطبي:', 'لا يوجد أمراض مزمنة مصرح بها'),

          const SizedBox(height: 24),
          const Divider(thickness: 1),
          const SizedBox(height: 24),

          // Consultation Summary
          const Text(
            'ملخص الاستشارة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C2B39),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'يعاني المريض من إرهاق عام وصداع نصفي مستمر منذ 3 أيام. تم إجراء تقييم أولي للعلامات الحيوية والتي كانت ضمن النطاق الطبيعي.',
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),

          const SizedBox(height: 24),

          // Medical Notes
          const Text(
            'الملاحظات الطبية / الوصفة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C2B39),
            ),
          ),
          const SizedBox(height: 12),
          _buildBulletPoint('الراحة لمدة 48 ساعة.'),
          _buildBulletPoint(
              'استخدام مسكن ألم عند الحاجة (باراسيتامول 500 ملغ).'),
          _buildBulletPoint('شرب كميات كافية من السوائل.'),
          _buildBulletPoint('مراجعة الطبيب في حال استمرار الأعراض أو تفاقمها.'),

          const SizedBox(height: 24),
          const Divider(thickness: 1),
          const SizedBox(height: 24),

          // Attached Files
          const Text(
            'الملفات المرفقة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C2B39),
            ),
          ),
          const SizedBox(height: 12),
          _buildFileItem('تقرير فحص الدم.pdf'),
          _buildFileItem('صورة أشعة_1.jpg'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 8, left: 10),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF1E88E5),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.black87, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileItem(String fileName) {
    bool isPdf = fileName.endsWith('.pdf');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isPdf ? Icons.picture_as_pdf : Icons.image,
            color: isPdf ? Colors.red : Colors.blue,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              fileName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.download, color: Colors.grey),
        ],
      ),
    );
  }
}
