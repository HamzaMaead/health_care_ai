import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/app_logger.dart';

/// ── PERSISTENT STATE: Splash Screen ──────────────────────────────────────────
///
/// On every cold start, this screen:
///   1. Checks Firebase Auth for an existing session.
///   2. If authenticated → reads the stored role from SharedPreferences.
///   3. ROUTING LOGIC: Routes to the correct dashboard based on role.
///      - 'doctor'  → /doctor_dashboard
///      - 'patient' → / (patient dashboard)
///   4. If not authenticated → /onboarding
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _animationController.forward();

    // PERSISTENT STATE: Resolve route after animation starts
    Future.delayed(const Duration(seconds: 3), _resolveRoute);
  }

  /// Checks Firebase Auth state and reads saved role to determine start route.
  Future<void> _resolveRoute() async {
    if (!mounted) return;

    try {
      final authProvider = context.read<AuthProvider>();

      // Wait if AuthProvider is still checking initial session status
      if (authProvider.isLoading) {
        AppLogger.info('Splash: Waiting for AuthProvider initialization...');
        await _waitForAuth(authProvider);
      }

      if (!mounted) return;

      if (authProvider.isAuthenticated) {
        // ── SECURITY CHECK: Email Verification ──
        final isEmailVerified = await authProvider.isEmailVerified();
        
        if (!isEmailVerified) {
          AppLogger.warning('Splash: User authenticated but email NOT verified. Routing to /verify_email');
          if (mounted) context.go('/verify_email');
          return;
        }

        final savedRole = authProvider.currentUserRole;
        final savedUid = authProvider.currentUser?.id;

        AppLogger.info(
            'Splash: Restoring session. UID=$savedUid, Role=$savedRole');

        if (!mounted) return;

        // ROUTING LOGIC: Route based on persisted role
        if (savedRole == 'doctor') {
          context.go('/doctor_dashboard');
        } else {
          // Default to patient dashboard for 'patient' or unknown saved roles
          context.go('/');
        }
      } else {
        // No Firebase session — send to onboarding
        AppLogger.info('Splash: No active session. Routing to onboarding.');
        if (mounted) context.go('/onboarding');
      }
    } catch (e, stack) {
      AppLogger.error('Splash route resolution failed', e, stack);
      // Safe fallback — always navigable
      if (mounted) context.go('/onboarding');
    }
  }

  /// Helper to wait for AuthProvider to finish loading
  Future<void> _waitForAuth(AuthProvider authProvider) async {
    while (authProvider.isLoading && mounted) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "images/Health.png",
                    height: 200, // Constrain image height
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 48),
                  const SizedBox(
                    height: 3,
                    width: 100,
                    child: LinearProgressIndicator(
                      backgroundColor: Color(0xFFE0E0E0),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.azureBlue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
