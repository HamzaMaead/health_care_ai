import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/services/sharing_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../models/shared_session_model.dart';

/// Patient's view of all their sharing sessions — real-time from Firestore.
///
/// Shows: active, expired, and revoked sessions.
/// Patient can revoke any active session with a single tap.
class ActiveSharesScreen extends StatelessWidget {
  const ActiveSharesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patientId = context.read<AuthProvider>().currentUser?.id;

    if (patientId == null) {
      return Scaffold(
        appBar: const MainAppBar(title: 'الروابط النشطة', hasNotification: false),
        body: const Center(child: Text('يجب تسجيل الدخول أولاً')),
      );
    }

    return Scaffold(
      appBar: const MainAppBar(title: 'الروابط النشطة', hasNotification: false),
      body: StreamBuilder<List<SharedSessionModel>>(
        stream: SharingService().streamPatientSessions(patientId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('خطأ في الاتصال. تحقق من الإنترنت.',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final sessions = snapshot.data ?? [];

          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.link_off, size: 72, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text(
                    'لا توجد روابط مشاركة بعد',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ابدأ بمشاركة بياناتك من مركز المشاركة',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/share_center'),
                    icon: const Icon(Icons.share),
                    label: const Text('مركز المشاركة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _ShareSessionCard(session: sessions[index]);
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'active_shares_new_link_fab',
        backgroundColor: AppTheme.azureBlue,
        onPressed: () => context.push('/share_center'),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('رابط جديد',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ── Session Card ──────────────────────────────────────────────────────────────

class _ShareSessionCard extends StatelessWidget {
  final SharedSessionModel session;

  const _ShareSessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final isActive = !session.isInvalid;
    final isExpired = session.isExpired && !session.isRevoked;
    final isRevoked = session.isRevoked;

    Color statusColor = isActive
        ? AppTheme.emeraldGreen
        : (isExpired ? Colors.orange : AppTheme.softCrimson);

    String statusLabel = isActive
        ? 'نشط — متبقي ${session.remainingTimeLabel}'
        : (isExpired ? 'منتهية الصلاحية' : 'ملغية');

    IconData statusIcon = isActive
        ? Icons.check_circle_outline
        : (isExpired ? Icons.access_time : Icons.block);

    return Card(
      elevation: isActive ? 2 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isActive
            ? const BorderSide(color: AppTheme.emeraldGreen, width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Row ────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      session.shareType == ShareType.consultation
                          ? Icons.medical_services_outlined
                          : Icons.folder_shared_outlined,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      session.shareType == ShareType.consultation
                          ? 'استشارة سريعة'
                          : 'ملف طبي شامل',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 13, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? 'نشط' : (isExpired ? 'منتهي' : 'ملغى'),
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Status Detail ─────────────────────────────────────────────
            Row(
              children: [
                Icon(statusIcon, size: 14, color: statusColor),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: TextStyle(
                      fontSize: 13,
                      color: statusColor,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Timestamps ─────────────────────────────────────────────────
            _infoRow(
                'تاريخ الإنشاء:', _formatDate(session.createdAt)),
            const SizedBox(height: 4),
            _infoRow(
                'ينتهي في:', _formatDate(session.expiresAt)),
            if (isRevoked && session.revokedAt != null) ...[
              const SizedBox(height: 4),
              _infoRow('تاريخ الإلغاء:',
                  _formatDate(session.revokedAt!),
                  color: AppTheme.softCrimson),
            ],
            const SizedBox(height: 12),

            // ── Permitted Modules Chips ────────────────────────────────────
            Text(
              'البيانات المشاركة (${session.selectedModules.length} قسم):',
              style:
                  const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: session.selectedModules.map((module) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    shareModuleLabels[module] ?? module,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black87),
                  ),
                );
              }).toList(),
            ),

            // ── Actions (active only) ──────────────────────────────────────
            if (isActive) ...[
              const SizedBox(height: 16),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _viewAsDoctor(context),
                    icon: const Icon(Icons.remove_red_eye, size: 16),
                    label: const Text('معاينة'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          AppTheme.softCrimson.withValues(alpha: 0.1),
                      foregroundColor: AppTheme.softCrimson,
                      elevation: 0,
                    ),
                    onPressed: () => _confirmRevoke(context),
                    icon: const Icon(Icons.block, size: 16),
                    label: const Text('إلغاء الصلاحية'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _viewAsDoctor(BuildContext context) {
    context.push('/share/${session.token}');
  }

  void _confirmRevoke(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: AppTheme.softCrimson),
            SizedBox(width: 8),
            Text('إلغاء الصلاحية',
                style: TextStyle(color: AppTheme.softCrimson)),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من إلغاء هذا الرابط؟\n\n'
          'لن يتمكن أي شخص من الوصول لبياناتك عبر هذا الرابط بعد الآن، '
          'حتى لو كانت المدة لم تنته بعد.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('تراجع', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softCrimson,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await SharingService().revokeSession(session.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✓ تم إلغاء صلاحية الرابط'),
                      backgroundColor: AppTheme.emeraldGreen,
                    ),
                  );
                }
              } catch (e) {
                AppLogger.error('Failed to revoke session', e, StackTrace.current);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('فشل الإلغاء. حاول مرة أخرى.'),
                      backgroundColor: AppTheme.softCrimson,
                    ),
                  );
                }
              }
            },
            child: const Text('إلغاء الرابط'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? color}) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(width: 6),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: color ?? Colors.black87)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
