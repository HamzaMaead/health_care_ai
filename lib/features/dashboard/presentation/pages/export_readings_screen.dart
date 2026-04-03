import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/rendering.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';

class ExportReadingsScreen extends StatefulWidget {
  const ExportReadingsScreen({super.key});

  @override
  State<ExportReadingsScreen> createState() => _ExportReadingsScreenState();
}

class _ExportReadingsScreenState extends State<ExportReadingsScreen> {
  String _selectedExportType = 'PDF';
  String _selectedTimeRange = 'شهر';
  String _selectedMeasurementType = 'ضغط الدم';
  bool _includeChart = true;
  bool _isExporting = false;

  final GlobalKey _chartKey = GlobalKey();

  final List<String> _timeRanges = ['يوم', 'أسبوع', 'شهر', 'سنة', 'مخصص'];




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

  List<BiometricReadingModel> get _filteredData {
    final allData = context.read<MeasurementsProvider>().allMeasurements;
    var data = allData.where((item) => item.type == _selectedMeasurementType).toList();
    
    final now = DateTime.now();
    if (_selectedTimeRange == 'يوم') {
      data = data.where((m) => m.timestamp.day == now.day && m.timestamp.month == now.month && m.timestamp.year == now.year).toList();
    } else if (_selectedTimeRange == 'أسبوع') {
      final weekAgo = now.subtract(const Duration(days: 7));
      data = data.where((m) => m.timestamp.isAfter(weekAgo)).toList();
    } else if (_selectedTimeRange == 'شهر') {
      final monthAgo = now.subtract(const Duration(days: 30));
      data = data.where((m) => m.timestamp.isAfter(monthAgo)).toList();
    } else if (_selectedTimeRange == 'سنة') {
      final yearAgo = now.subtract(const Duration(days: 365));
      data = data.where((m) => m.timestamp.isAfter(yearAgo)).toList();
    }
    
    return data;
  }

