import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/shared_session_provider.dart';
import '../../../models/shared_session_model.dart';
import 'package:intl/intl.dart';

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
      context.read<SharedSessionProvider>().fetchSessionData(widget.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.azureBlue,
        title: const Text('بوابة وصول الطبيب', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => context.go('/'),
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
                    fontSize: 24, color: AppTheme.softCrimson),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة'),
            ),
          ],
        ),
      ),
    );
  }

  // ─── لوحة التحكم الرئيسية للطبيب ────────────────────────────────────────
  Widget _buildPermittedDashboard(BuildContext context, SharedSessionProvider provider) {
    final session = provider.session!;
    final remaining = session.remainingTime;
    final hoursLeft  = remaining.inHours;
    final minsLeft   = remaining.inMinutes % 60;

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
          if (session.selectedModules.contains('biometric_readings')) ...[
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
              ...provider.medications.map((m) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.medical_services, color: AppTheme.azureBlue),
                      title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('الجرعة: ${m.dosage}\nالتكرار: ${m.frequency}'),
                      isThreeLine: true,
                    ),
                  )),
            const SizedBox(height: 24),
          ],

          // ─── سجل الحساسية ───────────────────────────────────────────────
          if (session.selectedModules.contains('allergies')) ...[
            _buildSectionTitle('سجل الحساسية', Icons.warning_amber),
            const SizedBox(height: 8),
            if (provider.allergies.isEmpty)
              _buildEmptyState('لا توجد حساسية مسجلة')
            else
              ...provider.allergies.map((a) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: a.severity == 'شديدة'
                        ? AppTheme.softCrimson.withValues(alpha: 0.07)
                        : null,
                    child: ListTile(
                      leading: Icon(
                        Icons.warning_amber,
                        color: a.severity == 'شديدة' ? AppTheme.softCrimson : Colors.orange,
                      ),
                      title: Text(a.allergen, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('النوع: ${a.type} | الحِدّة: ${a.severity}'),
                      trailing: a.symptoms.isNotEmpty
                          ? Tooltip(
                              message: 'الأعراض: ${a.symptoms}',
                              child: const Icon(Icons.info_outline, color: Colors.grey),
                            )
                          : null,
                    ),
                  )),
            const SizedBox(height: 24),
          ],

          // ─── الفحوصات المخبرية ──────────────────────────────────────────
          if (session.selectedModules.contains('lab_results')) ...[
            _buildSectionTitle('الفحوصات العيادية والمخبرية', Icons.biotech),
            const SizedBox(height: 8),
            if (provider.labResults.isEmpty)
              _buildEmptyState('لا توجد فحوصات مسجلة')
            else
              ...provider.labResults.map((lr) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.biotech, color: AppTheme.azureBlue),
                      title: Text(lr.type, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'النتيجة: ${lr.result}\nالتاريخ: ${DateFormat('yyyy-MM-dd').format(lr.date)}',
                      ),
                      isThreeLine: true,
                    ),
                  )),
            const SizedBox(height: 24),
          ],

          // ─── التطعيمات ─────────────────────────────────────────────────
          if (session.selectedModules.contains('vaccinations')) ...[
            _buildSectionTitle('سجل التطعيمات', Icons.vaccines),
            const SizedBox(height: 8),
            if (provider.vaccinations.isEmpty)
              _buildEmptyState('لا توجد تطعيمات مسجلة')
            else
              ...provider.vaccinations.map((vac) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.vaccines, color: Colors.teal),
                      title: Text(vac.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('التاريخ: ${DateFormat('yyyy-MM-dd').format(vac.date)}'),
                      trailing: const Icon(Icons.check_circle, color: Colors.teal),
                    ),
                  )),
            const SizedBox(height: 24),
          ],

          // ─── العمليات الجراحية ─────────────────────────────────────────
          if (session.selectedModules.contains('surgeries')) ...[
            _buildSectionTitle('التاريخ الجراحي', Icons.local_hospital),
            const SizedBox(height: 8),
            if (provider.surgeries.isEmpty)
              _buildEmptyState('لا توجد عمليات جراحية مسجلة')
            else
              ...provider.surgeries.map((sur) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.local_hospital, color: AppTheme.azureBlue),
                      title: Text(sur.procedure, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'التاريخ: ${DateFormat('yyyy-MM-dd').format(sur.date)}\n'
                        'الطبيب: ${sur.surgeon} | المستشفى: ${sur.hospital}',
                      ),
                      isThreeLine: true,
                    ),
                  )),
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

  Widget _buildSessionHeader(SharedSessionModel session, int hoursLeft, int minsLeft) {
    final isExpiringSoon = hoursLeft < 2;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (isExpiringSoon ? Colors.red : Colors.amber).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isExpiringSoon ? Colors.red : Colors.amber).withValues(alpha: 0.5),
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
        const Text('مشاركة آمنة', style: TextStyle(fontSize: 11, color: Colors.grey)),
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
        title: Text('${b.type}: ${b.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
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
      'high'     => ('عالي', Colors.orange),
      'medium'   => ('متوسط', Colors.amber),
      _          => ('منخفض', Colors.green),
    };
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
