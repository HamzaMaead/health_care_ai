import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'core/utils/app_logger.dart';
import 'dart:ui';
import 'package:flutter/services.dart'
    show DeviceOrientation, FontWeight, SystemChrome, TextAlign;
import 'core/services/secure_storage_service.dart';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/providers/auth_provider.dart';
import 'core/providers/profile_provider.dart';
import 'core/providers/health_record_provider.dart';
import 'core/providers/reminders_provider.dart';
import 'core/providers/measurements_provider.dart';
import 'core/providers/alerts_provider.dart';
import 'core/providers/emergency_contacts_provider.dart';
import 'features/analytics/providers/ai_report_provider.dart';
import 'features/analytics/providers/ai_insights_provider.dart';
import 'features/dashboard/presentation/providers/shared_session_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/notification_service.dart';
import 'core/providers/chat_provider.dart';
import 'core/providers/ai_alert_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/audit_log_provider.dart';
import 'core/providers/notification_provider.dart';
import 'core/widgets/app_lock_overlay.dart';
import 'core/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // تهيئة Firebase
  await Firebase.initializeApp();

  // Initialize Notifications
  final notificationService = NotificationService();
  await notificationService.init();

  // Handle Flutter rendering errors
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.logFlutterError(details);
  };

  // Handle asynchronous platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.logPlatformError(error, stack);
    return true; 
  };

  // Custom Error Widget for UI build failures
  ErrorWidget.builder = (FlutterErrorDetails details) {
    AppLogger.logFlutterError(details);
    return Material(
      child: Container(
        color: AppTheme.pureWhite,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppTheme.softCrimson,
                  size: 60,
                ),
                const SizedBox(height: 24),
                const Text(
                  'عذراً، حدث خطأ غير متوقع في عرض هذه الصفحة.',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'لقد تم تسجيل المشكلة وسنعمل على حلها بأسرع وقت.',
                  style: TextStyle(fontSize: 14, color: AppTheme.subtitleColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    // Force restart or go to splash
                    AppRouter.router.go('/splash');
                  },
                  child: const Text('العودة للرئيسية'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  };

  runApp(const HealthyCareApp());
}

class HealthyCareApp extends StatelessWidget {
  const HealthyCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize required services once at the root
    final secureStorageService = SecureStorageService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider<SharedSessionProvider>(
          create: (_) => SharedSessionProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(secureStorageService),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (context) => ProfileProvider(context.read<AuthProvider>()),
          update:
              (context, auth, previous) =>
                  (previous ?? ProfileProvider(auth))..update(auth),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, HealthRecordProvider>(
          create:
              (context) =>
                  HealthRecordProvider(context.read<ProfileProvider>()),
          update:
              (context, profile, previous) =>
                  (previous ?? HealthRecordProvider(profile))..update(profile),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, RemindersProvider>(
          create:
              (context) =>
                  RemindersProvider(context.read<ProfileProvider>()),
          update:
              (context, profile, previous) =>
                  (previous ?? RemindersProvider(profile))..update(profile),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, EmergencyContactsProvider>(
          create:
              (context) =>
                  EmergencyContactsProvider(context.read<ProfileProvider>()),
          update:
              (context, profile, previous) =>
                  (previous ?? EmergencyContactsProvider(profile))..update(profile),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, MeasurementsProvider>(
          create:
              (context) =>
                  MeasurementsProvider(context.read<ProfileProvider>()),
          update:
              (context, profile, previous) =>
                  (previous ?? MeasurementsProvider(profile))..update(profile),
        ),
        ChangeNotifierProxyProvider<HealthRecordProvider, AlertsProvider>(
          create:
              (context) =>
                  AlertsProvider(context.read<HealthRecordProvider>()),
          update:
              (context, hrProvider, previous) =>
                  (previous ?? AlertsProvider(hrProvider))..update(hrProvider),
        ),
        ChangeNotifierProxyProvider<ProfileProvider, AiInsightsProvider>(
          create:
              (context) =>
                  AiInsightsProvider(context.read<ProfileProvider>()),
          update:
              (context, profile, previous) =>
                  (previous ?? AiInsightsProvider(profile))..update(profile),
        ),
        ChangeNotifierProxyProvider2<
          MeasurementsProvider,
          AlertsProvider,
          AiReportProvider
        >(
          create:
              (context) => AiReportProvider(
                measurementsProvider: context.read<MeasurementsProvider>(),
                alertsProvider: context.read<AlertsProvider>(),
              ),
          update:
              (context, measurements, alerts, previous) =>
                  (previous ??
                        AiReportProvider(
                          measurementsProvider: measurements,
                          alertsProvider: alerts,
                        ))
                    ..update(measurements, alerts),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ChatProvider>(
          create: (_) => ChatProvider(),
          update: (context, auth, previous) {
            final provider = previous ?? ChatProvider();
            if (auth.isAuthenticated &&
                auth.currentUser != null) {
              provider.initialize(
                auth.currentUser!.id,
                auth.currentUser!.role,
              );
            }
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<HealthRecordProvider, AIAlertProvider>(
          create: (context) => AIAlertProvider(context.read<HealthRecordProvider>()),
          update: (context, hr, previous) => (previous ?? AIAlertProvider(hr))..update(hr),
        ),
        ChangeNotifierProxyProvider2<AuthProvider, ProfileProvider, AuditLogProvider>(
          create: (context) => AuditLogProvider(
            context.read<AuthProvider>(),
            context.read<ProfileProvider>(),
          ),
          update: (context, auth, profile, previous) =>
              previous ?? AuditLogProvider(auth, profile),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp.router(
            title: 'Healthy Care AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              return AppLockOverlay(child: child!);
            },
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ar', ''), // Arabic
              Locale('en', ''), // English
            ],
            locale: settings.locale,
          );
        },
      ),
    );
  }
}
