import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/bottom_nav_bar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import 'add_reading_screen.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';
import '../../../../core/services/pdf_export_service.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../analytics/providers/ai_insights_provider.dart';
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'الكل';
  String _selectedTimeRange = 'شهر';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('السجل والتحليلات', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () {
            try {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            } catch (e) {
              // Fallback if go_router throws 'There is nothing to pop'
              context.go('/');
            }
          },
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.azureBlue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.azureBlue,
          tabs: const [
            Tab(text: 'السجل الزمني'),
            Tab(text: 'التحليلات البيانية'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHistoryListTab(),
          _buildAnalyticsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final profile = context.read<ProfileProvider>().currentProfile;
          if (profile == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء اختيار ملف شخصي')));
            return;
          }
          final readings = context.read<MeasurementsProvider>().allMeasurements;
          final insights = context.read<AiInsightsProvider>().historicalInsights;

          // Shows an implicit small loader or natively locks until share pops
          await PdfExportService().generatePatientReport(
            profile: profile,
            readings: readings,
            insights: insights,
          );
        },
        backgroundColor: AppTheme.azureBlue,
        tooltip: 'تصدير التقرير الشامل (PDF)',
        child: const Icon(Icons.picture_as_pdf, color: Colors.white),
      ),
      extendBody: true,
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }


  List<BiometricReadingModel> get _filteredRecords {
    final provider = context.watch<MeasurementsProvider>();
    if (_selectedFilter == 'الكل') {
      return provider.allMeasurements;
    } else {
      return provider.allMeasurements.where((record) => record.type == _selectedFilter).toList();
    }
  }

  Widget _buildHistoryListTab() {
    final records = _filteredRecords;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('تصفية حسب:', style: Theme.of(context).textTheme.bodyLarge),
              Builder(
                builder: (context) {
                  final provider = context.watch<MeasurementsProvider>();
                  final Set<String> filterTypes = {'الكل', 'ضغط الدم', 'السكر', 'الوزن', 'درجة الحرارة'};
                  for (var m in provider.allMeasurements) {
                    if (m.type.isNotEmpty) filterTypes.add(m.type);
                  }
                  
                  // Ensure _selectedFilter is valid
                  if (!filterTypes.contains(_selectedFilter)) {
                    _selectedFilter = 'الكل';
                  }

                  return DropdownButton<String>(
                    value: _selectedFilter,
                    underline: const SizedBox(),
                    items: filterTypes.toList().map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedFilter = newValue;
                        });
                      }
                    },
                  );
                }
              ),
            ],
          ),
        ),
        Expanded(
          child: records.isEmpty
              ? const Center(child: Text('لا توجد سجلات'))
              : ListView.separated(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
                  itemCount: records.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildHistoryCard(records[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(BiometricReadingModel record) {
    bool isAbnormal = record.isAbnormal;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isAbnormal ? Colors.red.shade50 : AppTheme.azureBlue.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            (record.type == 'ضغط الدم' ? Icons.favorite : (record.type == 'السكر' ? Icons.water_drop : (record.type == 'الوزن' ? Icons.monitor_weight : Icons.thermostat))),
            color: isAbnormal ? Colors.red : AppTheme.azureBlue,
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              record.type,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16),
            ),
            Text(
              isAbnormal ? 'محذِّر' : 'طبيعي',
              style: TextStyle(
                color: isAbnormal ? Colors.red : AppTheme.emeraldGreen,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        subtitle: Text(record.timestamp.toString().substring(0, 16), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'القيمة المسجلة:',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        record.value,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isAbnormal ? Colors.red : Colors.black),
                      ),
                      if (record.mealContext != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'حالة الوجبة:',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        Text(record.mealContext!),
                      ],
                      if (record.pulse != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'النبض:',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        Text(record.pulse!),
                      ],
                      if (record.measurementMethod != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'طريقة القياس:',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        Text(record.measurementMethod!),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'ملاحظات المريض:',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                      const Text('صائم منذ 8 ساعات.'),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.edit, color: AppTheme.azureBlue),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return Dialog(
                                insetPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: MediaQuery.of(context).size.height * 0.9,
                                    ),
                                    child: Scaffold(
                                      body: AddReadingScreen(
                                        isEditing: true,
                                        initialData: record,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                    IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteConfirmation(record);
                        }),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BiometricReadingModel record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد أنك تريد حذف قراءة ${record.type}؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                context.read<MeasurementsProvider>().deleteMeasurement(record.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حذف القراءة بنجاح')),
                );
              },
              child: const Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnalyticsTab() {
    if (_selectedFilter == 'الكل') {
      return const Center(child: Text('الرجاء تحديد نوع قياس لعرض التحليلات (مثلاً: ضغط الدم)'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // AI Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.azureBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.azureBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.insights, color: AppTheme.azureBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تحليل الذكاء الاصطناعي', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16)),
                      const SizedBox(height: 4),
                      const Text(
                        'متوسط ضغط الدم انخفض بنسبة 5٪ هذا الشهر مقارنة بالشهر الماضي. استمر في العمل الرائع!',
                        style: TextStyle(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Time range selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimeTab('يوم', _selectedTimeRange == 'يوم'),
                _buildTimeTab('أسبوع', _selectedTimeRange == 'أسبوع'),
                _buildTimeTab('شهر', _selectedTimeRange == 'شهر'),
                _buildTimeTab('سنة', _selectedTimeRange == 'سنة'),
                _buildTimeTab('مخصص', _selectedTimeRange == 'مخصص'),
              ],
            ),
          const SizedBox(height: 32),
          // Chart Section
          _buildChartSection(),
        ],
      ),
    );
  }

  Widget _buildTimeTab(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimeRange = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.azureBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.azureBlue : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildChartSection() {
    final allRecords = context.watch<MeasurementsProvider>().allMeasurements;
    final now = DateTime.now();
    var chartData = allRecords.where((record) {
      bool typeMatch = _selectedFilter == 'الكل' || record.type == _selectedFilter;
      if (!typeMatch) return false;
      
      if (_selectedTimeRange == 'يوم') {
        return record.timestamp.day == now.day && record.timestamp.month == now.month && record.timestamp.year == now.year;
      } else if (_selectedTimeRange == 'أسبوع') {
        return record.timestamp.isAfter(now.subtract(const Duration(days: 7)));
      } else if (_selectedTimeRange == 'شهر') {
        return record.timestamp.isAfter(now.subtract(const Duration(days: 30)));
      } else if (_selectedTimeRange == 'سنة') {
        return record.timestamp.isAfter(now.subtract(const Duration(days: 365)));
      }
      return true;
    }).toList();

    if (chartData.isEmpty) {
      return Container(
        height: 250,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        alignment: Alignment.center,
        child: const Text('لا توجد بيانات كافية لعرض الرسم البياني'),
      );
    }

    // 2. Compute averages/max/min
    // Note: This assumes numerical values exist in a format like '140/90 mmHg' or '110 mg/dL'
    List<double> values = [];
    for (var record in chartData) {
      String valStr = record.value.toString().split(' ')[0]; // Basic parsing for demo
      if (valStr.contains('/')) {
        // Just take systolic for simple graph demo if it's BP
        valStr = valStr.split('/')[0];
      }
      double? val = double.tryParse(valStr);
      if (val != null) {
        values.add(val);
      }
    }

    double maxVal = values.isNotEmpty ? values.reduce((curr, next) => curr > next ? curr : next) : 0;
    double minVal = values.isNotEmpty ? values.reduce((curr, next) => curr < next ? curr : next) : 0;
    double avgVal = values.isNotEmpty ? values.reduce((a, b) => a + b) / values.length : 0;

    return Column(
      children: [
        // Stats Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatCard('أعلى قيمة', maxVal.toStringAsFixed(1), Icons.arrow_upward, Colors.red),
            _buildStatCard('المتوسط', avgVal.toStringAsFixed(1), Icons.analytics, AppTheme.azureBlue),
            _buildStatCard('أدنى قيمة', minVal.toStringAsFixed(1), Icons.arrow_downward, Colors.green),
          ],
        ),
        const SizedBox(height: 24),
        // Line Chart
        Container(
          height: 250,
          padding: const EdgeInsets.only(right: 16, left: 8, top: 16, bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 20,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.shade200,
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      // Mocking X axis as days
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          'يوم ${value.toInt() + 1}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 20,
                    getTitlesWidget: (value, meta) {
                      return Text(value.toInt().toString(), style: TextStyle(color: Colors.grey.shade600, fontSize: 10));
                    },
                    reservedSize: 42,
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (values.length > 1 ? values.length - 1 : 1).toDouble(),
              minY: (minVal - 20).clamp(0, double.infinity),
              maxY: maxVal + 20,
              lineBarsData: [
                LineChartBarData(
                  spots: values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
                  isCurved: true,
                  color: AppTheme.azureBlue,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.azureBlue.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
