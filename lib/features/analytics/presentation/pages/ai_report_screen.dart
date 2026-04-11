import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/rendering.dart';
import '../../providers/ai_report_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';

class AiReportScreen extends StatefulWidget {
  const AiReportScreen({super.key});

  @override
  State<AiReportScreen> createState() => _AiReportScreenState();
}

class _AiReportScreenState extends State<AiReportScreen> {
  String _selectedMeasurementType = 'الكل'; // Options: 'الكل', 'ضغط الدم', 'السكر'
  String _selectedTimeRange = 'شهري';     // Options: 'أسبوعي', 'شهري', 'سنوي'

  final GlobalKey _bpChartKey = GlobalKey();
  final GlobalKey _sugarChartKey = GlobalKey();

  Future<Uint8List?> _captureWidget(GlobalKey key) async {
    try {
      if (key.currentContext == null) return null;
      RenderRepaintBoundary boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'التقرير التحليلي الشامل',
      ),
      body: Consumer3<AiReportProvider, MeasurementsProvider, HealthRecordProvider>(
        builder: (context, aiProvider, measurementsProvider, healthProvider, child) {
          final allMeasurements = measurementsProvider.allMeasurements;
          final profile = context.read<ProfileProvider>().currentProfile;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDisclaimerBanner(context),
                const SizedBox(height: 16),
                _buildUpdateInfo(context, aiProvider.lastAnalysisDate),
                const SizedBox(height: 24),
                _buildAIAssessmentText(context, aiProvider.aiNotes),
                const SizedBox(height: 24),
                _buildFilters(context),
                const SizedBox(height: 24),
                _buildAveragesSection(context, allMeasurements),
                const SizedBox(height: 24),
                _buildTrendCharts(context, allMeasurements),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () async {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('جارِ تحضير التقرير...')),
                    );
                    
                    // Small delay to ensure snackbar rendering doesn't interfere
                    await Future.delayed(const Duration(milliseconds: 100));

                    Uint8List? bpBytes;
                    Uint8List? sugarBytes;
                    
                    if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'ضغط الدم') {
                      bpBytes = await _captureWidget(_bpChartKey);
                    }
                    if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'السكر') {
                      sugarBytes = await _captureWidget(_sugarChartKey);
                    }
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      context.push('/ai_report_pdf_preview', extra: {
                        'bpBytes': bpBytes,
                        'sugarBytes': sugarBytes,
                        'aiNotes': aiProvider.aiNotes,
                        'timeRange': _selectedTimeRange,
                        'measurementType': _selectedMeasurementType,
                        'allMeasurements': allMeasurements,
                        'profile': profile,
                        'diagnoses': healthProvider.getRecords('diagnoses'),
                        'medications': healthProvider.getRecords('medications'),
                        'vaccinations': healthProvider.getRecords('vaccinations'),
                        'allergies': healthProvider.getRecords('allergies'),
                        'surgeries': healthProvider.getRecords('surgeries'),
                        'visits': healthProvider.getRecords('visits'),
                      });
                    }
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('تصدير التقرير (PDF)'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDisclaimerBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'هذا التحليل يتم توليده بواسطة خوارزميات آلية ولا يغني بأي حال عن الاستشارة الطبية المتخصصة.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[800],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateInfo(BuildContext context, DateTime? lastDate) {
    String dateStr = 'غير متوفر';
    if (lastDate != null) {
      final hour = lastDate.hour;
      final minute = lastDate.minute.toString().padLeft(2, '0');
      final amPm = hour >= 12 ? 'مساءً' : 'صباحاً';
      final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      dateStr = '${lastDate.year}-${lastDate.month.toString().padLeft(2, '0')}-${lastDate.day.toString().padLeft(2, '0')} ${hour12.toString().padLeft(2, '0')}:$minute $amPm';
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.azureBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'آخر تحليل للبيانات:',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            dateStr,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.azureBlue,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIAssessmentText(BuildContext context, String aiNotes) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insights, color: AppTheme.azureBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ملاحظات وتفسيرات الذكاء الاصطناعي',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Text(
            aiNotes,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: AppTheme.azureBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تصفية البيانات',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedMeasurementType,
                  decoration: InputDecoration(
                    labelText: 'نوع القياس',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ['الكل', 'ضغط الدم', 'السكر'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      if (newValue != null) _selectedMeasurementType = newValue;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedTimeRange,
                  decoration: InputDecoration(
                    labelText: 'المدة الزمنية',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ['أسبوعي', 'شهري', 'سنوي'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      if (newValue != null) _selectedTimeRange = newValue;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper methodologies for filtering and averages
  List<BiometricReadingModel> _getFilteredMeasurements(List<BiometricReadingModel> allMeasurements) {
    final now = DateTime.now();
    DateTime startDate;

    if (_selectedTimeRange == 'أسبوعي') {
      startDate = now.subtract(const Duration(days: 7));
    } else if (_selectedTimeRange == 'شهري') {
      startDate = now.subtract(const Duration(days: 30));
    } else {
      startDate = now.subtract(const Duration(days: 365));
    }

    return allMeasurements.where((m) {
      final mDate = m['timestamp'] as DateTime;
      if (mDate.isBefore(startDate)) return false;

      if (_selectedMeasurementType != 'الكل') {
        if (m.type != _selectedMeasurementType) return false;
      }
      return true;
    }).toList();
  }

  Widget _buildAveragesSection(BuildContext context, List<BiometricReadingModel> allMeasurements) {
    final filtered = _getFilteredMeasurements(allMeasurements);
    
    int bpCount = 0;
    int sysSum = 0;
    int diaSum = 0;

    int sugarCount = 0;
    int sugarSum = 0;

    for (var m in filtered) {
      if (m.type == 'ضغط الدم') {
        final val = m.value.toString().replaceAll(' mmHg', '').split('/');
        if (val.length == 2) {
          sysSum += int.tryParse(val[0].trim()) ?? 0;
          diaSum += int.tryParse(val[1].trim()) ?? 0;
          bpCount++;
        }
      } else if (m.type == 'السكر') {
        final val = m.value.toString().replaceAll(' mg/dL', '').trim();
        sugarSum += int.tryParse(val) ?? 0;
        sugarCount++;
      }
    }

    String bpAvgStr = bpCount > 0 ? '${(sysSum / bpCount).round()}/${(diaSum / bpCount).round()}' : '--/--';
    String sugarAvgStr = sugarCount > 0 ? '${(sugarSum / sugarCount).round()} mg/dL' : '-- mg/dL';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'متوسط القياسات (الفترة المحددة: $_selectedTimeRange)',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'ضغط الدم')
              Expanded(
                child: _buildAverageCard(context, 'ضغط الدم\n(mmHg)', bpAvgStr, Icons.favorite, AppTheme.softCrimson),
              ),
            if (_selectedMeasurementType == 'الكل')
              const SizedBox(width: 16),
            if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'السكر')
              Expanded(
                child: _buildAverageCard(context, 'السكر\n(mg/dL)', sugarAvgStr, Icons.water_drop, Colors.blueAccent),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAverageCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return MedicalCard(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.subtitleColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 22,
                  color: AppTheme.azureBlue,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCharts(BuildContext context, List<BiometricReadingModel> allMeasurements) {
    final filtered = _getFilteredMeasurements(allMeasurements);
    filtered.sort((a, b) => (a['timestamp'] as DateTime).compareTo(b['timestamp'] as DateTime));

    final bpMeasurements = filtered.where((m) => m.type == 'ضغط الدم').toList();
    final sugarMeasurements = filtered.where((m) => m.type == 'السكر').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الرسوم البيانية للمؤشرات ($_selectedTimeRange)',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 16),
        if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'ضغط الدم') ...[
          _buildBpChart(context, bpMeasurements),
          const SizedBox(height: 16),
        ],
        if (_selectedMeasurementType == 'الكل' || _selectedMeasurementType == 'السكر')
          RepaintBoundary(
            key: _sugarChartKey,
            child: _buildSugarChart(context, sugarMeasurements),
          ),
      ],
    );
  }

  Widget _buildBpChart(BuildContext context, List<BiometricReadingModel> data) {
    if (data.isEmpty) {
      return _buildEmptyChart(context, 'ضغط الدم');
    }

    List<FlSpot> sysSpots = [];
    List<FlSpot> diaSpots = [];

    for (int i = 0; i < data.length; i++) {
      final val = data[i]['value'].toString().replaceAll(' mmHg', '').split('/');
      if (val.length == 2) {
        double sys = double.tryParse(val[0].trim()) ?? 0;
        double dia = double.tryParse(val[1].trim()) ?? 0;
        sysSpots.add(FlSpot(i.toDouble(), sys));
        diaSpots.add(FlSpot(i.toDouble(), dia));
      }
    }

    return RepaintBoundary(
      key: _bpChartKey,
      child: MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'اتجاهات ضغط الدم (الانقباضي والانبساطي)',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < data.length) {
                          DateTime dt = data[index]['timestamp'] as DateTime;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              '${dt.day}/${dt.month}',
                              style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: sysSpots,
                    isCurved: true,
                    color: AppTheme.softCrimson,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                  ),
                  LineChartBarData(
                    spots: diaSpots,
                    isCurved: true,
                    color: Colors.orange,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('الانقباضي', AppTheme.softCrimson),
              const SizedBox(width: 16),
              _buildLegendItem('الانبساطي', Colors.orange),
            ],
          )
        ],
      ),
      ),
    );
  }

  Widget _buildSugarChart(BuildContext context, List<BiometricReadingModel> data) {
    if (data.isEmpty) {
      return _buildEmptyChart(context, 'مستوى السكر');
    }

    List<FlSpot> spots = [];

    for (int i = 0; i < data.length; i++) {
      final val = data[i]['value'].toString().replaceAll(' mg/dL', '').trim();
      double sugar = double.tryParse(val) ?? 0;
      spots.add(FlSpot(i.toDouble(), sugar));
    }

    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'اتجاهات مستوى السكر في الدم',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < data.length) {
                          DateTime dt = data[index]['timestamp'] as DateTime;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              '${dt.day}/${dt.month}',
                              style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: Colors.blueAccent,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.blueAccent.withValues(alpha: 0.1),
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

  Widget _buildEmptyChart(BuildContext context, String title) {
    return MedicalCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'اتجاهات $title',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'لا توجد بيانات كافية للفترة المحددة',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.subtitleColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
