import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/utils/app_logger.dart';

class DoctorScannerScreen extends StatefulWidget {
  const DoctorScannerScreen({super.key});

  @override
  State<DoctorScannerScreen> createState() => _DoctorScannerScreenState();
}

class _DoctorScannerScreenState extends State<DoctorScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  late MobileScannerController _scannerController;
  bool _isScanSuccessful = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  /// Extracts the raw token from the scanned data.
  ///
  /// Handles two formats:
  ///   1. Full URL: `https://hcai.app/share?token=XYZ`  → extracts `XYZ`
  ///   2. Raw token: `XYZ`                               → used directly
  String? _extractToken(String rawValue) {
    final trimmed = rawValue.trim();
    // Try to parse as a URL and extract the token query parameter
    try {
      final uri = Uri.parse(trimmed);
      if (uri.queryParameters.containsKey('token')) {
        final token = uri.queryParameters['token'];
        if (token != null && token.isNotEmpty) return token;
      }
    } catch (_) {
      // Not a valid URL, fall through
    }
    // If not a URL (or URL has no token param), treat the whole value as the token
    return trimmed.isNotEmpty ? trimmed : null;
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isScanSuccessful || !mounted) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? rawValue = barcodes.first.rawValue;
      final String? token = rawValue != null ? _extractToken(rawValue) : null;

      if (token != null) {
        setState(() {
          _isScanSuccessful = true;
        });

        // 1. Stop camera before navigating to avoid resource contention
        try {
          await _scannerController.stop();
        } catch (e) {
          AppLogger.error('Failed to stop camera gracefully', e);
        }

        // 2. Navigate using the extracted token as a path parameter
        if (mounted) {
          AppLogger.info('QR token extracted: $token');
          
          // Logic: If token starts with 'prof_', it's a direct profile ID (Emergency)
          // We can handle this by navigating to a dedicated emergency route or 
          // just passing it to the shared view which will now handle it.
          context.pushReplacement('/share/$token');
        }
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Header similar to the image
              const Icon(
                Icons.qr_code_scanner,
                size: 40,
                color:
                    Color(0xFF1A73E8), // Google blue color matching the image
              ),
              const SizedBox(height: 16),
              const Text(
                'مسح رمز الاستجابة السريعة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'الوصول لبيانات المريض من خلال مسح رمزه',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 60),
              // The grey camera preview square
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: MediaQuery.of(context).size.width * 0.8,
                      decoration: BoxDecoration(
                        color: const Color(
                            0xFFC7C7C7), // Grey shade matching the image
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _isScanSuccessful
                          ? const Center(
                              child: Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 64,
                              ),
                            )
                          : MobileScanner(
                              controller: _scannerController,
                              onDetect: _onDetect,
                              errorBuilder: (context, error, child) {
                                return const Center(
                                  child: Text(
                                    'عذراً، تعذر الوصول إلى الكاميرا',
                                    style: TextStyle(color: Colors.red),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              },
                            ),
                    ),
                    // Inner scanning overlay frame
                    if (!_isScanSuccessful)
                      Container(
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.width * 0.8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white,
                            width: 4,
                          ),
                        ),
                      ),
                    // Scanning line overlay
                    if (!_isScanSuccessful)
                      Positioned(
                        top: MediaQuery.of(context).size.width * 0.04,
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.width * 0.8,
                        child: AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            return Stack(
                              children: [
                                Positioned(
                                  top: _animation.value *
                                      (MediaQuery.of(context).size.width * 0.8 -
                                          20),
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 3,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.blueAccent,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blueAccent
                                              .withValues(alpha: 0.6),
                                          blurRadius: 10,
                                          spreadRadius: 4,
                                        ),
                                      ],
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'سيتم قراءة البيانات المصرح بها فقط',
                  style: TextStyle(color: Colors.black45, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
