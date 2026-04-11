import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  bool _isLoading = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    // Auto-send verification email when entering this screen
    _sendInitialVerification();
  }

  Future<void> _sendInitialVerification() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.sendEmailVerification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحقق من الهاتف'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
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
            const SizedBox(height: 32),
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
                    context.go('/settings/account', extra: {'isFirstTime': true});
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
                final success = await context.read<AuthProvider>().sendEmailVerification();
                if (mounted) {
                  setState(() => _isResending = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? '✅ تم إعادة إرسال رابط التحقق.' : '❌ فشل إرسال الرابط. حاول لاحقاً.'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: _isResending 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('إعادة إرسال رابط التحقق'),
            ),
          ],
        ),
      ),
    );
  }
}
