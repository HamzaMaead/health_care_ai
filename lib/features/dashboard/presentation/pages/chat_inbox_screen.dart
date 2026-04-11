import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/chat_provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/chat_session_model.dart';
import '../../../models/user_model.dart';

/// Patient's chat inbox — shows all consultation sessions ordered by recency.
///
/// Data comes from [ChatProvider.sessions] which streams from Firestore
/// `chat_sessions` where patientId == currentUser.id.
///
/// Tapping a session navigates to [ChatScreen] with the session + doctor model.
class ChatInboxScreen extends StatelessWidget {
  const ChatInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final myId = context.read<AuthProvider>().currentUser?.id ?? '';

    return Scaffold(
      appBar: const MainAppBar(title: 'استشاراتي'),
      body: chatProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatProvider.sessions.isEmpty
              ? _EmptyInbox(
                  icon: Icons.chat_bubble_outline,
                  message: 'لا توجد محادثات بعد\nابدأ باستشارة طبيب من قائمة الأطباء',
                  actionLabel: 'ابحث عن طبيب',
                  onAction: () => context.push('/doctors'),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    // ChatProvider auto-refreshes via stream.
                    // This is just a visual affordance.
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: chatProvider.sessions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final session = chatProvider.sessions[index];
                      final otherUser = chatProvider.sessionUsers[session.id];
                      return _SessionTile(
                        session: session,
                        otherUser: otherUser,
                        myId: myId,
                        onTap: () {
                          if (otherUser == null) return;
                          context.push('/chat', extra: {
                            'session': session,
                            'otherUser': otherUser,
                          });
                        },
                      );
                    },
                  ),
                ),

      // FAB to start a new consultation
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'chat_inbox_fab_patient',
        onPressed: () => context.push('/doctors'),
        backgroundColor: AppTheme.emeraldGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('استشارة جديدة',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// Doctor's consultation inbox — shows all patient sessions for this doctor.
///
/// Uses [ChatProvider.sessions] which streams from Firestore where doctorId == currentUser.id.
class DoctorInboxScreen extends StatelessWidget {
  const DoctorInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final myId = context.read<AuthProvider>().currentUser?.id ?? '';

    return Scaffold(
      appBar: const MainAppBar(title: 'محادثات المرضى'),
      body: chatProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatProvider.sessions.isEmpty
              ? const _EmptyInbox(
                  icon: Icons.inbox_outlined,
                  message: 'لا توجد محادثات بعد\nستظهر هنا عندما يبدأ مريض بالتواصل معك',
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: chatProvider.sessions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final session = chatProvider.sessions[index];
                      final otherUser = chatProvider.sessionUsers[session.id];
                      return _SessionTile(
                        session: session,
                        otherUser: otherUser,
                        myId: myId,
                        onTap: () {
                          if (otherUser == null) return;
                          context.push('/chat', extra: {
                            'session': session,
                            'otherUser': otherUser,
                          });
                        },
                      );
                    },
                  ),
                ),
    );
  }
}

// ── Shared Widgets ──────────────────────────────────────────────────────────────

class _SessionTile extends StatelessWidget {
  final ChatSessionModel session;
  final UserModel? otherUser;
  final String myId;
  final VoidCallback onTap;

  const _SessionTile({
    required this.session,
    required this.otherUser,
    required this.myId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = otherUser?.name ?? '...';
    final subtitle = otherUser?.isDoctor == true
        ? (otherUser?.specialization ?? 'طبيب')
        : 'مريض';
    final lastMsg = session.lastMessageText ?? 'ابدأ المحادثة...';
    final isUnread = session.unreadCount > 0 &&
        session.lastMessageSenderId != myId;

    // Format last message time
    String timeStr = '';
    if (session.lastMessageAt != null) {
      final now = DateTime.now();
      final diff = now.difference(session.lastMessageAt!);
      if (diff.inDays == 0) {
        timeStr =
            '${session.lastMessageAt!.hour.toString().padLeft(2, '0')}:${session.lastMessageAt!.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays == 1) {
        timeStr = 'أمس';
      } else if (diff.inDays < 7) {
        const days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
        timeStr = days[session.lastMessageAt!.weekday % 7];
      } else {
        timeStr =
            '${session.lastMessageAt!.day}/${session.lastMessageAt!.month}';
      }
    }

    return Card(
      elevation: isUnread ? 3 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: isUnread
            ? const BorderSide(color: AppTheme.emeraldGreen, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 26,
                backgroundColor: otherUser?.isDoctor == true
                    ? AppTheme.emeraldGreen.withValues(alpha: 0.15)
                    : AppTheme.azureBlue.withValues(alpha: 0.15),
                backgroundImage: SafeImage.avatarImage(otherUser?.photoUrl),
                child: otherUser?.photoUrl == null || SafeImage.avatarImage(otherUser?.photoUrl) == null
                    ? Icon(
                        otherUser?.isDoctor == true
                            ? Icons.medical_services
                            : Icons.person,
                        color: otherUser?.isDoctor == true
                            ? AppTheme.emeraldGreen
                            : AppTheme.azureBlue,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 12),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontWeight: isUnread
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          timeStr,
                          style: TextStyle(
                            fontSize: 11,
                            color: isUnread
                                ? AppTheme.emeraldGreen
                                : Colors.grey,
                            fontWeight: isUnread
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.subtitleColor),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMsg,
                            style: TextStyle(
                              fontSize: 13,
                              color: isUnread ? Colors.black87 : Colors.grey,
                              fontWeight: isUnread
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Unread badge
                        if (isUnread && session.unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.emeraldGreen,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              session.unreadCount > 99
                                  ? '99+'
                                  : session.unreadCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyInbox({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 15),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.search),
              label: Text(actionLabel!),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.emeraldGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
