import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ai_alert_provider.dart';
import '../routing/app_router.dart';
import 'ai_alert_dialog.dart';

class AIAlertListener extends StatefulWidget {
  final Widget child;

  const AIAlertListener({
    super.key,
    required this.child,
  });

  @override
  State<AIAlertListener> createState() => _AIAlertListenerState();
}

class _AIAlertListenerState extends State<AIAlertListener> {
  @override
  void initState() {
    super.initState();
    // Listen to AIAlertProvider at the root level
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AIAlertProvider>().addListener(_handleAlert);
    });
  }

  void _handleAlert() {
    final provider = context.read<AIAlertProvider>();
    final pendingInsight = provider.latestPendingAlert;

    if (pendingInsight != null) {
      // Use the global navigatorKey from AppRouter to show the dialog
      // regardless of the current context
      final navContext = AppRouter.rootNavigatorKey.currentContext;
      
      if (navContext != null) {
        showDialog(
          context: navContext,
          barrierDismissible: false, // Force attention
          builder: (ctx) => AIAlertDialog(
            insight: pendingInsight,
            onDismiss: () => provider.clearAlert(),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    // Note: In a real app, you might want to remove the listener 
    // but since this is root level, it lasts for the app lifecycle.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
