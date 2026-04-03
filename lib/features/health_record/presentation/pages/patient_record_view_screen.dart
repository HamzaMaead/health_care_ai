import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/utils/app_logger.dart';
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
/// │  1. isExpired  → timer reaches 0 → session auto-closed              │
/// │  2. isRevoked  → fetch fails with 'SESSION_REVOKED' → blocked       │
/// │  3. selectedModules → ONLY those data sections are visible          │
/// └─────────────────────────────────────────────────────────────────────┘
///
/// Receives via GoRouter extras:
///   • session: SharedSessionModel  — when coming from ActiveSharesScreen
///                                   (doctor has a valid session already)
///   • token: String               — when coming from QR scan (doctor scanned QR)
class PatientRecordViewScreen extends StatefulWidget {
  /// Directly passed when doctor opens via ActiveSharesScreen preview
  final SharedSessionModel? session;

  /// Token to resolve via SharingService (QR scan flow)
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

  // Resolved session (from direct pass or token lookup)
  SharedSessionModel? _session;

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
      // Guard: screen opened without any session or token (e.g. direct navigation)
      if (widget.session == null && widget.token == null) {
        setState(() {
          _error = 'لا توجد جلسة مشاركة. يرجى مسح رمز QR أو استخدام رابط صحيح.';
          _isLoading = false;
        });
        return;
      }

      Map<String, dynamic>? payload;
      SharedSessionModel? session = widget.session;

      if (session != null) {
        // Guard: validate the already-passed session
        if (session.isInvalid) {
          setState(() {
            _error = session.isRevoked
                ? 'تم إلغاء صلاحية هذه الجلسة من قِبل المريض.'
                : 'انتهت صلاحية هذه الجلسة.';
            _isLoading = false;
          });
          return;
        }

        // Fetch data using the session token
        payload = await SharingService()
            .fetchAndValidateSharedData(session.token);
        _session = session;
      } else if (widget.token != null) {
        // QR scan flow: validate token and fetch
        payload = await SharingService()
            .fetchAndValidateSharedData(widget.token!);
        _session = payload?['session'] as SharedSessionModel?;
      }

      if (payload == null || _session == null) {
        setState(() {
          _error = 'الرابط غير صالح أو انتهت صلاحيته.';
          _isLoading = false;
        });
        return;
      }

      // ── Parse data only for permitted modules ─────────────────────────────
      _parsePayload(payload);

      // ── Start countdown timer ─────────────────────────────────────────────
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
    // Each module is parsed in its own try-catch to allow partial rendering
    // instead of crashing the entire view if one model mapping fails.

