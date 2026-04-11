import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../providers/shared_session_provider.dart';
import '../../../models/shared_session_model.dart';
import '../../../models/medication_model.dart';
import '../../../models/diagnosis_model.dart';
import '../../../models/visit_model.dart';
import '../../../models/lab_result_model.dart';
import '../../../models/vaccination_model.dart';
import '../../../models/surgery_model.dart';
import '../../../models/imaging_result_model.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/audit_log_provider.dart';

class DoctorSharedViewScreen extends StatefulWidget {
  final String token;
  const DoctorSharedViewScreen({super.key, required this.token});

  @override
  State<DoctorSharedViewScreen> createState() => _DoctorSharedViewScreenState();
}

class _DoctorSharedViewScreenState extends State<DoctorSharedViewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.token.isEmpty) {
        // Guard: no token was passed — show error immediately
        context.read<SharedSessionProvider>().setError(
          'رابط غير صالح. يرجى مسح رمز QR صحيح.',
        );
      } else {
        context.read<SharedSessionProvider>().fetchSessionData(widget.token);
      }
    });
  }

  /// ينقل المستخدم للوحة التحكم الصحيحة حسب دوره:
  /// • طبيب  → /doctor_dashboard
  /// • مريض  → /
  void _navigateBack() {
    final isDoctor =
        context.read<AuthProvider>().currentUser?.isDoctor == true;
    context.go(isDoctor ? '/doctor_dashboard' : '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.azureBlue,
        title: const Text(
          'بوابة وصول الطبيب',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: _navigateBack,
        ),
      ),
      body: Consumer<SharedSessionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جارٍ تحميل البيانات المرخّص بها...'),
                ],
              ),
            );
          }

          if (provider.errorState != null) {
            return _buildErrorState(provider.errorState!);
          }

          if (provider.session == null) {
            return const Center(child: Text('لا توجد بيانات متاحة'));
          }

          // Log activity when data is successfully viewed by a doctor
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<AuditLogProvider>().logActivity(
              action: 'view',
              title: 'عرض سجل مريض',
              details: 'تم عرض السجل الطبي للمريض عبر رمز المشاركة: ${widget.token}',
              profileId: provider.session?.patientId,
            );
          });

          return _buildPermittedDashboard(context, provider);
        },
      ),
    );
  }

  // ─── حالة الخطأ ──────────────────────────────────────────────────────────
  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.gpp_bad, size: 64, color: AppTheme.softCrimson),
            const SizedBox(height: 16),
            Text(
              'الوصول مرفوض',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 24,
                color: AppTheme.softCrimson,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _navigateBack,
              child: const Text('العودة'),
            ),
          ],
        ),
      ),
    );
  }

  // ─── لوحة التحكم الرئيسية للطبيب ────────────────────────────────────────
  Widget _buildPermittedDashboard(
    BuildContext context,
    SharedSessionProvider provider,
  ) {
    final session = provider.session!;
    final remaining = session.remainingTime;
    final hoursLeft = remaining.inHours;
    final minsLeft = remaining.inMinutes % 60;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── رأس الجلسة ────────────────────────────────────────────────
          _buildSessionHeader(session, hoursLeft, minsLeft),
          const SizedBox(height: 16),

          // ─── شارة نوع المشاركة ─────────────────────────────────────────
          _buildTypeBadge(session),
          const SizedBox(height: 24),

          // ─── القياسات الحيوية ──────────────────────────────────────────
          if (session.selectedModules.contains('measurements')) ...[
            _buildSectionTitle('القياسات الحيوية الأخيرة', Icons.monitor_heart),
            const SizedBox(height: 8),
            if (provider.biometrics.isEmpty)
              _buildEmptyState('لا توجد قياسات مسجلة')
            else
              ...provider.biometrics.map((b) => _buildBiometricCard(b)),
            const SizedBox(height: 24),
          ],

          // ─── تحليلات الذكاء الاصطناعي ──────────────────────────────────
          if (session.selectedModules.contains('ai_insights')) ...[
            _buildSectionTitle('تحليلات الذكاء الاصطناعي', Icons.insights),
            const SizedBox(height: 8),
            if (provider.insights.isEmpty)
              _buildEmptyState('لا توجد تحليلات متوفرة')
            else
              ...provider.insights.map((insight) => _buildInsightCard(insight)),
            const SizedBox(height: 24),
          ],

          // ─── الأدوية الحالية ────────────────────────────────────────────
          if (session.selectedModules.contains('medications')) ...[
            _buildSectionTitle('الأدوية الحالية', Icons.medication),
            const SizedBox(height: 8),
            if (provider.medications.isEmpty)
              _buildEmptyState('لا توجد أدوية مسجلة')
            else
              ...provider.medications.map((m) => _buildMedicationCard(m)),
            const SizedBox(height: 24),
          ],

          // ─── سجل الحساسية ───────────────────────────────────────────────
          if (session.selectedModules.contains('allergies')) ...[
            _buildSectionTitle('سجل الحساسية', Icons.warning_amber),
            const SizedBox(height: 8),
            if (provider.allergies.isEmpty)
              _buildEmptyState('لا توجد حساسية مسجلة')
            else
              ...provider.allergies.map(
                (a) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: a.severity == 'شديدة'
                      ? AppTheme.softCrimson.withValues(alpha: 0.07)
                      : null,
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber,
                      color: a.severity == 'شديدة'
                          ? AppTheme.softCrimson
                          : Colors.orange,
                    ),
                    title: Text(
                      a.allergen,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('النوع: ${a.type} | الحِدّة: ${a.severity}'),
                        if (a.treatment.isNotEmpty)
                          Text('العلاج الموصى به: ${a.treatment}', style: const TextStyle(fontSize: 11, color: Colors.teal)),
                        if (a.notes.isNotEmpty)
                          Text('ملاحظات إضافية: ${a.notes}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    trailing: a.symptoms.isNotEmpty
                        ? Tooltip(
                            message: 'الأعراض: ${a.symptoms}',
                            child: const Icon(
                              Icons.info_outline,
                              color: Colors.grey,
                            ),
                          )
                        : null,
                    isThreeLine: a.treatment.isNotEmpty || a.notes.isNotEmpty,
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],

          // ─── الفحوصات المخبرية ──────────────────────────────────────────
          if (session.selectedModules.contains('lab_results')) ...[
            _buildSectionTitle('الفحوصات العيادية والمخبرية', Icons.biotech),
            const SizedBox(height: 8),
            if (provider.labResults.isEmpty)
              _buildEmptyState('لا توجد فحوصات مسجلة')
            else
              ...provider.labResults.map((lr) => _buildLabResultCard(lr)),
            const SizedBox(height: 24),
          ],

          // ─── التطعيمات ─────────────────────────────────────────────────
          if (session.selectedModules.contains('vaccinations')) ...[
            _buildSectionTitle('سجل التطعيمات', Icons.vaccines),
            const SizedBox(height: 8),
            if (provider.vaccinations.isEmpty)
              _buildEmptyState('لا توجد تطعيمات مسجلة')
            else
              ...provider.vaccinations.map((vac) => _buildVaccinationCard(vac)),
            const SizedBox(height: 24),
          ],

          // ─── العمليات الجراحية ─────────────────────────────────────────
          if (session.selectedModules.contains('surgeries')) ...[
            _buildSectionTitle('التاريخ الجراحي', Icons.local_hospital),
            const SizedBox(height: 8),
            if (provider.surgeries.isEmpty)
              _buildEmptyState('لا توجد عمليات جراحية مسجلة')
            else
              ...provider.surgeries.map((sur) => _buildSurgeryCard(sur)),
            const SizedBox(height: 24),
          ],

          // ─── التشخيصات الطبية ─────────────────────────────────────────
          if (session.selectedModules.contains('diagnoses')) ...[
            _buildSectionTitle('التشخيصات الطبية', Icons.assignment_turned_in),
            const SizedBox(height: 8),
            if (provider.diagnoses.isEmpty)
              _buildEmptyState('لا توجد تشخيصات مسجلة')
            else
              ...provider.diagnoses.map((d) => _buildDiagnosisCard(d)),
            const SizedBox(height: 24),
          ],

          // ─── الزيارات الطبية ──────────────────────────────────────────
          if (session.selectedModules.contains('visits')) ...[
            _buildSectionTitle('سجل الزيارات', Icons.history),
            const SizedBox(height: 8),
            if (provider.visits.isEmpty)
              _buildEmptyState('لا توجد زيارات سابقة مسجلة')
            else
              ...provider.visits.map((v) => _buildVisitCard(v)),
            const SizedBox(height: 24),
          ],

          // ─── النتائج الإشعاعية ─────────────────────────────────────────
          if (session.selectedModules.contains('imaging_results')) ...[
            _buildSectionTitle('النتائج الإشعاعية', Icons.portrait),
            const SizedBox(height: 8),
            if (provider.imagingResults.isEmpty)
              _buildEmptyState('لا توجد نتائج إشعاعية')
            else
              ...provider.imagingResults.map((img) => _buildImagingCard(img)),
            const SizedBox(height: 24),
          ],

          // ─── المستندات والملفات الطبية ───────────────────────────────────
          if (session.selectedModules.contains('documents')) ...[
            _buildSectionTitle('المستندات والملفات', Icons.file_present),
            const SizedBox(height: 8),
            if (provider.documents.isEmpty)
              _buildEmptyState('لا توجد ملفات متوفرة')
            else
              ...provider.documents.map((doc) => _buildDocumentCard(doc)),
            const SizedBox(height: 24),
          ],

          // ─── تذييل إخلاء المسؤولية ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '⚠️ هذه البيانات مشاركة مؤقتة لأغراض طبية فقط. '
              'تتحمل مسؤولية حفظ سريّتها وعدم إعادة نشرها.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─── مكوّنات البناء ─────────────────────────────────────────────────────

  Widget _buildSessionHeader(
    SharedSessionModel session,
    int hoursLeft,
    int minsLeft,
  ) {
    final isExpiringSoon = hoursLeft < 2;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (isExpiringSoon ? Colors.red : Colors.amber).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isExpiringSoon ? Colors.red : Colors.amber).withValues(
            alpha: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isExpiringSoon ? Icons.timer_off : Icons.timer,
                color: isExpiringSoon ? Colors.red : Colors.amber.shade800,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hoursLeft > 0
                      ? 'ينتهي هذا الرابط خلال: $hoursLeft ساعة و$minsLeft دقيقة'
                      : 'ينتهي خلال: $minsLeft دقيقة',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isExpiringSoon ? Colors.red : Colors.amber.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                'أُنشئ في: ${DateFormat('yyyy-MM-dd HH:mm').format(session.createdAt)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(SharedSessionModel session) {
    final isConsultation = session.shareType == ShareType.consultation;
    return Row(
      children: [
        Chip(
          avatar: Icon(
            isConsultation ? Icons.flash_on : Icons.folder_open,
            size: 16,
            color: Colors.white,
          ),
          label: Text(
            isConsultation ? 'استشارة سريعة' : 'الملف الطبي الكامل',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          backgroundColor: isConsultation ? Colors.orange : AppTheme.azureBlue,
        ),
        const Spacer(),
        const Icon(Icons.shield, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        const Text(
          'مشاركة آمنة',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.azureBlue, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.azureBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildBiometricCard(dynamic b) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.monitor_heart,
          color: b.isAbnormal ? AppTheme.softCrimson : AppTheme.azureBlue,
        ),
        title: Text(
          '${b.type}: ${b.value}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(DateFormat('yyyy-MM-dd HH:mm').format(b.timestamp)),
        trailing: b.isAbnormal
            ? const Icon(Icons.warning, color: Colors.orange)
            : const Icon(Icons.check_circle, color: Colors.green),
      ),
    );
  }

  Widget _buildInsightCard(dynamic insight) {
    final isCritical = insight.severityLevel == 'critical';
    final isHigh = insight.severityLevel == 'high';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isCritical
          ? AppTheme.softCrimson.withValues(alpha: 0.07)
          : isHigh
          ? Colors.orange.withValues(alpha: 0.07)
          : null,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCritical ? Icons.warning : Icons.insights,
                  color: isCritical ? AppTheme.softCrimson : AppTheme.azureBlue,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insight.summary,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isCritical ? AppTheme.softCrimson : null,
                    ),
                  ),
                ),
                _buildSeverityChip(insight.severityLevel),
              ],
            ),
            const SizedBox(height: 8),
            Text(insight.recommendation, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 4),
            Text(
              'صدر في: ${DateFormat('yyyy-MM-dd').format(insight.timestamp)}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityChip(String level) {
    final (label, color) = switch (level) {
      'critical' => ('حرج', Colors.red),
      'high' => ('عالي', Colors.orange),
      'medium' => ('متوسط', Colors.amber),
      _ => ('منخفض', Colors.green),
    };
    return Chip(
      label: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildDiagnosisCard(DiagnosisModel d) {
    AppLogger.info('Building DiagnosisCard for: ${d.diagnosis}');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.assignment_turned_in, color: AppTheme.azureBlue),
        title: Row(
          children: [
            Expanded(child: Text(d.diagnosis, style: const TextStyle(fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                d.status,
                style: const TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التاريخ: ${DateFormat('yyyy-MM-dd').format(d.date)} | الحِدّة: ${d.severity}'),
            if (d.notes.isNotEmpty)
              Text('الملاحظات: ${d.notes}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildMedicationCard(MedicationModel m) {
    AppLogger.info('Building MedicationCard for: ${m.name}');
    final isActive = m.status == 'نشط';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.medical_services, color: AppTheme.azureBlue),
        title: Row(
          children: [
            Expanded(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                m.status,
                style: TextStyle(
                  fontSize: 10, 
                  color: isActive ? Colors.green : Colors.grey, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('النوع: ${m.type} | الجرعة: ${m.dosage}'),
            Text('التكرار: ${m.frequency}'),
            Text('الطبيب الواصف: ${m.doctor.isNotEmpty ? m.doctor : "غير محدد"}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            if (m.startDate != null)
              Text(
                'بدأ في: ${DateFormat('yyyy-MM-dd').format(m.startDate!)}' + 
                (m.endDate != null ? ' | ينتهي: ${DateFormat('yyyy-MM-dd').format(m.endDate!)}' : ''),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            if (m.notes.isNotEmpty)
              Text('ملاحظات: ${m.notes}', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildVisitCard(VisitModel v) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.history, color: AppTheme.azureBlue),
        title: Text(v.reasonForVisit.isNotEmpty ? v.reasonForVisit : 'زيارة طبية', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الطبيب: ${v.doctorName}'),
            Text('بتاريخ: ${DateFormat('yyyy-MM-dd').format(v.date)}'),
            if (v.diagnosis.isNotEmpty)
              Text('التشخيص: ${v.diagnosis}', style: const TextStyle(fontSize: 12, color: Colors.indigo, fontWeight: FontWeight.w500)),
            if (v.treatment.isNotEmpty)
              Text('العلاج: ${v.treatment}', style: const TextStyle(fontSize: 12, color: AppTheme.emeraldGreen)),
            if (v.notes.isNotEmpty)
              Text('ملاحظات: ${v.notes}', style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildLabResultCard(LabResultModel lr) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.biotech, color: AppTheme.azureBlue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    lr.type,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Text(
                  DateFormat('yyyy-MM-dd').format(lr.date),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildClinicalTag('النتيجة: ${lr.result}', Colors.indigo),
                if (lr.referenceRange.isNotEmpty) _buildClinicalTag('المعدل: ${lr.referenceRange}', Colors.grey),
                if (lr.labName.isNotEmpty) _buildClinicalTag('المختبر: ${lr.labName}', Colors.blueGrey),
              ],
            ),
            if (lr.notes.isNotEmpty) _buildClinicalNotes(lr.notes),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccinationCard(VaccinationModel vac) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.vaccines, color: Colors.teal, size: 20),
        title: Text(vac.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('التاريخ: ${DateFormat('yyyy-MM-dd').format(vac.date)}'),
            if (vac.notes.isNotEmpty) Text('ملاحظات: ${vac.notes}', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
          ],
        ),
        trailing: const Icon(Icons.check_circle, color: Colors.teal, size: 18),
      ),
    );
  }

  Widget _buildSurgeryCard(SurgeryModel sur) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_hospital, color: Colors.indigo, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(sur.procedure, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                Text(DateFormat('yyyy-MM-dd').format(sur.date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildClinicalTag('الجراح: ${sur.surgeon}', Colors.indigo),
                if (sur.hospital.isNotEmpty) _buildClinicalTag('المستشفى: ${sur.hospital}', Colors.blueGrey),
              ],
            ),
            if (sur.notes.isNotEmpty) _buildClinicalNotes(sur.notes),
          ],
        ),
      ),
    );
  }

  Widget _buildClinicalTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildClinicalNotes(String notes) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Text(
        notes,
        style: const TextStyle(fontSize: 11, color: Colors.black87, height: 1.4),
      ),
    );
  }

  Widget _buildImagingCard(ImagingResultModel img) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.portrait, color: Colors.teal, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(img.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                Text(DateFormat('yyyy-MM-dd').format(img.date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            _buildClinicalTag('النتيجة: ${img.result}', Colors.teal),
            if (img.radiologistName.isNotEmpty) 
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _buildClinicalTag('طبيب الأشعة: ${img.radiologistName}', Colors.blueGrey),
              ),
            if (img.notes.isNotEmpty) _buildClinicalNotes(img.notes),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard(Map<String, dynamic> doc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.file_copy, color: AppTheme.azureBlue),
        title: Text(doc['title'] ?? 'ملف طبي', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('النوع: ${doc['type'] ?? 'PDF'}'),
        trailing: const Icon(Icons.download, color: Colors.grey, size: 18),
        onTap: () {
          // Implement file viewing logic here
        },
      ),
    );
  }
}
