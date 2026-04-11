import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/app_logger.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isLoading = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    // Auto-send verification email when entering this screen
    _sendInitialVerification();
  }

  Future<void> _sendInitialVerification() async {
    try {
      final authProvider = context.read<AuthProvider>();
      
      // Check if already verified first
      if (await authProvider.isEmailVerified()) {
        AppLogger.info('Email already verified, proceeding to registration completion.');
        await authProvider.completeRegistration();
        if (mounted) context.go('/2fa');
        return;
      }

      final success = await authProvider.sendEmailVerification();
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إرسال رابط التحقق إلى بريدك الإلكتروني.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String message = 'فشل إرسال الرابط.';
        if (e.code == 'too-many-requests') {
          message = 'تم طلب رسائل كثيرة. يرجى الانتظار قليلاً قبل المحاولة مرة أخرى.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحقق من البريد الإلكتروني'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.mark_email_read_outlined, size: 80, color: AppTheme.azureBlue),
                      const SizedBox(height: 24),
                      Text(
                        'التحقق من الحساب',
                        style: Theme.of(context).textTheme.displayLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لقد أرسلنا رابط التحقق إلى بريدك الإلكتروني المسجل. يرجى الضغط على الرابط في الرسالة ثم الضغط على زر "تأكيد" للمتابعة.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      const Icon(Icons.email_outlined, size: 40, color: Colors.grey),
                      const Spacer(), // Use Spacer to push buttons down if room exists
                      ElevatedButton(
                        onPressed: _isLoading ? null : () async {
                          setState(() => _isLoading = true);
                          try {
                            final authProvider = context.read<AuthProvider>();
                            
                            // Step 1: Check if email is verified in Firebase
                            final isVerified = await authProvider.isEmailVerified();
                            
                            if (!isVerified) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('⚠️ لم يتم التحقق من البريد بعد. يرجى الضغط على الرابط في الرسالة المرسلة إليك.'),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                              }
                              return;
                            }

                            // Step 2: Finally Save the User document to Firestore
                            await authProvider.completeRegistration();
                            if (mounted) {
                              // Continue as it was before: go to 2FA screen
                              context.go('/2fa');
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('حدث خطأ أثناء إكمال التسجيل: $e')),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('تأكيد التحقق والمتابعة'),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _isResending ? null : () async {
                          setState(() => _isResending = true);
                          try {
                            final success = await context.read<AuthProvider>().sendEmailVerification();
                            if (mounted) {
                              setState(() => _isResending = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(success ? '✅ تم إعادة إرسال رابط التحقق.' : 'ℹ️ البريد موثق بالفعل أو فشل الإرسال.'),
                                  backgroundColor: success ? Colors.green : Colors.orange,
                                ),
                              );
                            }
                          } on FirebaseAuthException catch (e) {
                            if (mounted) {
                              setState(() => _isResending = false);
                              String message = '❌ فشل إرسال الرابط.';
                              if (e.code == 'too-many-requests') {
                                message = '⚠️ تم طلب رسائل كثيرة. يرجى المحاولة لاحقاً.';
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(message), backgroundColor: Colors.red),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              setState(() => _isResending = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('❌ حدث خطأ غير متوقع.'), backgroundColor: Colors.red),
                              );
                            }
                          }
                        },
                        child: _isResending 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('إعادة إرسال رابط التحقق'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
