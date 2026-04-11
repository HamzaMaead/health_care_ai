import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/biometric_service.dart';
import '../theme/app_theme.dart';

class AppLockOverlay extends StatefulWidget {
  final Widget child;

  const AppLockOverlay({super.key, required this.child});

  @override
  State<AppLockOverlay> createState() => _AppLockOverlayState();
}

class _AppLockOverlayState extends State<AppLockOverlay> with WidgetsBindingObserver {
  final BiometricService _biometricService = BiometricService();
  final TextEditingController _pinController = TextEditingController();
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final authProvider = context.read<AuthProvider>();
    
    if (state == AppLifecycleState.resumed) {
      // If the app is already locked (e.g. on Cold Start), trigger biometric prompt.
      // We no longer set the app to locked when returning from background.
      if (authProvider.isAppLocked && authProvider.isAuthenticated) {
        _attemptBiometricAuth();
      }
    }
  }

  Future<void> _attemptBiometricAuth() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isBiometricEnabled && !_isAuthenticating) {
      setState(() => _isAuthenticating = true);
      final success = await _biometricService.authenticate(
        reason: 'الرجاء المصادقة للدخول إلى التطبيق',
      );
      if (success) {
        authProvider.setAppLocked(false);
      }
      if (mounted) setState(() => _isAuthenticating = false);
    }
  }

  void _verifyPin() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.verifyPin(_pinController.text);
    if (success) {
      authProvider.setAppLocked(false);
      _pinController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز الدخول غير صحيح')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isAppLocked && auth.isAuthenticated) {
          // Wrapping in a private Navigator ensures an Overlay is present for the TextField
          return Navigator(
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (navContext) => Scaffold(
                resizeToAvoidBottomInset: true,
                body: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: IntrinsicHeight(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.lock_outline, size: 80, color: AppTheme.azureBlue),
                                const SizedBox(height: 24),
                                const Text(
                                  'التطبيق مقفل',
                                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'الرجاء إدخال رمز الدخول أو استخدام البصمة للمتابعة',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 32),
                                TextField(
                                  controller: _pinController,
                                  obscureText: true,
                                  keyboardType: TextInputType.number,
                                  maxLength: 4,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 24, letterSpacing: 8, color: Colors.black),
                                  decoration: const InputDecoration(
                                    hintText: '****',
                                    counterText: '',
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: _verifyPin,
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(double.infinity, 50),
                                  ),
                                  child: const Text('تأكيد'),
                                ),
                                if (auth.isBiometricEnabled) ...[
                                  const SizedBox(height: 16),
                                  TextButton.icon(
                                    onPressed: _attemptBiometricAuth,
                                    icon: const Icon(Icons.fingerprint),
                                    label: const Text('استخدام البصمة'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        }
        return widget.child;
      },
    );
  }
}
