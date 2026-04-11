import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';

class TwoStepVerificationScreen extends StatefulWidget {
  const TwoStepVerificationScreen({super.key});

  @override
  State<TwoStepVerificationScreen> createState() => _TwoStepVerificationScreenState();
}

class _TwoStepVerificationScreenState extends State<TwoStepVerificationScreen> {
  bool _isTfaEnabled = false;
  String? _selectedMethod = 'sms';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التحقق بخطوتين'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.security, size: 80, color: AppTheme.azureBlue),
            const SizedBox(height: 24),
            Text(
              'إعداد التحقق بخطوتين',
              style: Theme.of(context).textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'أضف طبقة حماية إضافية لحسابك لحماية بياناتك الصحية.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SwitchListTile(
              title: const Text('تفعيل التحقق بخطوتين', style: TextStyle(fontWeight: FontWeight.bold)),
              value: _isTfaEnabled,
              activeColor: AppTheme.azureBlue,
              onChanged: _isLoading ? null : (val) {
                setState(() {
                  _isTfaEnabled = val;
                });
              },
            ),
            if (_isTfaEnabled) ...[
              const Divider(),
              const SizedBox(height: 16),
              Text('اختر طريقة التحقق:', style: Theme.of(context).textTheme.bodyLarge),
              RadioListTile<String>(
                title: const Text('رسالة نصية (SMS)'),
                value: 'sms',
                groupValue: _selectedMethod,
                activeColor: AppTheme.azureBlue,
                onChanged: _isLoading ? null : (val) => setState(() => _selectedMethod = val),
              ),
              RadioListTile<String>(
                title: const Text('تطبيق المصادقة (Authenticator App)'),
                value: 'app',
                groupValue: _selectedMethod,
                activeColor: AppTheme.azureBlue,
                onChanged: _isLoading ? null : (val) => setState(() => _selectedMethod = val),
              ),
              RadioListTile<String>(
                title: const Text('البريد الإلكتروني'),
                value: 'email',
                groupValue: _selectedMethod,
                activeColor: AppTheme.azureBlue,
                onChanged: _isLoading ? null : (val) => setState(() => _selectedMethod = val),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : () {
                final authProvider = context.read<AuthProvider>();
                final pendingUser = authProvider.pendingUser;
                if (pendingUser != null) {
                  // Update pending user state with 2FA status locally
                  final updatedUser = pendingUser.copyWith(is2FAEnabled: _isTfaEnabled);
                  authProvider.setPendingUser(updatedUser);
                }
                context.push('/create_pin');
              },
              child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('تفعيل ومتابعة'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isLoading ? null : () => context.push('/create_pin'),
              child: const Text('تخطي', style: TextStyle(color: AppTheme.subtitleColor)),
            ),
          ],
        ),
      ),
    );
  }
}
