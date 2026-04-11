import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../models/shared_session_model.dart';
import '../../../../core/widgets/main_app_bar.dart';

class ShareDataScreen extends StatefulWidget {
  const ShareDataScreen({super.key});

  @override
  State<ShareDataScreen> createState() => _ShareDataScreenState();
}

class _ShareDataScreenState extends State<ShareDataScreen> {
  ShareType _selectedShareType = ShareType.consultation;
  bool _isGenerating = false;
  String? _generatedLink;

  // ---- تعريف الوحدات المتاحة لكل نوع مشاركة ----
  // وحدات الاستشارة السريعة (محدودة)
  static const _consultationModules = [
    'biometric_readings',
    'ai_insights',
    'medications',
    'allergies',
  ];

  // وحدات الملف الشامل (كاملة)
  static const _profileModules = [
    'biometric_readings',
    'ai_insights',
    'medications',
    'allergies',
    'lab_results',
    'vaccinations',
    'surgeries',
  ];

  // حالة التحديد الحالية
  late Map<String, bool> _selectedModules;

  @override
  void initState() {
    super.initState();
    _resetModulesForType(_selectedShareType);
  }

  /// يُعيد تعيين الوحدات المحددة بناءً على نوع المشاركة
  void _resetModulesForType(ShareType type) {
    if (type == ShareType.consultation) {
      // في الاستشارة السريعة: القياسات والذكاء الاصطناعي مفعّلان افتراضياً
      _selectedModules = {
        for (var m in _consultationModules)
          m: (m == 'biometric_readings' || m == 'ai_insights'),
      };
    } else {
      // في الملف الشامل: كل الوحدات مفعّلة
      _selectedModules = {
        for (var m in _profileModules) m: true,
      };
    }
  }

  List<String> get _availableModules =>
      _selectedShareType == ShareType.consultation
          ? _consultationModules
          : _profileModules;

  String _moduleLabel(String key) {
    switch (key) {
      case 'biometric_readings': return 'القياسات الحيوية الأخيرة';
      case 'ai_insights':        return 'تحليلات الذكاء الاصطناعي';
      case 'medications':        return 'قائمة الأدوية الحالية';
      case 'allergies':          return 'سجل الحساسية';
      case 'lab_results':        return 'الفحوصات العيادية والمخبرية';
      case 'vaccinations':       return 'سجل التطعيمات واللقاحات';
      case 'surgeries':          return 'التاريخ الجراحي';
      default:                   return key;
    }
  }

  IconData _moduleIcon(String key) {
    switch (key) {
      case 'biometric_readings': return Icons.monitor_heart;
      case 'ai_insights':        return Icons.insights;
      case 'medications':        return Icons.medication;
      case 'allergies':          return Icons.warning_amber;
      case 'lab_results':        return Icons.biotech;
      case 'vaccinations':       return Icons.vaccines;
      case 'surgeries':          return Icons.local_hospital;
      default:                   return Icons.check_circle;
    }
  }