    try {
      _diagnoses = (payload['diagnoses'] as List)
          .map((doc) => DiagnosisModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse diagnoses'); }

    try {
      _medications = (payload['medications'] as List)
          .map((doc) => MedicationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse medications'); }

    try {
      _allergies = (payload['allergies'] as List)
          .map((doc) => AllergyModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse allergies'); }

    try {
      _vaccinations = (payload['vaccinations'] as List)
          .map((doc) => VaccinationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse vaccinations'); }

    try {
      _labResults = (payload['lab_results'] as List)
          .map((doc) => LabResultModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse lab_results'); }

    try {
      _imagingResults = (payload['imaging_results'] as List)
          .map((doc) => ImagingResultModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse imaging_results'); }

    try {
      _surgeries = (payload['surgeries'] as List)
          .map((doc) => SurgeryModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse surgeries'); }

    try {
      _visits = (payload['visits'] as List)
          .map((doc) => VisitModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse visits'); }

    try {
      _biometrics = (payload['biometric_readings'] as List)
          .map((doc) => BiometricReadingModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse biometrics'); }

    try {
      _insights = (payload['ai_insights'] as List)
          .map((doc) => HealthInsightModel.fromJson(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) { AppLogger.warning('Failed to parse ai_insights'); }

    try {
      // For documents, we store the raw maps for now as the UI section
      // will handle the display logic
      _documents = (payload['documents'] as List)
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
        title:
            const Text('انتهت الجلسة', style: TextStyle(color: AppTheme.softCrimson)),
        content: const Text(
            'انتهت مدة صلاحية هذه الجلسة. لم يعد بإمكانك الوصول لبيانات المريض.'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white),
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
        backgroundColor: Colors.grey.shade100,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.azureBlue),
              SizedBox(height: 16),
              Text('جاري التحقق من الصلاحيات...',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('الوصول مرفوض'),
          backgroundColor: AppTheme.softCrimson,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 72, color: AppTheme.softCrimson),
                const SizedBox(height: 24),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    if (context.canPop()) context.pop();
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white),
                  child: const Text('عودة'),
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
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppTheme.azureBlue,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              const Icon(Icons.lock_clock, size: 20),
              const SizedBox(width: 8),
              Text('مدة الجلسة: $_formattedCountdown',
                  style: const TextStyle(fontSize: 15)),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  'للقراءة فقط',
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8)),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Session Info ────────────────────────────────────────────
              _buildSessionSummary(session),
              const SizedBox(height: 20),

              // ── Permitted Modules Banner ─────────────────────────────────
              _buildPermittedModulesBanner(modules),
              const SizedBox(height: 24),

              // ── Dynamic Data Sections ────────────────────────────────────
              // ONLY renders sections from selectedModules that have data

              if (modules.contains('diagnoses') && _diagnoses.isNotEmpty) ...[
                _sectionTitle('التشخيصات السابقة',
                    Icons.medical_information, Colors.blue),
                ..._diagnoses.map((d) => _dataCard(
                    d.diagnosis,
                    '${d.date.year}/${d.date.month}/${d.date.day}${d.notes.isNotEmpty ? " · ${d.notes}" : ""}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('medications') &&
                  _medications.isNotEmpty) ...[
                _sectionTitle(
                    'الأدوية الحالية', Icons.medication, Colors.orange),
                ..._medications.map((m) => _dataCard(
                    m.name,
                    'الجرعة: ${m.dosage} | ${m.frequency}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('allergies') && _allergies.isNotEmpty) ...[
                _sectionTitle('الحساسية', Icons.warning_amber, Colors.red),
                ..._allergies.map((a) =>
                    _dataCard(a.allergen, 'الشدة: ${a.severity}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('vaccinations') &&
                  _vaccinations.isNotEmpty) ...[
                _sectionTitle('التطعيمات', Icons.vaccines, Colors.green),
                ..._vaccinations.map((v) =>
                    _dataCard(v.name, '${v.date.year}/${v.date.month}/${v.date.day}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('lab_results') &&
                  _labResults.isNotEmpty) ...[
                _sectionTitle(
                    'نتائج المختبر', Icons.science, Colors.purple),
                ..._labResults.map((l) =>
                    _dataCard(l.type, 'النتيجة: ${l.result}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('imaging_results') &&
                  _imagingResults.isNotEmpty) ...[
                _sectionTitle('نتائج التصوير', Icons.image, Colors.indigo),
                ..._imagingResults.map((i) =>
                    _dataCard(i.type, 'النتيجة: ${i.result}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('surgeries') &&
                  _surgeries.isNotEmpty) ...[
                _sectionTitle('العمليات والإجراءات', Icons.healing,
                    Colors.amber),
                ..._surgeries.map((s) =>
                    _dataCard(s.procedure, 'الجراح: ${s.surgeon} · ${s.hospital}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('visits') && _visits.isNotEmpty) ...[
                _sectionTitle(
                    'الزيارات الطبية', Icons.event, Colors.teal),
                ..._visits.map((v) => _dataCard(
                    'زيارة طبية',
                    'الطبيب: ${v.doctorName} | ${v.date.year}/${v.date.month}/${v.date.day}')),
                const SizedBox(height: 16),
              ],

              if (modules.contains('measurements') &&
                  _biometrics.isNotEmpty) ...[
                _sectionTitle('القياسات الحيوية', Icons.monitor_heart,
                    Colors.pink),
                ..._biometrics.map((b) =>
                    _dataCard(b.type, b.value)),
                const SizedBox(height: 16),
              ],

              if (modules.contains('ai_insights') &&
                  _insights.isNotEmpty) ...[
                _sectionTitle('تحليلات الذكاء الاصطناعي',
                    Icons.auto_awesome, AppTheme.azureBlue),
                ..._insights.map((i) =>
                    _dataCard(i.summary, i.recommendation)),
                const SizedBox(height: 16),
              ],

              if (modules.contains('documents') && _documents.isNotEmpty) ...[
                _sectionTitle('المرفقات الطبية', Icons.folder, Colors.brown),
                ..._documents.map((doc) => _dataCard(
                    doc['fileName'] ?? 'ملف طبي',
                    'النوع: ${doc['fileType'] ?? 'غير معروف'}')),
                const SizedBox(height: 16),
              ],

              // ── No data message ──────────────────────────────────────────
              if (_diagnoses.isEmpty &&
                  _medications.isEmpty &&
                  _allergies.isEmpty &&
                  _vaccinations.isEmpty &&
                  _labResults.isEmpty &&
                  _imagingResults.isEmpty &&
                  _surgeries.isEmpty &&
                  _visits.isEmpty &&
                  _biometrics.isEmpty &&
                  _insights.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.folder_open,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text(
                          'لا توجد بيانات متاحة للأقسام المشاركة',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.softCrimson,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showEndConfirmation(context),
                child: const Text('إنهاء الجلسة',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── Session Summary Card ──────────────────────────────────────────────────────

  Widget _buildSessionSummary(SharedSessionModel session) {
    return MedicalCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.grey.shade200,
            child: const Icon(Icons.person, size: 36, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ملف مريض مشارك',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.verified_user,
                        color: AppTheme.emeraldGreen, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'الموافقة سارية · ينتهي: ${_formatDate(session.expiresAt)}',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.emeraldGreen),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_user,
              color: AppTheme.emeraldGreen, size: 28),
        ],
      ),
    );
  }

  Widget _buildPermittedModulesBanner(List<String> modules) {
    return MedicalCard(
      padding: const EdgeInsets.all(14),
      color: AppTheme.azureBlue.withValues(alpha: 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shield_outlined,
                  color: AppTheme.azureBlue, size: 18),
              SizedBox(width: 6),
              Text('الأقسام الممنوح الوصول لها:',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.azureBlue)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: modules.map((m) {
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.azureBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppTheme.azureBlue.withValues(alpha: 0.3)),
                ),
                child: Text(
                  shareModuleLabels[m] ?? m,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.azureBlue),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1C2B39)),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(subtitle,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  void _showEndConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إنهاء الجلسة'),
        content: const Text(
            'هل أنت متأكد من إنهاء جلسة عرض بيانات المريض؟\n'
            'ستحتاج لمسح رمز جديد للوصول مجدداً.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softCrimson,
                foregroundColor: Colors.white),
            onPressed: () {
              _countdownTimer?.cancel();
              Navigator.pop(context);
              if (context.canPop()) context.pop();
            },
            child: const Text('إنهاء الجلسة'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
