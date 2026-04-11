import 'package:flutter/material.dart';
import '../../../../core/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/biometric_service.dart';
import 'package:flutter/services.dart';

/// شاشة إعداد رمز الدخول (PIN)
/// تتيح للمستخدمين إعداد رمز مرور مكون من 4 أرقام وتفعيل الدخول السريع بالبصمة
class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

/// حالة شاشة إعداد رمز الدخول والمصادقة الحيوية (Biometrics)
class _CreatePinScreenState extends State<CreatePinScreen> {
  bool _enableBiometrics = false;
  bool _isBiometricSupported = false;
  final BiometricService _biometricService = BiometricService();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pinController.addListener(_onPinChanged);
    _confirmPinController.addListener(_onPinChanged);
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final supported = await _biometricService.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _isBiometricSupported = supported;
      });
    }
  }

  void _onPinChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  @override
  /// دالة بناء واجهة المستخدم (UI) لشاشة إعداد رمز الدخول
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعداد رمز الدخول'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.fingerprint, size: 80, color: AppTheme.azureBlue),
            const SizedBox(height: 24),
            Text(
              'رمز الدخول والبصمة',
              style: Theme.of(context).textTheme.displayLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'قم بإنشاء رمز دخول سريع مكون من 4 أرقام للوصول إلى التطبيق بسهولة.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildPinField(context, 'رمز الدخول (PIN)', _pinController),
            const SizedBox(height: 16),
            _buildPinField(context, 'تأكيد رمز الدخول', _confirmPinController),
            const SizedBox(height: 24),
            if (_isBiometricSupported)
              SwitchListTile(
                title: const Text('تفعيل الدخول السريع (بصمة الإصبع / الوجه)', style: TextStyle(fontWeight: FontWeight.bold)),
                value: _enableBiometrics,
                activeColor: AppTheme.azureBlue,
                onChanged: (val) async {
                  if (val) {
                    final bool didAuthenticate = await _biometricService.authenticate(
                      reason: 'الرجاء المصادقة لتفعيل الدخول بالبصمة',
                    );
                    if (mounted) {
                      setState(() {
                        _enableBiometrics = didAuthenticate;
                      });
                      if (didAuthenticate) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تفعيل البصمة بنجاح')),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('فشلت المصادقة بالبصمة')),
                        );
                      }
                    }
                  } else {
                    setState(() {
                      _enableBiometrics = false;
                    });
                  }
                },
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: (_pinController.text.isNotEmpty && 
                          _pinController.text.length == 4 && 
                          _pinController.text == _confirmPinController.text) 
                  ? () async {
                      final authProvider = context.read<AuthProvider>();
                      await authProvider.savePin(_pinController.text);
                      await authProvider.updateAppLockSettings(
                        enabled: true,
                        biometricEnabled: _enableBiometrics,
                      );
                      if (mounted) {
                        context.go('/settings/account', extra: {'isFirstTime': true});
                      }
                    }
                  : null,
              child: const Text('تفعيل'),
            ),
            const SizedBox(height: 12),
            TextButton(
               onPressed: () => context.go('/settings/account', extra: {'isFirstTime': true}),
              child: const Text('تخطي', style: TextStyle(color: AppTheme.subtitleColor)),
            ),
          ],
        ),
      ),
    );
  }

  /// دالة مساعدة (Helper) لبناء حقل إدخال رمز الدخول وتنسيقه بشكل موحد
  Widget _buildPinField(BuildContext context, String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.white,
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            obscureText: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
            maxLength: 4,
            decoration: const InputDecoration(
              counterText: '',
              hintText: '****',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}
