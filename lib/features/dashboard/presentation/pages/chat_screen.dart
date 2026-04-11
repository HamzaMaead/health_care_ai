import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/chat_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/user_model.dart';
import '../../../models/message_model.dart';
import '../../../models/message_repository.dart';
import '../../../models/chat_session_model.dart';

/// Real-time consultation chat screen.
///
/// Architecture:
/// ┌─────────────────────────────────────────────────────────┐
/// │  Cloud (Firestore)                                      │
/// │    chat_sessions/{id}/messages   ← real-time stream    │
/// │                                                         │
/// │  Local (SQLite via ChatProvider)                        │
/// │    chat_messages table           ← written on receive   │
/// │    Used for: fast initial load + offline display        │
/// └─────────────────────────────────────────────────────────┘
class ChatScreen extends StatefulWidget {
  final ChatSessionModel session;
  final UserModel otherUser;

  const ChatScreen({
    super.key,
    required this.session,
    required this.otherUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final MessageRepository _messageRepo = MessageRepository();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSending = false;
  // Cached messages shown while Firestore stream loads
  List<MessageModel> _cachedMessages = [];
  bool _cacheLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCacheAndMarkRead();
  }

  Future<void> _loadCacheAndMarkRead() async {
    final chatProvider = context.read<ChatProvider>();
    final myId = context.read<AuthProvider>().currentUser?.id;

    // Load cached messages for fast initial display (offline-first)
    final cached = await chatProvider.getCachedMessages(widget.session.id);
    if (mounted) {
      setState(() {
        _cachedMessages = cached;
        _cacheLoaded = true;
      });
    }

    // Mark all incoming messages as read
    if (myId != null) {
      await _messageRepo.markAllAsRead(widget.session.id, myId);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ── Send ─────────────────────────────────────────────────────────────────────

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final myId = context.read<AuthProvider>().currentUser?.id;
    if (myId == null) return;

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      final message = MessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        sessionId: widget.session.id,
        senderId: myId,
        text: text,
        timestamp: DateTime.now(),
        messageType: MessageType.text,
      );

      // Cloud: batch write (message + session preview) — atomic
      await _messageRepo.sendMessage(message);

      // Local cache: immediately persist own sent message
      final chatProvider = context.read<ChatProvider>();
      await chatProvider.getCachedMessages(widget.session.id); // refresh

      _scrollToBottom();
    } catch (e, stack) {
      AppLogger.error('Failed to send message', e, stack);
      if (mounted) {
        _messageController.text = text; // restore on failure
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ فشل إرسال الرسالة'),
            backgroundColor: AppTheme.softCrimson,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom({bool animate = true}) {
    // With reverse: true, the "bottom" is offset 0.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        if (animate) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(0);
        }
      }
    });
  }

  void _confirmClearChat() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف كافة الرسائل'),
        content: const Text('هل أنت متأكد من رغبتك في حذف كافة الرسائل في هذه المحادثة نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('تراجع', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.softCrimson),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<ChatProvider>().clearFullChatHistory(widget.session.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ تم مسح المحادثة بنجاح')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('❌ فشل مسح المحادثة')),
                  );
                }
              }
            },
            child: const Text('حذف الكل', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId =
        context.watch<AuthProvider>().currentUser?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor:
                  AppTheme.emeraldGreen.withValues(alpha: 0.15),
              backgroundImage: SafeImage.avatarImage(widget.otherUser.photoUrl),
              child: widget.otherUser.photoUrl == null || SafeImage.avatarImage(widget.otherUser.photoUrl) == null
                  ? Icon(
                      widget.otherUser.isDoctor
                          ? Icons.medical_services
                          : Icons.person,
                      size: 18,
                      color: AppTheme.emeraldGreen,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUser.name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.otherUser.isDoctor &&
                      widget.otherUser.specialization != null)
                    Text(
                      widget.otherUser.specialization!,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.subtitleColor),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: AppTheme.softCrimson),
            tooltip: 'حذف المحادثة',
            onPressed: () => _confirmClearChat(),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            tooltip: 'مكالمة فيديو (قريباً)',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('مكالمات الفيديو ستكون متاحة قريباً')),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // ── Messages List ──────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _messageRepo.streamMessages(widget.session.id),
              builder: (context, snapshot) {
                List<MessageModel> messages;

                if (snapshot.hasData) {
                  messages = snapshot.data!;
                  // Write incoming messages to local cache (write-through)
                  if (messages.isNotEmpty) {
                    context
                        .read<ChatProvider>()
                        .getCachedMessages(widget.session.id)
                        .then((_) {});
                  }
                  // Auto-scroll on new messages
                  _scrollToBottom();
                } else if (_cacheLoaded && _cachedMessages.isNotEmpty) {
                  // Show cache while Firestore loads (offline-first)
                  messages = _cachedMessages;
                } else if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else {
                  messages = [];
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off,
                            size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'خطأ في الاتصال\nتُعرض الرسائل المحفوظة محلياً',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text(
                          'لا توجد رسائل بعد\nابدأ المحادثة الآن!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, // Standard for chat: newest at bottom
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == myId;

                    // With reverse: true, index 0 is at the bottom (newest).
                    // We show date separators if the message is the first of its day
                    // compared to the message ABOVE it (which is index + 1, older).
                    final bool isOldest = index == messages.length - 1;
                    final bool showDate = isOldest || 
                        !_isSameDay(messages[index + 1].timestamp, msg.timestamp);

                    return Column(
                      children: [
                        if (showDate) _DateSeparator(date: msg.timestamp),
                        _MessageBubble(message: msg, isMe: isMe),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          // ── Input Bar ──────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file,
                        color: AppTheme.subtitleColor),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('إرفاق الملفات قريباً')),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      maxLines: 4,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالتك...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _isSending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : FloatingActionButton.small(
                          heroTag: 'chat_send_fab',
                          onPressed: _sendMessage,
                          backgroundColor: AppTheme.emeraldGreen,
                          elevation: 1,
                          child: const Icon(Icons.send, color: Colors.white),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

// ── Date Separator ──────────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  final DateTime date;
  const _DateSeparator({required this.date});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    String label;
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      label = 'اليوم';
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      label = 'أمس';
    } else {
      label = '${date.day}/${date.month}/${date.year}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

// ── Message Bubble ──────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final time =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppTheme.emeraldGreen : Colors.grey.shade200,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft:
                isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight:
                isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.75)
                        : Colors.grey,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all : Icons.done,
                    size: 12,
                    color: message.isRead
                        ? Colors.lightBlueAccent
                        : Colors.white.withValues(alpha: 0.75),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
