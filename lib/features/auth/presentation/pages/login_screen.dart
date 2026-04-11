import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/services/local_auth_storage.dart';
import '../../../../core/utils/app_logger.dart';

import '../../../../core/providers/audit_log_provider.dart';

/// ── UI BINDING: LOGIN SCREEN ──────────────────────────────────────────────────
/// This screen is fully bound to [AuthProvider.loginWithEmailAndPassword].
/// On success it fetches the real role from Firestore and routes accordingly.
/// Persistent state: saves UID (not email) to SharedPreferences so
/// [SplashScreen] can restore the session across restarts.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // ── UI STATE ─────────────────────────────────────────────────────────────────
  bool _isPatient = true;    // Role selector: true = patient, false = doctor
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;   // Controls spinner on the Login button

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── LOGIC: Translate Firebase error codes to human-readable Arabic ───────────
  String _parseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'كلمة المرور غير صحيحة. حاول مرة أخرى.';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'user-disabled':
        return 'هذا الحساب موقوف. تواصل مع الدعم.';
      case 'too-many-requests':
        return 'تم حظر تسجيل الدخول مؤقتاً بسبب محاولات متعددة. حاول لاحقاً.';
      case 'network-request-failed':
        return 'تحقق من اتصالك بالإنترنت وأعد المحاولة.';
      default:
        return e.message ?? 'حدث خطأ غير متوقع. حاول مرة أخرى.';
    }
  }

  // ── LOGIC: Main Login Handler ────────────────────────────────────────────────
  Future<void> _onLoginPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final selectedRole = _isPatient ? 'patient' : 'doctor';
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // UI BINDING: Show loading spinner
    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();

      // UI BINDING: Call real Firebase login, validated against Firestore role
      final success = await authProvider.loginWithEmailAndPassword(
        email,
        password,
        role: selectedRole,
      );

      if (!mounted) return;

      if (success) {
        final user = authProvider.currentUser!;
        
        // PERSISTENT STATE: Save real UID (not email) to SharedPreferences
        await LocalAuthStorage.saveLoginInfo(
          userId: user.id,
          userRole: user.role.name,
        );

        // Security Step: If app lock is enabled, lock the app immediately after login
        if (authProvider.isAppLockEnabled) {
          authProvider.setAppLocked(true);
        }

        AppLogger.info('Login persisted. UID=${user.id}, Role=${user.role.name}, Complete=${user.isProfileComplete}');

        // Log login activity
        if (mounted) {
          context.read<AuditLogProvider>().logActivity(
            action: 'security',
            title: 'تسجيل دخول',
            details: 'تم تسجيل الدخول بنجاح إلى التطبيق.',
          );
        }

        // Ensure listeners are notified and the frame is processed before navigation
        await Future.delayed(Duration.zero);
        if (!mounted) return;

        // ── SECURITY CHECK: Email Verification ──
        final isEmailVerified = await authProvider.isEmailVerified();
        if (!isEmailVerified) {
          AppLogger.warning('Login: Email not verified. Redirecting to verification.');
          context.go('/verify_email');
          return;
        }

        // ROUTING LOGIC: Check Firestore 'isProfileComplete' instead of Local Storage
        if (!user.isProfileComplete && !user.isDoctor) {
           context.go('/settings/account', extra: {'isFirstTime': true}); // "Complete Profile" screen
        } else if (user.isDoctor) {
           context.go('/doctor_dashboard');
        } else {
           context.go('/');
        }
      } else {
        // Role mismatch — user exists but selected wrong tab
        _showError(
          'دور المستخدم غير متطابق. إذا كنت طبيباً، اختر تبويب "طبيب".',
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) _showError(_parseAuthError(e));
    } catch (e) {
      if (mounted) {
        _showError('حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.');
        AppLogger.error('Login unexpected error', e);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onGoogleLoginPressed() async {
    setState(() => _isLoading = true);
    final selectedRole = _isPatient ? 'patient' : 'doctor';

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.signInWithGoogle(role: selectedRole);

      if (!mounted) return;

      if (success) {
        final user = authProvider.currentUser!;
        
        await LocalAuthStorage.saveLoginInfo(
          userId: user.id,
          userRole: user.role.name,
        );

        if (mounted) {
          context.read<AuditLogProvider>().logActivity(
            action: 'security',
            title: 'تسجيل دخول (قوقل)',
            details: 'تم تسجيل الدخول بنجاح عبر حساب قوقل.',
          );
        }

        await Future.delayed(Duration.zero);
        if (!mounted) return;

        // ── SECURITY CHECK: Email Verification ──
        final isEmailVerified = await authProvider.isEmailVerified();
        if (!isEmailVerified) {
          AppLogger.warning('Google Login: Email not verified. Redirecting to verification.');
          context.go('/verify_email');
          return;
        }

        if (!user.isProfileComplete && !user.isDoctor) {
           context.go('/settings/account', extra: {'isFirstTime': true});
        } else if (user.isDoctor) {
           context.go('/doctor_dashboard');
        } else {
           context.go('/');
        }
      } else {
        _showError('فشل تسجيل الدخول عبر قوقل أو تم إلغاؤه.');
      }
    } catch (e) {
      if (mounted) {
        _showError('حدث خطأ أثناء الاتصال بقوقل.');
        AppLogger.error('Google Login unexpected error', e);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
          ],
        ),
        backgroundColor: AppTheme.softCrimson,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Role Selector ─────────────────────────────────────────────────
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _isPatient = true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: _isPatient
                                          ? AppTheme.azureBlue
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'مريض',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: _isPatient ? Colors.white : Colors.black54,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _isPatient = false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: !_isPatient
                                          ? AppTheme.emeraldGreen
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'طبيب',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color:
                                            !_isPatient ? Colors.white : Colors.black54,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── Welcome Text ──────────────────────────────────────────────────
                        Text(
                          'تسجيل الدخول',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(fontSize: 32),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'مرحباً بعودتك! تسجيل الدخول للمتابعة',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // ── Email Field ───────────────────────────────────────────────────
                        Text(
                          'البريد الإلكتروني',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          enabled: !_isLoading,
                          decoration: InputDecoration(
                            hintText: 'أدخل بريدك الإلكتروني',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.azureBlue),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                          ),
                          // UI BINDING: Validates email format before any network call
                          validator: InputValidators.validateEmail,
                        ),
                        const SizedBox(height: 24),

                        // ── Password Field ────────────────────────────────────────────────
                        Text(
                          'كلمة المرور',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          enabled: !_isLoading,
                          onFieldSubmitted: (_) => _onLoginPressed(),
                          decoration: InputDecoration(
                            hintText: 'أدخل كلمة المرور',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppTheme.azureBlue),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                          ),
                          validator: (val) =>
                              InputValidators.validateRequired(val, 'كلمة المرور'),
                        ),
                        const SizedBox(height: 16),

                        // ── Remember Me & Forgot Password ─────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  activeColor: AppTheme.azureBlue,
                                  onChanged: _isLoading
                                      ? null
                                      : (val) =>
                                          setState(() => _rememberMe = val ?? false),
                                ),
                                const Text('تذكرني',
                                    style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => _showForgotPasswordSheet(context),
                              child: const Text(
                                'هل نسيت كلمة المرور؟',
                                style: TextStyle(color: AppTheme.azureBlue),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── UI BINDING: Login Button with Loading Spinner ─────────────────
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isPatient
                                ? AppTheme.azureBlue
                                : AppTheme.emeraldGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isLoading ? null : _onLoginPressed,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'تسجيل الدخول',
                                  style: TextStyle(
                                      fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                        ),
                        const SizedBox(height: 24),

                        // ── OR Divider ────────────────────────────────────────────────────
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child:
                                  Text('أو', style: Theme.of(context).textTheme.bodyMedium),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Social Login (UI preserved — not yet wired to OAuth) ───────────
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                onPressed: _isLoading ? null : _onGoogleLoginPressed,
                                child: const Icon(Icons.g_mobiledata,
                                    size: 32, color: AppTheme.azureBlue),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                onPressed: _isLoading ? null : () {},
                                child: const Icon(Icons.apple,
                                    size: 28, color: AppTheme.azureBlue),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // ── Sign Up Link ─────────────────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('ليس لديك حساب؟'),
                            TextButton(
                              onPressed:
                                  _isLoading ? null : () => context.push('/signup'),
                              child: const Text(
                                'إنشاء حساب',
                                style: TextStyle(
                                    color: AppTheme.azureBlue,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── UI BINDING: Forgot Password Sheet (calls real Firebase resetPassword) ────
  void _showForgotPasswordSheet(BuildContext context) {
    final resetEmailController = TextEditingController();
    bool isResetting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 24,
              right: 24,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'استرجاع كلمة المرور',
                  style: Theme.of(ctx)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 24),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'أدخل بريدك الإلكتروني وسنرسل لك رابط الاسترجاع.',
                  style: Theme.of(ctx)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: resetEmailController,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isResetting,
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    hintText: 'أدخل بريدك الإلكتروني',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppTheme.azureBlue),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  // UI BINDING: Calls AuthProvider.resetPassword → Firebase
                  onPressed: isResetting
                      ? null
                      : () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty) return;
                          setSheetState(() => isResetting = true);
                          final success = await context
                              .read<AuthProvider>()
                              .resetPassword(email);
                          setSheetState(() => isResetting = false);
                          if (context.mounted) {
                            Navigator.pop(sheetCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? '✅ تم إرسال رابط الاسترجاع — تحقق من بريدك'
                                      : '❌ فشل الإرسال. تحقق من البريد وأعد المحاولة.',
                                ),
                                backgroundColor: success
                                    ? AppTheme.emeraldGreen
                                    : AppTheme.softCrimson,
                              ),
                            );
                          }
                        },
                  child: isResetting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('إرسال رابط الاسترجاع',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        });
      },
    );
  }
}
