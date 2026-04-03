import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';

class EmergencyAccessCodeScreen extends StatefulWidget {
  const EmergencyAccessCodeScreen({super.key});

  @override
  State<EmergencyAccessCodeScreen> createState() => _EmergencyAccessCodeScreenState();
}

class _EmergencyAccessCodeScreenState extends State<EmergencyAccessCodeScreen> {
  int _remainingSeconds = 1800; // 30 minutes
  Timer? _timer;
  String _currentCode = '';

  @override
  void initState() {
    super.initState();
    _generateNewCode(showSnackbar: false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateNewCode({bool showSnackbar = true}) {
    // Generate a random 6-digit number formatted as XXX-XXX
    final random = Random();
    final part1 = random.nextInt(900) + 100; // 100-999
    final part2 = random.nextInt(900) + 100; // 100-999
    
    setState(() {
      _currentCode = '$part1-$part2';
      _remainingSeconds = 1800;
    });

    _timer?.cancel();
    _startTimer();

    if (showSnackbar) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء رمز جديد وإلغاء القديم')), // Code regenerated
      );
    }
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
        title: const Text('رمز الوصول الطارئ'), // Emergency Access Code
        backgroundColor: AppTheme.softCrimson,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'استخدم هذا الرمز لمنح فرق الطوارئ حق الوصول المؤقت فقط (للقراءة) لملخصك الطبي.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildCodeDisplay(context),
            const SizedBox(height: 32),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeDisplay(BuildContext context) {
    return MedicalCard(
      child: Column(
        children: [
          const Text(
            'رمز الوصول المؤقت',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.azureBlue.withOpacity(0.3), width: 2),
            ),
            child: Text(
              _currentCode,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
                color: AppTheme.azureBlue,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer, 
                color: _remainingSeconds > 300 ? AppTheme.softCrimson : AppTheme.softCrimson
              ), // Always red based on image, or change if needed
              const SizedBox(width: 8),
              Text(
                'ينتهي صلاحية الرمز خلال: $_formattedTime', // Expires in 29:59
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.softCrimson,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: AppTheme.azureBlue,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.refresh),
          label: const Text('إنشاء رمز جديد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), // Regenerate Code
          onPressed: () {
            _generateNewCode();
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: AppTheme.azureBlue,
            side: const BorderSide(color: AppTheme.azureBlue),
          ),
          icon: const Icon(Icons.qr_code_2),
          label: const Text('عرض رمز الاستجابة السريعة (QR)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), // Show QR
          onPressed: () {
            context.push('/emergency_qr');
          },
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: AppTheme.azureBlue,
          ),
          icon: const Icon(Icons.share),
          label: const Text('مشاركة الرمز مع جهة اتصال طوارئ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          onPressed: () {
            _showShareWarning(context);
          },
        ),
      ],
    );
  }

  void _showShareWarning(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('مشاركة رمز الوصول'),
          content: const Text(
            'تحذير: مشاركة هذا الرمز يمنح المستلم حق الوصول الكامل لقراءة ملخصك الطبي للطوارئ. هل تريد المتابعة وإرسال رسالة نصية؟'
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue, foregroundColor: Colors.white),
              onPressed: () async {
                Navigator.pop(context);
                final String message = 'رمز الوصول الطبي للطوارئ الخاص بي هو: $_currentCode\nموقعي الحالي: https://maps.google.com/?q=24.7136,46.6753\nالرجاء المساعدة!';
                final Uri smsUri = Uri(
                  scheme: 'sms',
                  queryParameters: <String, String>{
                    'body': message,
                  },
                );
                if (await canLaunchUrl(smsUri)) {
                  await launchUrl(smsUri);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('لا يمكن فتح تطبيق الرسائل النصية')),
                    );
                  }
                }
              },
              child: const Text('مشاركة'),
            ),
          ],
        );
      },
    );
  }
}
