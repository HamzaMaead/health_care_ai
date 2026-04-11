import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MedicalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;

  const MedicalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color ?? Theme.of(context).cardTheme.color,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppTheme.azureBlue.withValues(alpha: 0.1),
        highlightColor: AppTheme.azureBlue.withValues(alpha: 0.05),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
