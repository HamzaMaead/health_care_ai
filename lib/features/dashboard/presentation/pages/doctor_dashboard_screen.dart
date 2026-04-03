import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/chat_provider.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'لوحة تحكم الطبيب',
        hasNotification: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDoctorProfileHeader(context),
            const SizedBox(height: 24),
            // ── Chat Inbox Button with unread badge ─────────────────────────────
            Consumer<ChatProvider>(
              builder: (context, chatProvider, _) {
                final unread = chatProvider.totalUnread;
                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emeraldGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => context.push('/doctor_inbox'),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.chat_bubble_outline),
                      if (unread > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              unread > 9 ? '9+' : '$unread',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: Text(
                    unread > 0
                        ? 'محادثات المرضى ($unread جديدة)'
                        : 'محادثات المرضى',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildQrScannerArea(context),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.subtitleColor.withValues(alpha: 0.1),
                foregroundColor: AppTheme.subtitleColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
              onPressed: () {
                _showLinkEntryDialog(context);
              },
              icon: const Icon(Icons.link),
              label: const Text('إدخال الرابط',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorProfileHeader(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final name = user?.name ?? 'دكتور';
    final specialization = user?.specialization ?? 'ممارس عام';

    return MedicalCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push('/doctor_settings_menu'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppTheme.emeraldGreen.withOpacity(0.1),
                child: const Icon(Icons.medical_services,
                    size: 40, color: AppTheme.emeraldGreen),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 22, color: AppTheme.emeraldGreen),
                    ),
                    Text(
                      specialization,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.emeraldGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle,
                        color: AppTheme.emeraldGreen, size: 16),
                    SizedBox(width: 4),
                    Text('متصل',
                        style: TextStyle(
                            color: AppTheme.emeraldGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQrScannerArea(BuildContext context) {
    return MedicalCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(
            'مسح رمز المريض (QR)',
            style: Theme.of(context)
                .textTheme
                .displayLarge
                ?.copyWith(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'قم بمسح رمز الاستجابة السريعة من هاتف المريض للوصول الآمن واللحظي لسجله الصحي.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () {
              // Open the mock camera scanner
              context.push('/doctor_scanner');
            },
            child: Container(
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                    color: AppTheme.azureBlue,
                    width: 2,
                    style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey.shade50,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.qr_code_scanner,
                      size: 100, color: AppTheme.azureBlue),
                  Positioned(
                    bottom: 24,
                    child: Text(
                      'اضغط هنا لمحاكاة المسح',
                      style: TextStyle(
                          color: AppTheme.azureBlue.withOpacity(0.5),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLinkEntryDialog(BuildContext context) {
    final TextEditingController linkController = TextEditingController();
    bool isLoading = false;
    String? errorMessage;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('إدخال الرابط'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      'قم بإدخال رابط مشاركة السجل أو الاستشارة للوصول للبيانات.',
                      style: TextStyle(fontSize: 14)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: linkController,
                    keyboardType: TextInputType.url,
                    textDirection: TextDirection.ltr,
                    enabled: !isLoading,
                    decoration: InputDecoration(
                      hintText: 'https://...',
                      errorText: errorMessage,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppTheme.azureBlue),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                if (!isLoading)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إلغاء',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white),
                  onPressed: isLoading
                      ? null
                      : () async {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });

                          final urlText = linkController.text.trim();
                          if (urlText.isEmpty) {
                            setState(() {
                              errorMessage = 'يرجى إدخال الرابط';
                              isLoading = false;
                            });
                            return;
                          }

                          final uri = Uri.tryParse(urlText);
                          if (uri == null ||
                              !uri.hasScheme ||
                              !uri.hasAuthority) {
                            setState(() {
                              errorMessage = 'صيغة الرابط غير صحيحة';
                              isLoading = false;
                            });
                            return;
                          }

                          try {
                            // Reachability check
                            final response = await http
                                .head(uri)
                                .timeout(const Duration(seconds: 5));
                            // We consider highly valid responses (200s, 300s). Some servers reject HEAD, so a GET fallback can be used if needed.
                            // For this implementation, catching the exception is the main check.
                            if (response.statusCode >= 400 &&
                                response.statusCode != 405) {
                              setState(() {
                                errorMessage = 'الرابط غير متاح حالياً';
                                isLoading = false;
                              });
                              return;
                            }

                            // Type Detection
                            if (urlText
                                .toLowerCase()
                                .contains('consultation')) {
                              if (context.mounted) {
                                Navigator.pop(context);
                                context.push('/consultation_details');
                              }
                            } else {
                              // Default to medical records
                              if (context.mounted) {
                                Navigator.pop(context);
                                context.push('/patient_record_view');
                              }
                            }
                          } catch (e) {
                            setState(() {
                              errorMessage = 'تعذر الاتصال بالرابط';
                              isLoading = false;
                            });
                          }
                        },
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('تحقق'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
