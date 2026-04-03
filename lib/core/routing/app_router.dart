// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/dashboard/presentation/pages/dashboard_screen.dart';
import '../../../features/reminders/presentation/pages/reminders_screen.dart';
import '../../../features/profiles/presentation/pages/profiles_screen.dart';
import '../../../features/dashboard/presentation/pages/history_screen.dart';
import '../../../features/dashboard/presentation/pages/dashboard_action_history_screen.dart';
import '../../../features/dashboard/presentation/pages/add_reading_screen.dart';
import '../../../features/dashboard/presentation/pages/share_data_screen.dart';
import '../../../features/dashboard/presentation/pages/doctor_shared_view_screen.dart';
import '../../../features/profiles/presentation/pages/add_profile_screen.dart';
import '../../../features/auth/presentation/pages/verify_otp_screen.dart';
import '../../../features/auth/presentation/pages/two_step_verification_screen.dart';
import '../../../features/auth/presentation/pages/create_pin_screen.dart';
import '../../../features/auth/presentation/pages/two_factor_auth_screen.dart';
import '../../../features/dashboard/presentation/pages/export_readings_screen.dart';
import '../../../features/dashboard/presentation/pages/last_measurements_screen.dart';
import '../../../features/dashboard/presentation/pages/upcoming_reading_reminders_screen.dart';
import '../../../features/reminders/presentation/pages/add_reminder_screen.dart';
import '../../../features/health_record/presentation/pages/add_diagnosis_screen.dart';
import '../../../features/health_record/presentation/pages/health_record_screen.dart';
import '../../../features/auth/presentation/pages/splash_screen.dart';
import '../../../features/auth/presentation/pages/welcome_screen.dart';
import '../../../features/auth/presentation/pages/login_screen.dart';
import '../../../features/auth/presentation/pages/signup_screen.dart';
import '../../../features/auth/presentation/pages/onboarding_screen.dart';
import '../../../features/dashboard/presentation/pages/doctor_dashboard_screen.dart';
import '../../../features/dashboard/presentation/pages/doctor_scanner_screen.dart';
import '../../../features/dashboard/presentation/pages/doctor_list_screen.dart';
import '../../../features/dashboard/presentation/pages/chat_screen.dart';
import '../../../features/dashboard/presentation/pages/chat_inbox_screen.dart';
import '../../../features/models/chat_session_model.dart';
import '../../../features/models/user_model.dart';
import '../../../features/health_record/presentation/pages/patient_record_view_screen.dart';
import '../../../features/models/shared_session_model.dart';
import '../../../features/health_record/presentation/pages/consultation_details_screen.dart';
import '../../../features/health_record/presentation/pages/symptom_analysis_review_screen.dart';
import '../../../features/health_record/presentation/pages/share_center_screen.dart';
import '../../../features/health_record/presentation/pages/share_data_selection_screen.dart';
import '../../../features/health_record/presentation/pages/share_duration_screen.dart';
import '../../../features/health_record/presentation/pages/share_generation_screen.dart';
import '../../../features/health_record/presentation/pages/active_shares_screen.dart';
import '../../../features/health_record/presentation/pages/export_pdf_screen.dart';
import '../../../features/emergency/presentation/pages/emergency_summary_screen.dart';
import '../../../features/emergency/presentation/pages/emergency_access_code_screen.dart';
import '../../../features/emergency/presentation/pages/qr_code_screen.dart';
import '../../../features/emergency/presentation/pages/emergency_read_only_view_screen.dart';
import '../../../features/emergency/presentation/pages/emergency_contacts_screen.dart';

import '../../../features/analytics/presentation/pages/ai_report_screen.dart';
import '../../../features/analytics/presentation/pages/insight_report_screen.dart';
import '../../../features/analytics/presentation/pages/early_warning_alerts_screen.dart';
import '../../../features/analytics/presentation/pages/recommendation_detail_screen.dart';
import '../../../features/analytics/presentation/pages/alert_history_screen.dart';
import '../../../features/analytics/presentation/pages/early_alert_details_screen.dart';
import '../../../features/analytics/presentation/pages/ai_analytics_tab_screen.dart';
import '../../../features/analytics/presentation/pages/ai_report_pdf_preview_screen.dart';

// Search Imports
import '../../../features/search/presentation/pages/global_search_screen.dart';

