import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../models/shared_session_model.dart';

/// ── STEP 3 OF 3: Share Generation Screen ─────────────────────────────────────
///
/// Receives from router extras:
///   • selectedModules: List<String>   — what the patient permitted
///   • expiresAt: DateTime             — exact moment access ends
///
/// Calls SharingService.createSharingSession() → gets a SharedSessionModel back.
/// Encodes the token into a QR code.
/// Saves to Firestore `shared_sessions/{id}`.
class ShareGenerationScreen extends StatefulWidget {
  final List<String> selectedModules;
  final DateTime expiresAt;

  const ShareGenerationScreen({
    super.key,
    required this.selectedModules,
    required this.expiresAt,
  });

  @override
  State<ShareGenerationScreen> createState() => _ShareGenerationScreenState();
}

class _ShareGenerationScreenState extends State<ShareGenerationScreen> {
  bool _isGenerating = true;
  String? _error;
  SharedSessionModel? _session;

  // Derived from session
  String get _shareUrl =>
      'https://hcai.app/share?token=${_session?.token ?? ''}';

  // Masked URL for display (first 8 chars of token + ...)
  String get _maskedUrl {
    final token = _session?.token ?? '';
    if (token.length < 8) return _shareUrl;
    return 'https://hcai.app/share?token=${token.substring(0, 8)}...';
  }

  @override
  void initState() {
    super.initState();
    _generateShare();
  }

  Future<void> _generateShare() async {
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      final patientId = auth.currentUser?.id;
      
      // CRITICAL: Use the Profile ID if available, as health records are tied to profiles.
      // This ensures we resolve the correct clinical data.
      final profileId = context.read<ProfileProvider>().currentProfile?.id ?? patientId;

      if (patientId == null) {
        setState(() => _error = 'يجب تسجيل الدخول أولاً');
        return;
      }

      final session = await SharingService().createSharingSession(
        patientId: profileId ?? '',
        selectedModules: widget.selectedModules,
        expiresAt: widget.expiresAt.toUtc(), // ALWAYS STORE AS UTC
        shareType: widget.expiresAt.difference(DateTime.now()).inHours <= 12
            ? ShareType.consultation
            : ShareType.profile,
      );

      if (session == null) {
        setState(() => _error = 'فشل إنشاء رابط المشاركة. حاول مرة أخرى.');
      } else {
        setState(() => _session = session);
        AppLogger.info('Share link generated. Session: ${session.id}');
      }
    } catch (e, stack) {
      AppLogger.error('ShareGenerationScreen error', e, stack);
      setState(() => _error = 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _shareUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ الرابط بنجاح ✓'),
        backgroundColor: AppTheme.emeraldGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'رابط المشاركة',
        hasNotification: false,
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isGenerating) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.azureBlue),
            SizedBox(height: 16),
            Text(
              'جاري تأمين وتشفير رابط المشاركة...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.softCrimson, size: 64),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.softCrimson)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _generateShare,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    final session = _session!;
    final modules = session.selectedModules;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Success Header ──────────────────────────────────────────────────
          const Icon(Icons.check_circle, color: AppTheme.emeraldGreen, size: 80),
          const SizedBox(height: 16),
          Text(
            'تم إنشاء الرابط بنجاح',
            style: Theme.of(context)
                .textTheme
                .displayLarge
                ?.copyWith(fontSize: 22, color: AppTheme.emeraldGreen),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'شارك هذا الرابط أو الرمز مع طبيبك. سينتهي تلقائياً في '
            '${_formatDate(session.expiresAt)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),

          // ── QR Code (encodes the full URL) ──────────────────────────────────
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: _shareUrl,
                    version: QrVersions.auto,
                    size: 200.0,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'امسح الرمز للوصول السريع',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Permitted Sections Chips ────────────────────────────────────────
          MedicalCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppTheme.azureBlue, size: 20),
                    SizedBox(width: 8),
                    Text('البيانات المسموح بمشاركتها:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: modules.map((module) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.azureBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppTheme.azureBlue.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check,
                              size: 12, color: AppTheme.azureBlue),
                          const SizedBox(width: 4),
                          Text(
                            shareModuleLabels[module] ?? module,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.azureBlue),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── URL Box ─────────────────────────────────────────────────────────
          MedicalCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('رابط المشاركة الآمن:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _maskedUrl,
                          style: const TextStyle(
                              color: AppTheme.azureBlue, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, color: Colors.grey),
                        onPressed: _copyToClipboard,
                        tooltip: 'نسخ الرابط',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock, size: 14, color: Colors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'الرابط للقراءة فقط ويتوقف تلقائياً في '
                        '${session.remainingTimeLabel}.',
                        style: const TextStyle(
                            fontSize: 11, color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── Action Buttons ──────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: AppTheme.azureBlue,
                    side: const BorderSide(color: AppTheme.azureBlue),
                  ),
                  onPressed: _copyToClipboard,
                  icon: const Icon(Icons.copy),
                  label: const Text('نسخ',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => context.push('/active_shares'),
                  icon: const Icon(Icons.history),
                  label: const Text('الروابط النشطة',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('العودة للرئيسية',
                style: TextStyle(color: Colors.grey)),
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
