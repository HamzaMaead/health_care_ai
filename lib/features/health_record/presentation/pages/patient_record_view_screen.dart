import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/shared_session_model.dart';
import '../../../models/diagnosis_model.dart';
import '../../../models/medication_model.dart';
import '../../../models/allergy_model.dart';
import '../../../models/vaccination_model.dart';
import '../../../models/lab_result_model.dart';
import '../../../models/imaging_result_model.dart';
import '../../../models/surgery_model.dart';
import '../../../models/visit_model.dart';
import '../../../models/biometric_reading_model.dart';
import '../../../models/health_insight_model.dart';

/// Doctor's READ-ONLY view of a patient's shared medical record.
///
/// ┌─────────────────────────────────────────────────────────────────────┐
/// │  ACCESS CONTROL — THREE LAYERS:                                     │
/// │  1. isExpired  → UTC timer reaches 0 → session auto-closed          │
/// │  2. isRevoked  → fetch fails with 'SESSION_REVOKED' → blocked       │
/// │  3. selectedModules → ONLY those data sections are visible          │
/// └─────────────────────────────────────────────────────────────────────┘
class PatientRecordViewScreen extends StatefulWidget {
  final SharedSessionModel? session;
  final String? token;

  const PatientRecordViewScreen({
    super.key,
    this.session,
    this.token,
  });

  @override
  State<PatientRecordViewScreen> createState() =>
      _PatientRecordViewScreenState();
}