// Settings & Governance Imports
import '../../../features/settings/presentation/pages/settings_menu_screen.dart';
import '../../../features/settings/presentation/pages/account_settings_screen.dart';
import '../../../features/settings/presentation/pages/security_settings_screen.dart';
import '../../../features/settings/presentation/pages/privacy_consent_screen.dart';
import '../../../features/settings/presentation/pages/audit_log_screen.dart';
import '../../../features/settings/presentation/pages/backup_sync_screen.dart';
import '../../../features/settings/presentation/pages/notification_settings_screen.dart';
import '../../../features/settings/presentation/pages/language_theme_screen.dart';
import '../../../features/settings/presentation/pages/doctor_settings_menu_screen.dart';
import '../../../features/settings/presentation/pages/doctor_profile_settings_screen.dart';
import '../../../features/settings/presentation/pages/doctor_security_settings_screen.dart';
import '../../../features/settings/presentation/pages/doctor_privacy_settings_screen.dart';
import '../../../features/settings/presentation/pages/doctor_audit_log_screen.dart';
import '../../../features/settings/presentation/pages/help_support_screen.dart';
import '../../../features/settings/presentation/pages/about_app_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/2fa',
        name: '2fa',
        builder: (context, state) => const TwoFactorAuthScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/reminders',
        name: 'reminders',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return RemindersScreen(
            initialTabIndex: extra?['initialTabIndex'] ?? 0,
            initialFilter: extra?['initialFilter'] ?? 'الكل',
          );
        },
      ),
      GoRoute(
        path: '/profiles',
        name: 'profiles',
        builder: (context, state) => const ProfilesScreen(),
      ),
      GoRoute(
        path: '/add_profile',
        name: 'add_profile',
        builder: (context, state) => const AddProfileScreen(),
      ),
      GoRoute(
        path: '/add_reading',
        name: 'add_reading',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AddReadingScreen(
            isEditing: extra?['isEditing'] ?? false,
            initialData: extra?['initialData'],
          );
        },
      ),
      GoRoute(
        path: '/share_patient_data',
        name: 'share_patient_data',
        builder: (context, state) => const ShareDataScreen(),
      ),
      GoRoute(
        path: '/share/:token',
        name: 'doctor_shared_view',
        builder: (context, state) {
          final token = state.pathParameters['token'];
          return DoctorSharedViewScreen(token: token!);
        },
      ),
      GoRoute(
        path: '/add_reminder',
        name: 'add_reminder',
        builder: (context, state) => const AddReminderScreen(),
      ),
      GoRoute(
        path: '/dashboard_action_history',
        name: 'dashboard_action_history',
        builder: (context, state) => const DashboardActionHistoryScreen(),
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/last_measurements',
        name: 'last_measurements',
        builder: (context, state) => const LastMeasurementsScreen(),
      ),
      GoRoute(
        path: '/upcoming_reading_reminders',
        name: 'upcoming_reading_reminders',
        builder: (context, state) => const UpcomingReadingRemindersScreen(),
      ),
      GoRoute(
        path: '/export-readings',
        name: 'export_readings',
        builder: (context, state) => const ExportReadingsScreen(),
      ),
      GoRoute(
        path: '/verify_otp',
        name: 'verify_otp',
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      GoRoute(
        path: '/two_step_verification',
        name: 'two_step_verification',
        builder: (context, state) => const TwoStepVerificationScreen(),
      ),
      GoRoute(
        path: '/create_pin',
        name: 'create_pin',
        builder: (context, state) => const CreatePinScreen(),
      ),
      GoRoute(
        path: '/add_diagnosis',
        name: 'add_diagnosis',
        builder: (context, state) => const AddDiagnosisScreen(),
      ),
      GoRoute(
        path: '/health_record',
        name: 'health_record',
        builder: (context, state) => const HealthRecordScreen(),
      ),
      // Doctor Flow
      GoRoute(
        path: '/doctor_dashboard',
        name: 'doctor_dashboard',
        builder: (context, state) => const DoctorDashboardScreen(),
      ),
      GoRoute(
        path: '/doctors',
        name: 'doctors',
        builder: (context, state) => const DoctorListScreen(),
      ),
      GoRoute(
        path: '/chat_inbox',
        name: 'chat_inbox',
        builder: (context, state) => const ChatInboxScreen(),
      ),
      GoRoute(
        path: '/doctor_inbox',
        name: 'doctor_inbox',
        builder: (context, state) => const DoctorInboxScreen(),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ChatScreen(
            session: extra['session'] as ChatSessionModel,
            otherUser: extra['otherUser'] as UserModel,
          );
        },
      ),
      GoRoute(
        path: '/doctor_scanner',
        name: 'doctor_scanner',
        builder: (context, state) => const DoctorScannerScreen(),
      ),
      GoRoute(
        path: '/patient_record_view',
        name: 'patient_record_view',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final session = extra?['session'] as SharedSessionModel?;
          final token = extra?['token'] as String?;
          return PatientRecordViewScreen(
            session: session,
            token: token,
          );
        },
      ),
      GoRoute(
        path: '/consultation_details',
        name: 'consultation_details',
        builder: (context, state) => const ConsultationDetailsScreen(),
      ),
      GoRoute(
        path: '/symptom_analysis_review',
        name: 'symptom_analysis_review',
        builder: (context, state) => const SymptomAnalysisReviewScreen(),
      ),
      GoRoute(
        path: '/share_center',
        name: 'share_center',
        builder: (context, state) => const ShareCenterScreen(),
      ),
      GoRoute(
        path: '/share_data_selection',
        name: 'share_data_selection',
        builder: (context, state) => const ShareDataSelectionScreen(),
      ),
      GoRoute(
        path: '/share_duration',
        name: 'share_duration',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ShareDurationScreen(
              selectedModules:
                  List<String>.from(extra?['selectedModules'] ?? []));
        },
      ),
      GoRoute(
        path: '/share_generation',
        name: 'share_generation',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ShareGenerationScreen(
            selectedModules:
                List<String>.from(extra?['selectedModules'] ?? []),
            expiresAt: (extra?['expiresAt'] as DateTime?) ??
                DateTime.now().add(const Duration(hours: 24)),
          );
        },
      ),
      GoRoute(
        path: '/active_shares',
        name: 'active_shares',
        builder: (context, state) => const ActiveSharesScreen(),
      ),
      GoRoute(
        path: '/export_pdf',
        name: 'export_pdf',
        builder: (context, state) => const ExportPdfScreen(),
      ),
      GoRoute(
        path: '/emergency_summary',
        name: 'emergency_summary',
        builder: (context, state) => const EmergencySummaryScreen(),
      ),
      GoRoute(
        path: '/emergency_access_code',
        name: 'emergency_access_code',
        builder: (context, state) => const EmergencyAccessCodeScreen(),
      ),
      GoRoute(
        path: '/emergency_qr',
        name: 'emergency_qr',
        builder: (context, state) => const QRCodeScreen(),
      ),
      GoRoute(
        path: '/emergency_read_only',
        name: 'emergency_read_only',
        builder: (context, state) => const EmergencyReadOnlyViewScreen(),
      ),
      GoRoute(
        path: '/emergency_contacts',
        name: 'emergency_contacts',
        builder: (context, state) => const EmergencyContactsScreen(),
      ),
      // Analytics Routes
      GoRoute(
        path: '/ai_report',
        name: 'ai_report',
        builder: (context, state) => const AiReportScreen(),
      ),
      GoRoute(
        path: '/insight_report',
        name: 'insight_report',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return InsightReportScreen(insight: extra['insight']);
        },
      ),
      GoRoute(
        path: '/early_warning_alerts',
        name: 'early_warning_alerts',
        builder: (context, state) => const EarlyWarningAlertsScreen(),
      ),
      GoRoute(
        path: '/recommendation_detail',
        name: 'recommendation_detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return RecommendationDetailScreen(recommendationData: extra);
        },
      ),
      GoRoute(
        path: '/alert_history',
        name: 'alert_history',
        builder: (context, state) => const AlertHistoryScreen(),
      ),
      GoRoute(
        path: '/early_alert_details',
        name: 'early_alert_details',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return EarlyAlertDetailsScreen(alertData: extra);
        },
      ),
      GoRoute(
        path: '/ai_analytics_tab',
        name: 'ai_analytics_tab',
        builder: (context, state) => const AiAnalyticsTabScreen(),
      ),
      GoRoute(
        path: '/ai_report_pdf_preview',
        name: 'ai_report_pdf_preview',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return AiReportPdfPreviewScreen(extraData: extra);
        },
      ),
      // Search Routes
      GoRoute(
        path: '/global_search',
        name: 'global_search',
        builder: (context, state) => const GlobalSearchScreen(),
      ),
      // Settings Routes
      GoRoute(
        path: '/doctor_settings_menu',
        name: 'doctor_settings_menu',
        builder: (context, state) => const DoctorSettingsMenuScreen(),
      ),
      GoRoute(
        path: '/doctor_profile_settings',
        name: 'doctor_profile_settings',
        builder: (context, state) => const DoctorProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/doctor_security_settings',
        name: 'doctor_security_settings',
        builder: (context, state) => const DoctorSecuritySettingsScreen(),
      ),
      GoRoute(
        path: '/doctor_privacy_settings',
        name: 'doctor_privacy_settings',
        builder: (context, state) => const DoctorPrivacySettingsScreen(),
      ),
      GoRoute(
        path: '/doctor_audit_log',
        name: 'doctor_audit_log',
        builder: (context, state) => const DoctorAuditLogScreen(),
      ),
      GoRoute(
        path: '/settings/menu',
        name: 'settings_menu',
        builder: (context, state) => const SettingsMenuScreen(),
      ),
      GoRoute(
        path: '/settings/account',
        name: 'settings_account',
        builder: (context, state) => const AccountSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/security',
        name: 'settings_security',
        builder: (context, state) => const SecuritySettingsScreen(),
      ),
      GoRoute(
        path: '/settings/privacy',
        name: 'settings_privacy',
        builder: (context, state) => const PrivacyConsentScreen(),
      ),
      GoRoute(
        path: '/settings/audit_log',
        name: 'settings_audit_log',
        builder: (context, state) => const AuditLogScreen(),
      ),
      GoRoute(
        path: '/settings/backup',
        name: 'settings_backup',
        builder: (context, state) => const BackupSyncScreen(),
      ),
      GoRoute(
        path: '/settings/notifications',
        name: 'settings_notifications',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/language_theme',
        name: 'settings_language_theme',
        builder: (context, state) => const LanguageThemeScreen(),
      ),
      GoRoute(
        path: '/settings/help_support',
        name: 'settings_help_support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
      GoRoute(
        path: '/settings/about',
        name: 'settings_about',
        builder: (context, state) => const AboutAppScreen(),
      ),
    ],
  );
}
