import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../theme/app_theme.dart';

// Helper to define the complex notched path
Path _getNotchedPath(Size size) {
  final path = Path();
  final double center = size.width / 2;
  // Radius of the notch to perfectly cradle a 60-pixel button (R=30)
  final double notchRadius = 36.0;

  path.moveTo(0, 24);
  path.quadraticBezierTo(0, 0, 24, 0);

  // Line to left of notch
  path.lineTo(center - notchRadius - 14, 0);

  // Curve down into the notch smoothly
  path.quadraticBezierTo(center - notchRadius, 0, center - notchRadius, 12);

  // The notch arc (perfect semi-circle cut)
  path.arcToPoint(
    Offset(center + notchRadius, 12),
    radius: Radius.circular(notchRadius),
    clockwise: false,
  );

  // Curve back up smoothly
  path.quadraticBezierTo(center + notchRadius, 0, center + notchRadius + 14, 0);

  // Flat line to top-right
  path.lineTo(size.width - 24, 0);
  path.quadraticBezierTo(size.width, 0, size.width, 24);

  // Right edge to bottom-right
  path.lineTo(size.width, size.height - 24);
  path.quadraticBezierTo(size.width, size.height, size.width - 24, size.height);

  // Bottom edge to bottom-left
  path.lineTo(24, size.height);
  path.quadraticBezierTo(0, size.height, 0, size.height - 24);
  path.close();

  return path;
}

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({super.key, required this.currentIndex});

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/health_record');
        break;
      case 2:
        context.go('/history');
        break;
      case 3:
        context.go('/reminders');
        break;
      case 4:
        context.go('/ai_analytics_tab');
        break;
      default:
        break;
    }
  }

  void _showRadialMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6), // Darkens background
      barrierDismissible: true,
      barrierLabel: 'Close Menu',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return _RadialAnimatedMenu(currentIndex: currentIndex);
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 8 * anim1.value,
            sigmaY: 8 * anim1.value,
          ),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent, // Completely transparent container
      child: SafeArea(
        child: Container(
          height:
              120, // Taller space to fit vertical layout and floating button
          padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              // The Transparent Glass Notched Bar
              SizedBox(
                height: 75,
                width: double.infinity,
                child: ClipPath(
                  clipper: NotchedBarClipper(),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: CustomPaint(
                      painter: NotchedBarPainter(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildNavItem(
                              context,
                              icon: Icons.home_rounded,
                              label: 'الرئيسية',
                              index: 0,
                            ),
                            _buildNavItem(
                              context,
                              icon: Icons.auto_stories_rounded,
                              label: 'السجل',
                              index: 1,
                            ),

                            // Empty space for the notch to cradle the center button
                            const SizedBox(width: 50),

                            _buildNavItem(
                              context,
                              icon: Icons.notifications_active_rounded,
                              label: 'التذكيرات',
                              index: 3,
                            ),
                            _buildNavItem(
                              context,
                              icon: Icons.psychology_rounded,
                              label: 'التحليلات',
                              index: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // The Elevated Center Button Over the Notch
              Positioned(
                top:
                    3, // Perfectly aligns the center of the button with the top edge of the bar
                child: _buildCenterButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(context, index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.azureBlue.withOpacity(0.15)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? AppTheme.azureBlue
                    : AppTheme.subtitleColor.withOpacity(0.8),
                size: 24, // Optimized size
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.azureBlue
                    : AppTheme.subtitleColor.withOpacity(0.8),
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showRadialMenu(context),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.azureBlue, Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.azureBlue.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 3,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}

// Clipper for the Blur filter
class NotchedBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _getNotchedPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// Painter for the curved glass notched bar
class NotchedBarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = _getNotchedPath(size);

    final paint = Paint()
      ..color = AppTheme.pureWhite
          .withOpacity(0.15) // Highly transparent glass body
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = AppTheme.azureBlue.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);

    // Draw shadow just outside the path
    canvas.drawPath(path.shift(const Offset(0, 4)), shadowPaint);

    // Draw highly transparent bar
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Tree Fan / Radial Animation Dialog
class _RadialAnimatedMenu extends StatefulWidget {
  final int currentIndex;
  const _RadialAnimatedMenu({required this.currentIndex});

  @override
  State<_RadialAnimatedMenu> createState() => _RadialAnimatedMenuState();
}

class _RadialAnimatedMenuState extends State<_RadialAnimatedMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    // Central button rotates to exactly 45 degrees (1/8 turn) to form an 'x' perfectly from '+'
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.125).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _closeAndNavigate(String route, int targetIndex) {
    _controller.reverse().then((_) {
      if (mounted) {
        Navigator.pop(context); // close dialog
        if (widget.currentIndex != targetIndex) {
          context.go(route);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color.fromARGB(0, 0, 0, 0),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Dismiss on tap outside
          Positioned.fill(
            child: GestureDetector(
              onTap: () =>
                  _controller.reverse().then((_) => Navigator.pop(context)),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Anchor box centered at the precise bottom to overlap perfectly
          Positioned(
            bottom: 40, // Simulated exact placement relative to screen
            child: SafeArea(
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Radial Option 1 (Left ~ 205 degrees) -> (205 * pi / 180 = 3.57 radians)
                  _buildRadialOption(
                    angle: 3.57,
                    icon: Icons.assessment_rounded,
                    label: 'القياسات',
                    route: '/history',
                    index: 2,
                    color: AppTheme.azureBlue,
                  ),
                  // Radial Option 2 (Top ~ 270 degrees) -> (270 * pi / 180 = 4.71 radians)
                  _buildRadialOption(
                    angle: 4.71,
                    icon: Icons.health_and_safety_rounded,
                    label: 'السجل',
                    route: '/health_record',
                    index: 1,
                    color: AppTheme.emeraldGreen,
                  ),
                  // Radial Option 3 (Right ~ 335 degrees) -> (335 * pi / 180 = 5.84 radians)
                  _buildRadialOption(
                    angle: 5.84,
                    icon: Icons.notifications_active_rounded,
                    label: 'تذكير',
                    route: '/reminders',
                    index: 3,
                    color: AppTheme.softCrimson,
                  ),

                  // Central Rotating Button (Identical to main button!)
                  RotationTransition(
                    turns: _rotationAnimation,
                    child: GestureDetector(
                      onTap: () => _controller.reverse().then(
                        (_) => Navigator.pop(context),
                      ),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.azureBlue, Color(0xFF42A5F5)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.azureBlue.withOpacity(0.4),
                              blurRadius: 15,
                              spreadRadius: 3,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadialOption({
    required double angle, // radians
    required IconData icon,
    required String label,
    required String route,
    required int index,
    required Color color,
  }) {
    final double radius = 110.0; // Distance of the options from the center

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Pop outward radially based on animation scale
        final currentRadius = radius * _scaleAnimation.value;
        final x = currentRadius * math.cos(angle);
        final y = currentRadius * math.sin(angle);

        return Transform.translate(
          offset: Offset(x, y),
          child: Opacity(
            opacity: _controller.value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: () => _closeAndNavigate(route, index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.pureWhite.withOpacity(0.85),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppTheme.textColor.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
