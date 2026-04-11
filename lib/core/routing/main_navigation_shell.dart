import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_alert_listener.dart';
import '../widgets/global_notification_listener.dart';

class MainNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationShell({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return GlobalNotificationListener(
      child: Scaffold(
        extendBody: true,
        body: AIAlertListener(child: navigationShell),
        // The BottomNavBar is now persistent across all branches!
        bottomNavigationBar: Material(
          color: Colors.transparent,
          elevation: 0,
          child: BottomNavBar(
            currentIndex: navigationShell.currentIndex,
            onTap: (index) => _onTap(context, index),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
