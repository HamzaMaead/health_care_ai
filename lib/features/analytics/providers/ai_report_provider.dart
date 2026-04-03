import 'package:flutter/material.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/alerts_provider.dart';

class AiReportProvider extends ChangeNotifier {
  final MeasurementsProvider measurementsProvider;
  final AlertsProvider alertsProvider;

  DateTime? lastAnalysisDate;
  String aiNotes = 'جاري التحليل...';
  String recentSummary = '';
  
  bool _isGenerating = false;

  AiReportProvider({
    required this.measurementsProvider,
    required this.alertsProvider,
  }) {
    _safeGenerate();
  }

  void update(MeasurementsProvider measurements, AlertsProvider alerts) {
    _safeGenerate();
  }

  void _safeGenerate() {
    if (_isGenerating) return;
    _isGenerating = true;
    Future.microtask(() {
      generateReport();
      _isGenerating = false;
    });
  }

  void generateReport() {
    final now = DateTime.now();
    final oneMonthAgo = now.subtract(const Duration(days: 30));
    
    // allMeasurements returns List<BiometricReadingModel> — use typed access
    final measurements = measurementsProvider.allMeasurements.where((m) {
      return m.timestamp.isAfter(oneMonthAgo);
    }).toList();

    int countBp = 0;
    int sumSys = 0;
    int sumDia = 0;

    int countSugar = 0;
    int sumSugar = 0;

    for (var m in measurements) {
      if (m.type == 'ضغط الدم') {
        final val = m.value.toString().replaceAll(' mmHg', '').split('/');
        if (val.length == 2) {
          sumSys += int.tryParse(val[0].trim()) ?? 0;
          sumDia += int.tryParse(val[1].trim()) ?? 0;
          countBp++;
        }
      } else if (m.type == 'السكر') {
        final val = m.value.toString().replaceAll(' mg/dL', '').trim();
        sumSugar += int.tryParse(val) ?? 0;
        countSugar++;
      }
    }

    int avgSys = countBp > 0 ? (sumSys / countBp).round() : 0;
    int avgDia = countBp > 0 ? (sumDia / countBp).round() : 0;
    int avgSugar = countSugar > 0 ? (sumSugar / countSugar).round() : 0;

    bool hasRisk = false;
    String riskTitle = '';

    // Risk condition logic
    if (avgSys > 140 || avgDia > 90) {
      hasRisk = true;
      riskTitle = 'تحذير خطر: متوسط ضغط الدم مرتفع جداً ($avgSys/$avgDia)';
    } else if (avgSugar > 200) {
      hasRisk = true;
      riskTitle = 'تحذير خطر: متوسط السكر في الدم مرتفع جداً ($avgSugar)';
    }

    if (hasRisk) {
      // allAlerts stores 'date' key (as DateTime), not 'timestamp'
      final alertExists = alertsProvider.allAlerts.any((a) {
        try {
          final aDate = a['date'] is DateTime
              ? a['date'] as DateTime
              : DateTime.tryParse(a['date']?.toString() ?? '');
          if (aDate == null) return false;
          final isSameDay = aDate.year == now.year && aDate.month == now.month && aDate.day == now.day;
          return (a['title'] ?? a['type']) == riskTitle && isSameDay;
        } catch (_) {
          return false;
        }
      });

      if (!alertExists) {
        alertsProvider.addAlert(
          title: riskTitle,
          date: now,
          severity: 'High',
          summary: 'تجاوز في المؤشرات الحيوية خلال الفترة الأخيرة يتطلب تدخلاً عاجلاً.',
          explanation: 'الذكاء الاصطناعي اكتشف نمطاً غير معتاد وارتفاعاً مستمراً في متوسطات القياسات مقارنة بالمعدلات الطبيعية، مما يشير إلى مخاطر صحية محتملة.',
          action: 'يُنصح بشدة بمراجعة الطبيب المختص لإعادة تقييم الخطة العلاجية وإجراء الفحوصات اللازمة بصفة عاجلة.',
        );
      }
    }

    // Generate predictive analytical summary 6-8 lines
    String healthStatus = hasRisk 
        ? 'بناءً على تحليل بيانات الشهر الماضي، توجد مؤشرات في القياسات الحيوية تتطلب الانتباه الفوري لأنها تخطت المعدل الطبيعي الآمن.'
        : 'يُظهر التقييم الشامل للقياسات الخاصة بك على مدار الشهر الماضي استقراراً عاماً في المؤشرات الحيوية وضمن النطاقات الطبيعية نسبياً.';
    
    String trends = 'اتجاهات الحالة الحالية:\n';
    if (avgSys > 0 && avgDia > 0) {
      trends += '• متوسط ضغط الدم بلغ $avgSys/$avgDia.\n';
    }
    if (avgSugar > 0) {
      trends += '• متوسط مستوى السكر كان $avgSugar.\n';
    }
    if (countBp == 0 && countSugar == 0) {
      trends += '• لا توجد قياسات كافية لضغط الدم أو السكر خلال الشهر الماضي.\n';
    }

    String prediction = hasRisk
        ? 'التنبؤات المستقبلية: الاستمرار بهذه المعدلات المرتفعة قد يزيد من مخاطر حدوث مضاعفات صحية خطيرة في المستقبل القريب. يُنصح بشدة بمراجعة الطبيب المختص لإعادة تقييم الخطة العلاجية، مع ضرورة الالتزام بتعديل نمط الحياة والنظام الغذائي بشكل عاجل لخفض المتوسطات.'
        : 'التنبؤات المستقبلية: من المتوقع استمرار هذا الاستقرار الإيجابي للحالة الصحية في حال الاستمرار بالالتزام بالروتين الصحي الحالي. استمر في مراقبة نشاطك البدني وحافظ على نظامك الغذائي المتوازن لضمان الحفاظ على أفضل النتائج الصحية المستقبلية وتجنب الانتكاسات.';

    lastAnalysisDate = now;
    aiNotes = '$healthStatus\n\n$trends\n$prediction';
    recentSummary = '$healthStatus\n$prediction';

    notifyListeners();
  }
}
