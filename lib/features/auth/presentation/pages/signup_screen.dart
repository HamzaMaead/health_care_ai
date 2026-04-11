import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/services/local_auth_storage.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../models/user_model.dart';
import '../../../models/user_repository.dart';
import '../../../models/profile_model.dart';
import '../../../models/profile_repository.dart';

/// ── UI BINDING: SIGNUP SCREEN ─────────────────────────────────────────────────
///
/// ARCHITECTURAL LAW ENFORCEMENT:
/// ┌─────────────────────────────────────────────────────┐
/// │ DOCTOR (role = 'doctor'):                           │
/// │   → Creates ONE User document (users/{uid})         │
/// │   → Saves specialty + licenseNumber on UserModel    │
/// │   → No PatientProfile created (Ironclad Rule 1)     │
/// │                                                     │
/// │ PATIENT (role = 'patient'):                         │
/// │   → Creates ONE User document (users/{uid})         │
/// │   → Creates ONE PatientProfile (profiles/{uid})     │
/// │   → Profile is auto-linked via userId field         │
/// │   → (Ironclad Rule 2)                               │
/// └─────────────────────────────────────────────────────┘
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userRepository = UserRepository();
  final _profileRepository = ProfileRepository();

  // ── UI STATE ──────────────────────────────────────────────────────────────────
  bool _isPatient = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;   // Controls spinner & disables all fields during call

  // ── Form Controllers ──────────────────────────────────────────────────────────
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();        // Patient only
  final _licenseController = TextEditingController();      // Doctor only
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ── Doctor-only ───────────────────────────────────────────────────────────────
  String? _selectedSpecialization;
  final List<String> _specializations = [
    'طب عام',
    'باطنية',
    'أطفال',
    'نسائية وتوليد',
    'عيون',
    'أنف وأذن وحنجرة',
    'أسنان',
    'عظام',
    'قلب وأوعية دموية',
    'جلدية',
    'نفسية',
    'أخرى',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ── LOGIC: Translate Firebase error codes to Arabic ───────────────────────────
  String _parseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل. جرّب تسجيل الدخول.';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً. استخدم 8 أحرف على الأقل مع أرقام.';
      case 'operation-not-allowed':
        return 'إنشاء الحسابات معطّل حالياً. تواصل مع الدعم.';
      case 'network-request-failed':
        return 'تحقق من اتصالك بالإنترنت وأعد المحاولة.';
      default:
        return e.message ?? 'حدث خطأ غير متوقع أثناء إنشاء الحساب.';
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
        backgroundColor: AppTheme.softCrimson,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
          ],
        ),
        backgroundColor: AppTheme.emeraldGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── MAIN LOGIC: Registration Handler ─────────────────────────────────────────
  Future<void> _onSignupPressed() async {
    // Step 1: Client-side form validation
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToTerms) {
      _showError('يجب الموافقة على الشروط والأحكام للمتابعة.');
      return;
    }

    // UI BINDING: Disable all inputs and show spinner
    setState(() => _isLoading = true);

    String? uid;

    try {
      // Step 2: Create Firebase Auth user
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      uid = credential.user?.uid;
      if (uid == null) throw Exception('لم يتم إنشاء معرف المستخدم.');

      // Step 3: Build the UserModel (Local draft, not saved to Firestore yet)
      final user = UserModel(
        id: uid,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _isPatient ? _phoneController.text.trim() : '',
        photoUrl: null,
        role: _isPatient ? UserRole.patient : UserRole.doctor,
        // ── DOCTOR LAW: specialty & license stored on UserModel ──
        specialization: !_isPatient ? _selectedSpecialization : null,
        licenseNumber: !_isPatient ? _licenseController.text.trim() : null,
        healthRecordIds: [],
        emergencyContactIds: [],
        reminderIds: [],
        isVerified: false,
        isProfileComplete: false,
        createdAt: DateTime.now(),
      );

      // (Ironclad Rule Enforcement: No Firestore write here per user request)
      AppLogger.info('User Auth created: $uid. Delaying Firestore save until verification.');
      
      // Store locally in AuthProvider for the duration of the flow
      if (mounted) {
        context.read<AuthProvider>().setPendingUser(user);
      }

      // Step 6: Mark as first login (for future login screen logic)
      await LocalAuthStorage.setFirstLoginStatus(true);
      
      // Step 7: Show success, then ROUTING LOGIC: role-based navigation
      _showSuccess(
        _isPatient 
          ? '✅ تم إنشاء الحساب! يرجى إكمال التحقق للمتابعة.' 
          : '✅ تم إنشاء حساب الطبيب! يرجى إكمال التحقق للمتابعة.',
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      // ROUTING LOGIC: Move to the next step (Email Verification)
      context.go('/verify_email');
    } on FirebaseAuthException catch (e) {
      AppLogger.error('Firebase signup error: ${e.code}', e);
      // If Firebase Auth user was created but Firestore write failed,
      // clean up the orphaned Auth account to prevent inconsistent state
      if (uid != null) {
        try {
          await FirebaseAuth.instance.currentUser?.delete();
          AppLogger.warning('Rolled back orphaned Firebase Auth user: $uid');
        } catch (_) {}
      }
      if (mounted) _showError(_parseAuthError(e));
    } catch (e, stack) {
      AppLogger.error('Signup unexpected error', e, stack);
      // Rollback orphaned Firebase Auth user if Firestore write failed
      if (uid != null) {
        try {
          await FirebaseAuth.instance.currentUser?.delete();
          AppLogger.warning('Rolled back orphaned Firebase Auth user: $uid');
        } catch (_) {}
      }
      if (mounted) {
        _showError('حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isPatient ? 'إنشاء حساب مريض' : 'إنشاء حساب طبيب'),
      ),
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
                                  onTap: _isLoading
                                      ? null
                                      : () => setState(() => _isPatient = true),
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
                                  onTap: _isLoading
                                      ? null
                                      : () => setState(() => _isPatient = false),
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
                          _isPatient ? 'مرحباً بك!' : 'مرحباً بك يا دكتور!',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: _isPatient
                                    ? AppTheme.azureBlue
                                    : AppTheme.emeraldGreen,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'الرجاء تعبئة البيانات التالية لإنشاء حساب',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),

                        // ── Full Name (Common) ────────────────────────────────────────────
                        TextFormField(
                          controller: _nameController,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'الاسم الكامل',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (val) =>
                              InputValidators.validateRequired(val, 'الاسم الكامل'),
                        ),
                        const SizedBox(height: 16),

                        // ── Doctor-only Fields ────────────────────────────────────────────
                        if (!_isPatient) ...[
                          // Medical License — saved to UserModel.licenseNumber
                          TextFormField(
                            controller: _licenseController,
                            enabled: !_isLoading,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'رقم الترخيص الطبي',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: (val) =>
                                InputValidators.validateRequired(val, 'رقم الترخيص الطبي'),
                          ),
                          const SizedBox(height: 16),
                          // Specialization — saved to UserModel.specialization
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              labelText: 'التخصص',
                              prefixIcon: Icon(Icons.medical_services_outlined),
                            ),
                            value: _selectedSpecialization,
                            items: _specializations.map((String spec) {
                              return DropdownMenuItem<String>(
                                value: spec,
                                child: Text(spec),
                              );
                            }).toList(),
                            onChanged: _isLoading
                                ? null
                                : (String? val) =>
                                    setState(() => _selectedSpecialization = val),
                            validator: (val) =>
                                InputValidators.validateRequired(val, 'التخصص'),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // ── Email (Common) ────────────────────────────────────────────────
                        TextFormField(
                          controller: _emailController,
                          enabled: !_isLoading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: InputValidators.validateEmail,
                        ),
                        const SizedBox(height: 16),

                        // ── Patient-only Fields ───────────────────────────────────────────
                        if (_isPatient) ...[
                          TextFormField(
                            controller: _phoneController,
                            enabled: !_isLoading,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'رقم الهاتف (اختياري)',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (val) => InputValidators.validateOptional(
                              val,
                              InputValidators.validatePhone,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // ── Password (Common) ─────────────────────────────────────────────
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          // UI BINDING: Validates minimum length + strength
                          validator: InputValidators.validatePassword,
                        ),
                        const SizedBox(height: 16),

                        // ── Confirm Password (Common) ─────────────────────────────────────
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'تأكيد كلمة المرور',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                              onPressed: () => setState(() =>
                                  _obscureConfirmPassword = !_obscureConfirmPassword),
                            ),
                          ),
                          // UI BINDING: Cross-validates with password field
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'يرجى تأكيد كلمة المرور';
                            }
                            if (val != _passwordController.text) {
                              return 'كلمتا المرور غير متطابقتين';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // ── Terms & Conditions ────────────────────────────────────────────
                        Row(
                          children: [
                            Checkbox(
                              value: _agreeToTerms,
                              activeColor: _isPatient
                                  ? AppTheme.azureBlue
                                  : AppTheme.emeraldGreen,
                              onChanged: _isLoading
                                  ? null
                                  : (val) =>
                                      setState(() => _agreeToTerms = val ?? false),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: _isLoading
                                    ? null
                                    : () => setState(
                                        () => _agreeToTerms = !_agreeToTerms),
                                child: Text(
                                  'أوافق على الشروط والأحكام وسياسة الخصوصية',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        decoration: TextDecoration.underline,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // ── UI BINDING: Sign Up Button with Loading Spinner ───────────────
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isPatient
                                ? AppTheme.azureBlue
                                : AppTheme.emeraldGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isLoading ? null : _onSignupPressed,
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
                                  'إنشاء حساب',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                        const SizedBox(height: 16),

                        // ── Login Link ────────────────────────────────────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('لديك حساب بالفعل؟'),
                            TextButton(
                              onPressed: _isLoading ? null : () => context.pop(),
                              child: const Text('تسجيل الدخول'),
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
}