  Future<void> _generateLink() async {
    // Per Ironclad Rule: Patient == User. ID comes from AuthProvider.
    final patientId = context.read<AuthProvider>().currentUser?.id;
    if (patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('خطأ: يجب تسجيل الدخول أولاً'),
            backgroundColor: Colors.red),
      );
      return;
    }

    final selectedList = _selectedModules.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('يرجى تحديد وحدة بيانات واحدة على الأقل'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isGenerating = true);

    // Duration: consultation=12h, profile=72h
    final duration = _selectedShareType == ShareType.consultation
        ? const Duration(hours: 12)
        : const Duration(hours: 72);
    final expiresAt = DateTime.now().add(duration);

    final session = await SharingService().createSharingSession(
      patientId: patientId,
      selectedModules: selectedList,
      expiresAt: expiresAt,
      shareType: _selectedShareType,
    );

    if (mounted) {
      setState(() {
        _generatedLink = session != null
            ? 'https://hcai.app/share?token=${session.token}'
            : null;
        _isGenerating = false;
      });
      if (session == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('فشل إنشاء الرابط. حاول مرة أخرى.'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _copyToClipboard() {
    if (_generatedLink != null) {
      Clipboard.setData(ClipboardData(text: _generatedLink!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ تم نسخ الرابط إلى الحافظة')),
      );
    }
  }

  void _startOver() {
    setState(() {
      _generatedLink = null;
      _resetModulesForType(_selectedShareType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'مشاركة البيانات الطبية'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── نوع المشاركة ───────────────────────────────────────
            _buildSectionHeader('نوع المشاركة', Icons.share),
            const SizedBox(height: 8),
            _buildShareTypeSelector(),
            const SizedBox(height: 4),
            // تلميح حول مدة الصلاحية
            _buildValidityBadge(),
            const SizedBox(height: 24),

            // ─── الوحدات المتاحة ────────────────────────────────────
            if (_generatedLink == null) ...[
              _buildSectionHeader('اختر البيانات المراد مشاركتها', Icons.tune),
              const SizedBox(height: 8),
              ..._availableModules.map(_buildModuleCheckbox),
              const SizedBox(height: 32),
              _buildGenerateButton(),
            ] else ...[
              _buildSuccessSection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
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

  Widget _buildShareTypeSelector() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: RadioListTile<ShareType>(
              title: const Text('استشارة سريعة', style: TextStyle(fontSize: 14)),
              subtitle: const Text('12 ساعة', style: TextStyle(fontSize: 12, color: Colors.grey)),
              value: ShareType.consultation,
              groupValue: _selectedShareType,
              onChanged: (val) {
                setState(() {
                  _selectedShareType = val!;
                  _generatedLink = null;
                  _resetModulesForType(val);
                });
              },
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
          Container(width: 1, height: 60, color: Colors.grey.shade200),
          Expanded(
            child: RadioListTile<ShareType>(
              title: const Text('الملف الشامل', style: TextStyle(fontSize: 14)),
              subtitle: const Text('72 ساعة', style: TextStyle(fontSize: 12, color: Colors.grey)),
              value: ShareType.profile,
              groupValue: _selectedShareType,
              onChanged: (val) {
                setState(() {
                  _selectedShareType = val!;
                  _generatedLink = null;
                  _resetModulesForType(val);
                });
              },
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidityBadge() {
    final isConsultation = _selectedShareType == ShareType.consultation;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: (isConsultation ? Colors.orange : AppTheme.azureBlue).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isConsultation ? Colors.orange : AppTheme.azureBlue).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isConsultation ? Icons.timer : Icons.security,
            size: 16,
            color: isConsultation ? Colors.orange : AppTheme.azureBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isConsultation
                  ? 'الاستشارة السريعة صالحة 12 ساعة فقط — مناسبة لعرض سريع على الطبيب'
                  : 'الملف الشامل صالح 72 ساعة — يشمل كامل التاريخ الطبي',
              style: TextStyle(
                fontSize: 12,
                color: isConsultation ? Colors.orange.shade800 : AppTheme.azureBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCheckbox(String moduleKey) {
    return CheckboxListTile(
      title: Text(_moduleLabel(moduleKey)),
      secondary: Icon(_moduleIcon(moduleKey), color: AppTheme.azureBlue),
      value: _selectedModules[moduleKey] ?? false,
      activeColor: AppTheme.azureBlue,
      onChanged: (val) => setState(() => _selectedModules[moduleKey] = val!),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: _isGenerating
          ? const Center(child: CircularProgressIndicator())
          : ElevatedButton.icon(
              onPressed: _generateLink,
              icon: const Icon(Icons.link),
              label: const Text('إنشاء رابط آمن', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
    );
  }

  Widget _buildSuccessSection() {
    return Center(
      child: Column(
        children: [
          // بطاقة النجاح
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تم إنشاء الرابط بنجاح!',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      Text(
                        _selectedShareType == ShareType.consultation
                            ? 'صالح لمدة 12 ساعة (استشارة سريعة)'
                            : 'صالح لمدة 72 ساعة (ملف شامل)',
                        style: TextStyle(fontSize: 12, color: Colors.green.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // رمز QR
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: QrImageView(
              data: _generatedLink!,
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'يمكن للطبيب مسح هذا الرمز للوصول',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          // أزرار العمل
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _copyToClipboard,
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('نسخ الرابط'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _startOver,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('رابط جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.azureBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