class _PatientRecordViewScreenState
    extends State<PatientRecordViewScreen> {
  bool _isLoading = true;
  String? _error;

  SharedSessionModel? _session;
  String? _patientName;
  String? _patientPhotoUrl;

  // ── Permitted Data ────────────────────────────────────────────────────────────
  List<DiagnosisModel> _diagnoses = [];
  List<MedicationModel> _medications = [];
  List<AllergyModel> _allergies = [];
  List<VaccinationModel> _vaccinations = [];
  List<LabResultModel> _labResults = [];
  List<ImagingResultModel> _imagingResults = [];
  List<SurgeryModel> _surgeries = [];
  List<VisitModel> _visits = [];
  List<BiometricReadingModel> _biometrics = [];
  List<HealthInsightModel> _insights = [];
  List<dynamic> _documents = [];

  // ── Session Timer ─────────────────────────────────────────────────────────────
  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ── Data Loading ──────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    try {
      if (widget.session == null && widget.token == null) {
        setState(() {
          _error = 'لا توجد جلسة مشاركة. يرجى استخدام رابط صحيح.';
          _isLoading = false;
        });
        return;
      }

      Map<String, dynamic>? payload;
      SharedSessionModel? session = widget.session;

      if (session != null) {
        if (session.isInvalid) {
          setState(() {
            _error = session.isRevoked
                ? 'تم إلغاء صلاحية هذه الجلسة من قِبل المريض.'
                : 'انتهت صلاحية هذه الجلسة.';
            _isLoading = false;
          });
          return;
        }
        payload = await SharingService().fetchAndValidateSharedData(session.token);
        _session = session;
      } else if (widget.token != null) {
        payload = await SharingService().fetchAndValidateSharedData(widget.token!);
        _session = payload?['session'] as SharedSessionModel?;
      }

      if (payload == null || _session == null) {
        setState(() {
          _error = 'الرابط غير صالح أو انتهت صلاحيته.';
          _isLoading = false;
        });
        return;
      }

      _parsePayload(payload);
      _remainingSeconds = _session!.remainingTime.inSeconds;
      _startCountdown();

      setState(() => _isLoading = false);
    } catch (e) {
      String msg;
      if (e == 'SESSION_EXPIRED') {
        msg = 'انتهت صلاحية الجلسة. لا يمكن عرض البيانات.';
      } else if (e == 'SESSION_REVOKED') {
        msg = 'قام المريض بإلغاء صلاحية الوصول لهذا الملف.';
      } else if (e == 'SESSION_NOT_FOUND') {
        msg = 'لم يتم العثور على الجلسة. الرابط غير صحيح.';
      } else {
        msg = 'حدث خطأ. يرجى التحقق من الاتصال والمحاولة لاحقاً.';
        AppLogger.error('PatientRecordViewScreen load error', e);
      }
      setState(() {
        _error = msg;
        _isLoading = false;
      });
    }
  }

  void _parsePayload(Map<String, dynamic> payload) {
    List<T> safeMap<T>(dynamic data, T Function(String id, Map<String, dynamic> data) mapper, String label) {
       if (data == null || data is! List) return [];
       List<T> results = [];
       for (var item in data) {
         try {
           final docId = item.id;
           final docData = item.data() as Map<String, dynamic>;
           results.add(mapper(docId, docData));
         } catch (e) {
           AppLogger.warning('Failed to map individual $label record: $e');
         }
       }
       return results;
    }

    _diagnoses = safeMap(payload['diagnoses'], (id, data) => DiagnosisModel.fromMap(id, data), 'diagnosis');
    _medications = safeMap(payload['medications'], (id, data) => MedicationModel.fromMap(id, data), 'medication');
    _allergies = safeMap(payload['allergies'], (id, data) => AllergyModel.fromMap(id, data), 'allergy');
    _vaccinations = safeMap(payload['vaccinations'], (id, data) => VaccinationModel.fromMap(id, data), 'vaccination');
    _labResults = safeMap(payload['lab_results'], (id, data) => LabResultModel.fromMap(id, data), 'lab');
    _imagingResults = safeMap(payload['imaging_results'], (id, data) => ImagingResultModel.fromMap(id, data), 'imaging');
    _surgeries = safeMap(payload['surgeries'], (id, data) => SurgeryModel.fromMap(id, data), 'surgery');
    _visits = safeMap(payload['visits'], (id, data) => VisitModel.fromMap(id, data), 'visit');
    _biometrics = safeMap(payload['biometric_readings'], (id, data) => BiometricReadingModel.fromMap(id, data), 'biometric');
    
    try {
      _insights = safeMap(payload['ai_insights'], (id, data) => HealthInsightModel.fromJson(id, data), 'insight');
    } catch (e) { AppLogger.warning('Insight parsing failed: $e'); }

    try {
      _documents = (payload['documents'] as List? ?? [])
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse documents'); }
  }

  // ── Timer ─────────────────────────────────────────────────────────────────────

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          timer.cancel();
          _onSessionExpired();
        }
      });
    });
  }

  void _onSessionExpired() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('انتهت الجلسة', style: TextStyle(color: AppTheme.softCrimson)),
        content: const Text('انتهت مدة صلاحية هذه الجلسة. لا يمكن الوصول للبيانات.'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              if (context.canPop()) context.pop();
            },
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  String get _formattedCountdown {
    int h = _remainingSeconds ~/ 3600;
    int m = (_remainingSeconds % 3600) ~/ 60;
    int s = _remainingSeconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ── Build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.azureBlue),
              const SizedBox(height: 16),
              Text('جاري تحميل التقرير الطبي...', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('خطأ في الوصول'), backgroundColor: AppTheme.softCrimson, foregroundColor: Colors.white),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_person_outlined, size: 80, color: AppTheme.softCrimson),
                const SizedBox(height: 24),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.6)),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue, foregroundColor: Colors.white),
                  child: const Text('العودة'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final session = _session!;
    final modules = session.selectedModules;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _showEndConfirmation(context);
      },
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: 260,
                  pinned: true,
                  elevation: innerBoxIsScrolled ? 2 : 0,
                  automaticallyImplyLeading: false,
                  backgroundColor: AppTheme.azureBlue,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 35,
                                  backgroundColor: Colors.white24,
                                  backgroundImage: SafeImage.avatarImage(_patientPhotoUrl),
                                  child: _patientPhotoUrl == null || SafeImage.avatarImage(_patientPhotoUrl) == null
                                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_patientName ?? 'ملف مريض',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold)),
                                      _statusBadge(
                                          session.shareType == ShareType.consultation
                                              ? 'استشارة سريعة'
                                              : 'ملف طبي كامل',
                                          Colors.white24),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _statusBadge('$_formattedCountdown متبقي', Colors.white24),
                                _statusBadge('للقراءة فقط', Colors.orange),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _headerInfo(Icons.verified_user, 'موثق من المريض'),
                                const SizedBox(width: 20),
                                _headerInfo(Icons.history, session.shareType == ShareType.consultation ? 'استشارة' : 'ملف كامل'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  bottom: TabBar(
                    indicatorColor: Colors.white,
                    indicatorWeight: 3,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    tabs: [
                      const Tab(text: 'ملخص'),
                      const Tab(text: 'خطة العلاج'),
                      const Tab(text: 'مخبريات'),
                      const Tab(text: 'تحليل AI'),
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: [
                _buildSummaryTab(modules),
                _buildTreatmentTab(modules),
                _buildLabsTab(modules),
                _buildAIInsightsTab(modules),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softCrimson,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _showEndConfirmation(context),
              child: const Text('إنهاء المراجعة الطبية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _headerInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  // ── Tab Contents ─────────────────────────────────────────────────────────────

  Widget _buildSummaryTab(List<String> modules) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (modules.contains('diagnoses') && _diagnoses.isNotEmpty) ...[
          _tabHeader('التشخيصات السارية', Colors.blue),
          ..._diagnoses.map((d) => _medicalCard(
            title: d.diagnosis,
            subtitle: 'تاريخ: ${_formatDateShort(d.date)}',
            tags: [_tag(d.severity, _getSeverityColor(d.severity))],
            details: d.notes,
          )),
        ],
        if (modules.contains('allergies') && _allergies.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('الحساسية والتحذيرات', Colors.red),
          ..._allergies.map((a) => _medicalCard(
            title: a.allergen,
            subtitle: a.type,
            tags: [_tag(a.severity, Colors.red)],
            details: 'الأعراض: ${a.symptoms}',
          )),
        ],
        if (modules.contains('visits') && _visits.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('تاريخ الزيارات الميدانية', Colors.teal),
          ..._visits.map((v) => _medicalCard(
            title: v.reasonForVisit.isEmpty ? 'زيارة عامة' : v.reasonForVisit,
            subtitle: 'د. ${v.doctorName} · ${_formatDateShort(v.date)}',
          )),
        ],
        if (modules.contains('documents') && _documents.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('المرفقات الطبية', Colors.brown),
          ..._documents.map((doc) => _medicalCard(
            title: doc['fileName'] ?? 'ملف طبي',
            subtitle: 'النوع: ${doc['fileType'] ?? 'غير معروف'}',
            content: _infoBit(Icons.attach_file, 'رقم المرجع', doc['id'] ?? '...'),
          )),
        ],
        _buildEmptyCheck([_diagnoses, _allergies, _visits, _documents]),
      ],
    );
  }

  Widget _buildTreatmentTab(List<String> modules) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (modules.contains('medications') && _medications.isNotEmpty) ...[
          _tabHeader('الأدوية الموصوفة حالياً', Colors.orange),
          ..._medications.map((m) => _medicalCard(
            title: m.name,
            subtitle: 'د. ${m.doctor} · ${m.type}',
            content: Row(
              children: [
                _infoBit(Icons.scale, 'الجرعة', m.dosage),
                const SizedBox(width: 24),
                _infoBit(Icons.repeat, 'التكرار', m.frequency),
              ],
            ),
            details: m.notes,
            tags: [_tag(m.status, m.status == 'نشط' ? Colors.green : Colors.grey)],
          )),
        ],
        if (modules.contains('vaccinations') && _vaccinations.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('سجل التحصينات', Colors.green),
          ..._vaccinations.map((v) => _medicalCard(
            title: v.name,
            subtitle: 'تاريخ الجرعة: ${_formatDateShort(v.date)}',
            details: v.notes,
          )),
        ],
        if (modules.contains('surgeries') && _surgeries.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('العمليات والإجراءات الجراحية', Colors.amber.shade800),
          ..._surgeries.map((s) => _medicalCard(
            title: s.procedure,
            subtitle: '${s.hospital} · ${_formatDateShort(s.date)}',
            content: _infoBit(Icons.person_outline, 'الجراح المسؤول', s.surgeon),
            details: s.notes,
          )),
        ],
        _buildEmptyCheck([_medications, _vaccinations, _surgeries]),
      ],
    );
  }

  Widget _buildLabsTab(List<String> modules) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (modules.contains('lab_results') && _labResults.isNotEmpty) ...[
          _tabHeader('نتائج الفحوص المخبرية', Colors.purple),
          ..._labResults.map((l) => _medicalCard(
            title: l.type,
            subtitle: '${l.labName} · ${_formatDateShort(l.date)}',
            content: _infoBit(Icons.analytics, 'النتيجة', l.result, highlight: true),
            details: l.notes,
          )),
        ],
        if (modules.contains('imaging_results') && _imagingResults.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('تقارير الأشعة والتصوير', Colors.indigo),
          ..._imagingResults.map((i) => _medicalCard(
            title: i.type,
            subtitle: 'طبيب الأشعة: ${i.radiologistName}',
            content: _infoBit(Icons.description, 'التقرير الأساسي', i.result),
          )),
        ],
        if (modules.contains('measurements') && _biometrics.isNotEmpty) ...[
          const SizedBox(height: 20),
          _tabHeader('آخر المؤشرات الحيوية', Colors.pink),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: _biometrics.map((b) => _biometricSmall(b)).toList(),
          ),
        ],
        _buildEmptyCheck([_labResults, _imagingResults, _biometrics]),
      ],
    );
  }

  Widget _buildAIInsightsTab(List<String> modules) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (modules.contains('ai_insights') && _insights.isNotEmpty) ...[
          _tabHeader('تحليل الذكاء الاصطناعي السريري', AppTheme.azureBlue),
          ..._insights.map((i) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.azureBlue.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppTheme.azureBlue, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(i.summary, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  ],
                ),
                const SizedBox(height: 12),
                Text(i.recommendation, style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF455A64))),
              ],
            ),
          )),
        ],
        _buildEmptyCheck([_insights]),
      ],
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _tabHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(width: 4, height: 20, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
        ],
      ),
    );
  }

  Widget _medicalCard({required String title, required String subtitle, Widget? content, List<Widget>? tags, String? details}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              if (tags != null) Wrap(spacing: 4, children: tags),
            ],
          ),
          if (content != null) ...[const SizedBox(height: 16), content],
          if (details != null && details.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(details, style: TextStyle(color: Colors.grey.shade700, fontSize: 12, height: 1.5)),
          ],
        ],
      ),
    );
  }

  Widget _infoBit(IconData icon, String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey.shade400),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
          ],
        ),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: highlight ? AppTheme.azureBlue : Colors.black87)),
      ],
    );
  }

  Widget _biometricSmall(BiometricReadingModel b) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(b.type, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(b.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.azureBlue)),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEmptyCheck(List<List> data) {
    if (data.every((l) => l.isEmpty)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.folder_off_outlined, size: 50, color: Colors.grey.shade200),
            const SizedBox(height: 12),
            const Text('لا توجد سجلات متاحة في هذا القسم', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Color _getSeverityColor(String severity) {
    if (severity.contains('عالية') || severity.contains('High')) return Colors.red;
    if (severity.contains('متوسطة') || severity.contains('Medium')) return Colors.orange;
    return Colors.blue;
  }

  String _formatDateShort(DateTime date) => '${date.year}/${date.month}/${date.day}';

  void _showEndConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إنهاء المراجعة؟'),
        content: const Text('هل أنت متأكد من رغبتك في إغلاق هذه الجلسة؟ ستحتاج لإعادة مسح الرمز للدخول مرة أخرى.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.softCrimson, foregroundColor: Colors.white),
            onPressed: () {
              _countdownTimer?.cancel();
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('إنهاء'),
          ),
        ],
      ),
    );
  }
}
