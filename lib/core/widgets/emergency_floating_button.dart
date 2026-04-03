import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class EmergencyFloatingButton extends StatefulWidget {
  const EmergencyFloatingButton({super.key});

  @override
  State<EmergencyFloatingButton> createState() => _EmergencyFloatingButtonState();
}

class _EmergencyFloatingButtonState extends State<EmergencyFloatingButton> with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;
  Offset _offset = Offset.zero;
  
  late AnimationController _animationController;
  late Animation<Offset> _animation;

  ModalRoute? _route;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 300)
    );
    
    _animationController.addListener(() {
      _offset = _animation.value;
      _overlayEntry?.markNeedsBuild();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = MediaQuery.of(context).size;
      // Initialize position at bottom right corner
      _offset = Offset(size.width - 130, size.height - 150);
      _route = ModalRoute.of(context);
      _showOverlay();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hideOverlay();
    super.dispose();
  }

  void _showOverlay() {
    if (_overlayEntry != null) return;
    
    _overlayEntry = OverlayEntry(
      builder: (context) {
        // Read secondaryAnimation to fade out when another route is pushed on top
        final secondaryAnimationValue = _route?.secondaryAnimation?.value ?? 0.0;
        final opacity = (1.0 - secondaryAnimationValue).clamp(0.0, 1.0);
        
        // Hide completely to block taps and render cycles when covered
        if (opacity == 0.0) return const SizedBox.shrink();

        final size = MediaQuery.of(context).size;

        return Positioned(
          left: _offset.dx,
          top: _offset.dy,
          child: Opacity(
            opacity: opacity,
            child: IgnorePointer(
              ignoring: opacity < 1.0, // Prevent clicks during screen transitions
              child: GestureDetector(
                onPanUpdate: (details) {
                  _offset += details.delta;
                  _overlayEntry?.markNeedsBuild();
                },
                onPanEnd: (details) {
                  _snapToEdge(size, details.velocity.pixelsPerSecond);
                },
                child: Material(
                  color: Colors.transparent,
                  child: FloatingActionButton.extended(
                    heroTag: null, // Set to null to avoid Hero animation conflicts between routes
                    onPressed: () {
                      context.push('/emergency_summary');
                    },
                    backgroundColor: AppTheme.softCrimson,
                    foregroundColor: Colors.white,
                    elevation: 8, // Higher elevation for floating effect
                    icon: const Icon(Icons.warning_amber_rounded, size: 28),
                    label: const Text(
                      'طوارئ',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    Overlay.of(context).insert(_overlayEntry!);
    
    // Rebuild the overlay smoothly when the route animation changes
    _route?.secondaryAnimation?.addListener(_routeAnimationListener);
  }
  
  void _routeAnimationListener() {
    _overlayEntry?.markNeedsBuild();
  }

  void _hideOverlay() {
    _route?.secondaryAnimation?.removeListener(_routeAnimationListener);
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _snapToEdge(Size size, Offset velocity) {
    double endX;
    
    // Button approximate dimensions
    const double btnWidth = 120;
    const double btnHeight = 56;
    
    // Snap horizontally to the nearest edge
    if (_offset.dx + (btnWidth / 2) > size.width / 2) {
      endX = size.width - btnWidth - 16; 
    } else {
      endX = 16; 
    }
    
    // Keep it within vertical bounds (accounting for SafeArea and screen cutoffs)
    double endY = _offset.dy.clamp(
      MediaQuery.of(context).padding.top + 16, 
      size.height - btnHeight - 100
    );

    _animation = Tween<Offset>(
      begin: _offset,
      end: Offset(endX, endY),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack, // Gives a nice bouncy effect when snapping
    ));
    
    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // Return empty widget because rendering happens down in the Overlay.
    // This allows it to break out of the Scaffold.floatingActionButton constraints natively!
    return const SizedBox.shrink();
  }
}
