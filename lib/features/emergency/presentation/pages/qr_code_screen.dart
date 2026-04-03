import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class QRCodeScreen extends StatefulWidget {
  const QRCodeScreen({super.key});

  @override
  State<QRCodeScreen> createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  bool _shareLocation = false;
  int _remainingSeconds = 1800; // 30 minutes
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  String get _formattedTime {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('رمز الاستجابة السريعة'), // QR Code
        backgroundColor: AppTheme.softCrimson,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'يرجى من فرق الطوارئ مسح هذا الرمز للوصول إلى الملخص الطبي.', // Instruction for emergency teams
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildQRDisplay(context),
            const SizedBox(height: 32),
            _buildLocationToggle(context),
          ],
        ),
      ),
    );
  }

  Widget _buildQRDisplay(BuildContext context) {
    // Medical information to be encoded in the QR code
    String qrData = '''معلومات الطوارئ الطبية
--------------------
فصيلة الدم: O+
الحساسية: البنسلين (مهدد للحياة)، الفول السوداني
التاريخ الطبي: ارتفاع ضغط الدم، السكري من النوع الثاني
جهات الاتصال: https://healthcare-ai.app/emg/12345''';

    if (_shareLocation) {
      // Dummy coordinates used for simulation purposes until real GPS is connected
      qrData += '\nالموقع الجغرافي: https://maps.google.com/?q=24.7136,46.6753';
    }

    return MedicalCard(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200.0,
              backgroundColor: Colors.white,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
            ),
          ),
          const SizedBox(height: 24),
          // Code validity indicator (visual)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('صلاحية الرمز', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    _formattedTime,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _remainingSeconds > 300 ? AppTheme.emeraldGreen : AppTheme.softCrimson, // Changes to red as it expires
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _remainingSeconds / 1800.0, // Remaining progress
                  backgroundColor: Colors.grey,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _remainingSeconds > 300 ? AppTheme.emeraldGreen : AppTheme.softCrimson,
                  ),
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationToggle(BuildContext context) {
    return MedicalCard(
      child: SwitchListTile(
        title: const Text(
          'تضمين الموقع الجغرافي الحالي', // Embed current geographic location
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text(
          'تضمين موقعك مشفراً داخل رمز الاستجابة السريعة لمساعدة فرق الاستجابة في تحديد موقعك.',
          style: TextStyle(fontSize: 12),
        ),
        value: _shareLocation,
        activeColor: AppTheme.azureBlue,
        onChanged: (value) {
          setState(() {
            _shareLocation = value;
          });
          if (value) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم تحديث رمز الاستجابة لتضمين الموقع')),
            );
          }
        },
      ),
    );
  }
}