  void _exportData() async {
    setState(() => _isExporting = true);

    try {
      final data = _filteredData;
      Uint8List? chartBytes;
      if (_includeChart && data.isNotEmpty) {
        chartBytes = await _captureWidget(_chartKey);
      }

      final profileName = context.read<ProfileProvider>().currentProfile?.name ?? 'مستخدم';
      final userEmail = context.read<AuthProvider>().currentUser?.email ?? '';

      final pdf = pw.Document();
      final fontRegular = await PdfGoogleFonts.cairoRegular();
      final fontBold = await PdfGoogleFonts.cairoBold();

      final theme = pw.ThemeData.withFont(
        base: fontRegular,
        bold: fontBold,
      ).copyWith(
        defaultTextStyle: pw.TextStyle(
          font: fontRegular,
          fontBold: fontBold,
          fontFallback: [fontRegular],
        ),
      );

      pdf.addPage(
        pw.Page(
          theme: theme,
          textDirection: pw.TextDirection.rtl,
          build: (pw.Context pdfContext) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('تقرير القياسات - $_selectedMeasurementType', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                          pw.Text('تاريخ التصدير: ${DateTime.now().toString().substring(0, 10)}', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(profileName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text(userEmail, style: pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text('النطاق الزمني: $_selectedTimeRange', style: pw.TextStyle(fontSize: 14)),
                pw.SizedBox(height: 10),
                if (data.isEmpty)
                  pw.Text('لا توجد قراءات في هذا النطاق الزمني', style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600))
                else ...[
                  pw.TableHelper.fromTextArray(
                    context: pdfContext,
                    headers: ['التاريخ', 'القيمة'],
                    data: data.map((item) => [item.timestamp.toString().substring(0, 16), item.value]).toList(),
                    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                    headerDecoration: const pw.BoxDecoration(color: PdfColors.blue600),
                    cellAlignment: pw.Alignment.centerRight,
                    cellStyle: const pw.TextStyle(fontSize: 12),
                    rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
                  ),
                  if (_includeChart && chartBytes != null) ...[
                    pw.SizedBox(height: 20),
                    pw.Text('المخطط البياني:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                    pw.SizedBox(height: 10),
                    pw.Center(child: pw.Image(pw.MemoryImage(chartBytes), height: 150)),
                  ],
                ],
              ],
            );
          },
        ),
      );

      final bytes = await pdf.save();

      if (!mounted) return;
      setState(() => _isExporting = false);

      await Printing.sharePdf(bytes: bytes, filename: 'measurements_report.pdf');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء التصدير: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MeasurementsProvider>();
    final Set<String> typesSet = {'ضغط الدم', 'السكر', 'درجة الحرارة', 'الوزن'};
    for (var m in provider.allMeasurements) {
      if (m.type.isNotEmpty) typesSet.add(m.type);
    }
    final dynamicMeasurementTypes = typesSet.toList()..sort();
    
    // Ensure the selected type is still valid
    if (!dynamicMeasurementTypes.contains(_selectedMeasurementType)) {
      _selectedMeasurementType = dynamicMeasurementTypes.first;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MainAppBar(
        title: 'تصدير القياسات',
        hasNotification: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionTitle('نوع التصدير'),
            _buildExportTypeSelector(),
            const SizedBox(height: 24),
            
            _buildSectionTitle('نوع القياس'),
            _buildDropdown(
              value: _selectedMeasurementType,
              items: dynamicMeasurementTypes,
              onChanged: (val) => setState(() => _selectedMeasurementType = val!),
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('النطاق الزمني'),
            _buildDropdown(
              value: _selectedTimeRange,
              items: _timeRanges,
              onChanged: (val) => setState(() => _selectedTimeRange = val!),
            ),
            const SizedBox(height: 24),

            CheckboxListTile(
              title: const Text('تضمين الرسم البياني في التقرير'),
              value: _includeChart,
              activeColor: AppTheme.azureBlue,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) => setState(() => _includeChart = val ?? true),
            ),
            const Divider(height: 32),

            _buildSectionTitle('معاينة البيانات'),
            _buildPreviewArea(),
            
            const SizedBox(height: 32),
            _buildExportButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18),
      ),
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required void Function(String?) onChanged}) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.azureBlue),
        ),
      ),
      items: items.map((String val) {
        return DropdownMenuItem<String>(
          value: val,
          child: Text(val),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildExportTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildTypeCard('PDF', Icons.picture_as_pdf, _selectedExportType == 'PDF'),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildTypeCard('CSV', Icons.table_chart, _selectedExportType == 'CSV'),
        ),
      ],
    );
  }

  Widget _buildTypeCard(String label, IconData icon, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedExportType = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.azureBlue.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.azureBlue : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppTheme.azureBlue : Colors.grey, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.azureBlue : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewArea() {
    final data = _filteredData;

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('سجلات ($_selectedMeasurementType)', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${data.length} قراءات', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          if (data.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('لا توجد قراءات في هذا النطاق الزمني')),
            )
          else ...[
            ...data.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.timestamp.toString().substring(0, 16)),
                  Text(item.value, style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            )),
            
            if (_includeChart && data.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('معاينة المخطط', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              RepaintBoundary(
                key: _chartKey,
                child: Container(
                  color: Colors.white,
                  height: 240,
                  padding: const EdgeInsets.only(top: 16, right: 16, left: 16, bottom: 8),
                  child: _buildChart(data, context),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildChart(List<BiometricReadingModel> defaultData, BuildContext context) {
    if (defaultData.isEmpty) return const SizedBox.shrink();
    var data = List<BiometricReadingModel>.from(defaultData);
    if (_selectedMeasurementType == 'ضغط الدم') {
      List<FlSpot> sysSpots = [];
      List<FlSpot> diaSpots = [];

      for (int i = 0; i < data.length; i++) {
        final val = data[i].value.toString().split('/');
        if (val.length == 2) {
          sysSpots.add(FlSpot(i.toDouble(), double.tryParse(val[0].trim()) ?? 0));
          diaSpots.add(FlSpot(i.toDouble(), double.tryParse(val[1].trim()) ?? 0));
        }
      }
      return Column(
        children: [
          Expanded(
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
                      getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor)),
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
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(data[index].timestamp.toString().substring(0, 10), style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor)),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(spots: sysSpots, isCurved: true, color: AppTheme.softCrimson, barWidth: 3, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: AppTheme.softCrimson.withValues(alpha: 0.1))),
                  LineChartBarData(spots: diaSpots, isCurved: true, color: Colors.orange, barWidth: 3, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: Colors.orange.withValues(alpha: 0.1))),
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
      );
    } else {
      List<FlSpot> spots = [];
      for (int i = 0; i < data.length; i++) {
        spots.add(FlSpot(i.toDouble(), double.tryParse(data[i].value.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0));
      }
      return Column(
        children: [
          Expanded(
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
                      interval: _selectedMeasurementType == 'السكر' ? 50 : 20,
                      getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor)),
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
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(data[index].timestamp.toString().substring(0, 10), style: const TextStyle(fontSize: 10, color: AppTheme.subtitleColor)),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(spots: spots, isCurved: true, color: AppTheme.azureBlue, barWidth: 3, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: AppTheme.azureBlue.withValues(alpha: 0.1))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildLegendItem(_selectedMeasurementType, AppTheme.azureBlue),
        ],
      );
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildExportButton() {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.emeraldGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: _isExporting ? null : _exportData,
      icon: _isExporting
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
          : const Icon(Icons.file_download),
      label: Text(
        _isExporting ? 'جاري إنشاء الملف...' : 'تصدير التقرير',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}
