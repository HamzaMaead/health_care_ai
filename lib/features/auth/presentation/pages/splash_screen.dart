import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/local_auth_storage.dart';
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
      final firebaseUser = FirebaseAuth.instance.currentUser;

      if (firebaseUser != null) {
        // User has an active Firebase session — read persisted role
        final savedRole = await LocalAuthStorage.getUserRole();
        final savedUid = await LocalAuthStorage.getUserId();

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
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.health_and_safety,
                size: 100,
                color: AppTheme.azureBlue,
              ),
              const SizedBox(height: 24),
              Text(
                'Healthy Care AI',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: AppTheme.azureBlue,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'نسختك الصحية الذكية',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.subtitleColor,
                    ),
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
    );
  }
}
