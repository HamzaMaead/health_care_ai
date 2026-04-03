import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../analytics/providers/ai_insights_provider.dart';

class ExportPdfScreen extends StatefulWidget {
  const ExportPdfScreen({super.key});

  @override
  State<ExportPdfScreen> createState() => _ExportPdfScreenState();
}

class _ExportPdfScreenState extends State<ExportPdfScreen> {
  bool includeBasicInfo = true;
  bool includeDiagnoses = true;
  bool includeMedications = true;
  bool includeMeasurements = false;
  bool includeAllergies = true;
  bool includeVaccinations = false;
  bool includeLabResults = true;
  bool includeImagingResults = false;
  bool includeSurgeries = false;
  bool includeVisits = false;

  String selectedTimeRange = 'جميع السجلات';
  final List<String> timeRanges = [
    'الأسبوع الماضي',
    'الشهر الماضي',
    'آخر 3 أشهر',
    'العام الماضي',
    'جميع السجلات',
  ];

  /// Filter records by date string field based on selectedTimeRange
  List<Map<String, dynamic>> _filterByDate(List<Map<String, dynamic>> records) {
    if (selectedTimeRange == 'جميع السجلات') return records;
    final now = DateTime.now();
    DateTime cutoff;
    switch (selectedTimeRange) {
      case 'الأسبوع الماضي':
        cutoff = now.subtract(const Duration(days: 7));
        break;
      case 'الشهر الماضي':
        cutoff = now.subtract(const Duration(days: 30));
        break;
      case 'آخر 3 أشهر':
        cutoff = now.subtract(const Duration(days: 90));
        break;
      case 'العام الماضي':
        cutoff = now.subtract(const Duration(days: 365));
        break;
      default:
        return records;
    }
    return records.where((r) {
      try {
        final dateStr = (r['subtitle'] ?? r['date'] ?? '').toString();
        final date = DateTime.tryParse(dateStr);
        return date != null && date.isAfter(cutoff);
      } catch (_) {
        return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hrProvider = context.watch<HealthRecordProvider>();
    final profile = context.watch<ProfileProvider>().currentProfile;
    final measurements = context.watch<MeasurementsProvider>().allMeasurements;

    final diagnoses = _filterByDate(hrProvider.getRecords('diagnoses'));
    final medications = hrProvider.getRecords('medications');
    final allergies = hrProvider.getRecords('allergies');
    final vaccinations = _filterByDate(hrProvider.getRecords('vaccinations'));
    final labResults = _filterByDate(hrProvider.getRecords('lab_results'));
    final imagingResults = _filterByDate(hrProvider.getRecords('imaging_results'));
    final surgeries = _filterByDate(hrProvider.getRecords('surgeries'));
    final visits = _filterByDate(hrProvider.getRecords('visits'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تصدير PDF'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Settings and Selection
            Container(
              color: AppTheme.pureWhite,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'خيارات التصدير',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: AppTheme.azureBlue),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedTimeRange,
                    decoration: InputDecoration(
                      labelText: 'النطاق الزمني',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    items: timeRanges.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        setState(() {
                          selectedTimeRange = newValue;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('تضمين المعلومات الأساسية للمريض',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    value: includeBasicInfo,
                    activeColor: AppTheme.azureBlue,
                    onChanged: (val) => setState(() => includeBasicInfo = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'تحديد البيانات المراد تصديرها:',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold, color: AppTheme.azureBlue),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildCheckboxChip('التشخيصات (${diagnoses.length})', includeDiagnoses,
                          (val) => setState(() => includeDiagnoses = val)),
                      _buildCheckboxChip('الأدوية (${medications.length})', includeMedications,
                          (val) => setState(() => includeMedications = val)),
                      _buildCheckboxChip(
                          'القياسات الحيوية (${measurements.length})',
                          includeMeasurements,
                          (val) => setState(() => includeMeasurements = val)),
                      _buildCheckboxChip('الحساسيات (${allergies.length})', includeAllergies,
                          (val) => setState(() => includeAllergies = val)),
                      _buildCheckboxChip('التطعيمات (${vaccinations.length})', includeVaccinations,
                          (val) => setState(() => includeVaccinations = val)),
                      _buildCheckboxChip('النتائج المخبرية (${labResults.length})', includeLabResults,
                          (val) => setState(() => includeLabResults = val)),
                      _buildCheckboxChip('التصوير الطبي (${imagingResults.length})', includeImagingResults,
                          (val) => setState(() => includeImagingResults = val)),
                      _buildCheckboxChip(
                          'العمليات والإجراءات (${surgeries.length})',
                          includeSurgeries,
                          (val) => setState(() => includeSurgeries = val)),
                      _buildCheckboxChip('الزيارات الطبية (${visits.length})', includeVisits,
                          (val) => setState(() => includeVisits = val)),
                    ],
                  ),
                ],
              ),
            ),

            // Live Preview
            Container(
              color: AppTheme.lightBackground,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 800),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'تقرير السجل الصحي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.azureBlue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'تاريخ الإنشاء: ${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'النطاق الزمني: $selectedTimeRange',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      const Divider(thickness: 2),
                      const SizedBox(height: 16),

                      if (includeBasicInfo && profile != null) ...[
                        _buildReportSectionTitle('المعلومات الأساسية للمريض'),
                        _buildReportItem('الاسم: ${profile.name}'),
                        _buildReportItem('تاريخ الميلاد: ${profile.birthDate.year}/${profile.birthDate.month}/${profile.birthDate.day}'),
                        if (profile.bloodType.isNotEmpty && profile.bloodType != 'Unknown')
                          _buildReportItem('فصيلة الدم: ${profile.bloodType}'),
                        _buildReportItem('الجنس: ${profile.gender}'),
                        if (profile.height > 0) _buildReportItem('الطول: ${profile.height.toStringAsFixed(0)} سم'),
                        if (profile.weight > 0) _buildReportItem('الوزن: ${profile.weight.toStringAsFixed(0)} كج'),
                        if (profile.hasDiabetes) _buildReportItem('يعاني من مرض السكر'),
                        if (profile.hasHypertension) _buildReportItem('يعاني من ارتفاع ضغط الدم'),
                        const SizedBox(height: 16),
                        const Divider(),
                      ],

                      if (includeDiagnoses && diagnoses.isNotEmpty) ...[
                        _buildReportSectionTitle('التشخيصات'),
                        ...diagnoses.map((d) => _buildReportItem(
                          '${d['title'] ?? '-'} (${d['subtitle'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeDiagnoses) ...[
                        _buildReportSectionTitle('التشخيصات'),
                        _buildReportItem('لا توجد تشخيصات مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeMedications && medications.isNotEmpty) ...[
                        _buildReportSectionTitle('الأدوية'),
                        ...medications.map((m) => _buildReportItem(
                          '${m['title'] ?? '-'} - ${m['subtitle'] ?? '-'} (${m['status'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeMedications) ...[
                        _buildReportSectionTitle('الأدوية'),
                        _buildReportItem('لا توجد أدوية مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeMeasurements && measurements.isNotEmpty) ...[
                        _buildReportSectionTitle('القياسات الحيوية'),
                        ...measurements.take(10).map((m) => _buildReportItem(
                          '${m.type}: ${m.value}'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeMeasurements) ...[
                        _buildReportSectionTitle('القياسات الحيوية'),
                        _buildReportItem('لا توجد قياسات مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeAllergies && allergies.isNotEmpty) ...[
                        _buildReportSectionTitle('الحساسيات'),
                        ...allergies.map((a) => _buildReportItem(
                          '${a['title'] ?? '-'} (النوع: ${a['type'] ?? '-'}, الحدة: ${a['severity'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeAllergies) ...[
                        _buildReportSectionTitle('الحساسيات'),
                        _buildReportItem('لا توجد حساسيات مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeVaccinations && vaccinations.isNotEmpty) ...[
                        _buildReportSectionTitle('التطعيمات'),
                        ...vaccinations.map((v) => _buildReportItem(
                          '${v['title'] ?? '-'} (${v['subtitle'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeVaccinations) ...[
                        _buildReportSectionTitle('التطعيمات'),
                        _buildReportItem('لا توجد تطعيمات مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeLabResults && labResults.isNotEmpty) ...[
                        _buildReportSectionTitle('النتائج المخبرية'),
                        ...labResults.map((l) => _buildReportItem(
                          '${l['title'] ?? '-'} - ${l['status'] ?? '-'} (${l['subtitle'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeLabResults) ...[
                        _buildReportSectionTitle('النتائج المخبرية'),
                        _buildReportItem('لا توجد نتائج مخبرية'),
                        const SizedBox(height: 16),
                      ],

                      if (includeImagingResults && imagingResults.isNotEmpty) ...[
                        _buildReportSectionTitle('التصوير الطبي'),
                        ...imagingResults.map((i) => _buildReportItem(
                          '${i['title'] ?? '-'} - ${i['status'] ?? '-'} (${i['subtitle'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeImagingResults) ...[
                        _buildReportSectionTitle('التصوير الطبي'),
                        _buildReportItem('لا توجد صور طبية'),
                        const SizedBox(height: 16),
                      ],

                      if (includeSurgeries && surgeries.isNotEmpty) ...[
                        _buildReportSectionTitle('العمليات والإجراءات'),
                        ...surgeries.map((s) => _buildReportItem(
                          '${s['title'] ?? '-'} (${s['subtitle'] ?? '-'}) - ${s['hospital'] ?? '-'}'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeSurgeries) ...[
                        _buildReportSectionTitle('العمليات والإجراءات'),
                        _buildReportItem('لا توجد عمليات مسجلة'),
                        const SizedBox(height: 16),
                      ],

                      if (includeVisits && visits.isNotEmpty) ...[
                        _buildReportSectionTitle('الزيارات الطبية'),
                        ...visits.map((v) => _buildReportItem(
                          '${v['title'] ?? '-'} (${v['subtitle'] ?? '-'})'
                        )),
                        const SizedBox(height: 16),
                      ] else if (includeVisits) ...[
                        _buildReportSectionTitle('الزيارات الطبية'),
                        _buildReportItem('لا توجد زيارات مسجلة'),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                offset: const Offset(0, -2),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generatePdf(context),
                  icon: const Icon(Icons.download, size: 20),
                  label: const Text('حفظ/مشاركة', style: TextStyle(fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generatePdf(context),
                  icon: const Icon(Icons.picture_as_pdf, size: 20),
                  label: const Text('تصدير PDF', style: TextStyle(fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emeraldGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generatePdf(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('جاري إنشاء ملف PDF وتجهيزه...')),
    );

    final hrProvider = context.read<HealthRecordProvider>();
    final profile = context.read<ProfileProvider>().currentProfile;
    final measurements = context.read<MeasurementsProvider>().allMeasurements;
    final insights = context.read<AiInsightsProvider>().historicalInsights;

    final diagnoses = _filterByDate(hrProvider.getRecords('diagnoses'));
    final medications = hrProvider.getRecords('medications');
    final allergies = hrProvider.getRecords('allergies');
    final vaccinations = _filterByDate(hrProvider.getRecords('vaccinations'));
    final labResults = _filterByDate(hrProvider.getRecords('lab_results'));
    final imagingResults = _filterByDate(hrProvider.getRecords('imaging_results'));
    final surgeries = _filterByDate(hrProvider.getRecords('surgeries'));
    final visits = _filterByDate(hrProvider.getRecords('visits'));

    try {
      final pdf = pw.Document();
      final font = await PdfGoogleFonts.cairoRegular();
      final boldFont = await PdfGoogleFonts.cairoBold();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(
            base: font,
            bold: boldFont,
          ).copyWith(
            defaultTextStyle: pw.TextStyle(
              font: font,
              fontBold: boldFont,
              fontFallback: [font],
            ),
          ),
          header: (pw.Context ctx) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Text(
              'Healthy Care AI — تقرير السجل الصحي',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              textAlign: pw.TextAlign.center,
            ),
          ),
          footer: (pw.Context ctx) => pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('صفحة ${ctx.pageNumber} من ${ctx.pagesCount}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
              pw.Text('${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            ],
          ),
          build: (pw.Context ctx) {
            return [
              pw.Center(
                child: pw.Text('تقرير السجل الصحي',
                    style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800)),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                    'تاريخ الإنشاء: ${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}',
                    style: const pw.TextStyle(color: PdfColors.grey700)),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text('النطاق الزمني: $selectedTimeRange',
                    style: const pw.TextStyle(color: PdfColors.grey700)),
              ),
              pw.SizedBox(height: 24),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 16),

              // Basic Info — REAL DATA
              if (includeBasicInfo && profile != null) ...[
                _buildPdfSectionTitle('المعلومات الأساسية للمريض'),
                _buildPdfItem('الاسم: ${profile.name}'),
                _buildPdfItem('تاريخ الميلاد: ${profile.birthDate.year}/${profile.birthDate.month}/${profile.birthDate.day}'),
                if (profile.bloodType.isNotEmpty && profile.bloodType != 'Unknown')
                  _buildPdfItem('فصيلة الدم: ${profile.bloodType}'),
                _buildPdfItem('الجنس: ${profile.gender}'),
                if (profile.height > 0) _buildPdfItem('الطول: ${profile.height.toStringAsFixed(0)} سم'),
                if (profile.weight > 0) _buildPdfItem('الوزن: ${profile.weight.toStringAsFixed(0)} كج'),
                if (profile.hasDiabetes) _buildPdfItem('يعاني من مرض السكر'),
                if (profile.hasHypertension) _buildPdfItem('يعاني من ارتفاع ضغط الدم'),
                pw.SizedBox(height: 16),
                pw.Divider(),
              ],

              // Diagnoses — REAL DATA
              if (includeDiagnoses) ...[
                _buildPdfSectionTitle('التشخيصات'),
                if (diagnoses.isEmpty)
                  _buildPdfItem('لا توجد تشخيصات مسجلة')
                else
                  ...diagnoses.map((d) => _buildPdfItem(
                      '${d['title'] ?? '-'} (${d['subtitle'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Medications — REAL DATA
              if (includeMedications) ...[
                _buildPdfSectionTitle('الأدوية'),
                if (medications.isEmpty)
                  _buildPdfItem('لا توجد أدوية مسجلة')
                else
                  ...medications.map((m) => _buildPdfItem(
                      '${m['title'] ?? '-'} — ${m['subtitle'] ?? '-'} (${m['status'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Measurements — REAL DATA
              if (includeMeasurements) ...[
                _buildPdfSectionTitle('القياسات الحيوية'),
                if (measurements.isEmpty)
                  _buildPdfItem('لا توجد قياسات مسجلة')
                else
                  ...measurements.take(20).map((m) => _buildPdfItem(
                      '${m.type}: ${m.value}')),
                pw.SizedBox(height: 16),
              ],

              // Allergies — REAL DATA
              if (includeAllergies) ...[
                _buildPdfSectionTitle('الحساسيات'),
                if (allergies.isEmpty)
                  _buildPdfItem('لا توجد حساسيات مسجلة')
                else
                  ...allergies.map((a) => _buildPdfItem(
                      '${a['title'] ?? '-'} (النوع: ${a['type'] ?? '-'}, الحدة: ${a['severity'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Vaccinations — REAL DATA
              if (includeVaccinations) ...[
                _buildPdfSectionTitle('التطعيمات'),
                if (vaccinations.isEmpty)
                  _buildPdfItem('لا توجد تطعيمات مسجلة')
                else
                  ...vaccinations.map((v) => _buildPdfItem(
                      '${v['title'] ?? '-'} (${v['subtitle'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Lab Results — REAL DATA
              if (includeLabResults) ...[
                _buildPdfSectionTitle('النتائج المخبرية'),
                if (labResults.isEmpty)
                  _buildPdfItem('لا توجد نتائج مخبرية')
                else
                  ...labResults.map((l) => _buildPdfItem(
                      '${l['title'] ?? '-'} — ${l['status'] ?? '-'} (${l['subtitle'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Imaging Results — REAL DATA
              if (includeImagingResults) ...[
                _buildPdfSectionTitle('التصوير الطبي'),
                if (imagingResults.isEmpty)
                  _buildPdfItem('لا توجد صور طبية')
                else
                  ...imagingResults.map((i) => _buildPdfItem(
                      '${i['title'] ?? '-'} — ${i['status'] ?? '-'} (${i['subtitle'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // Surgeries — REAL DATA
              if (includeSurgeries) ...[
                _buildPdfSectionTitle('العمليات والإجراءات'),
                if (surgeries.isEmpty)
                  _buildPdfItem('لا توجد عمليات مسجلة')
                else
                  ...surgeries.map((s) => _buildPdfItem(
                      '${s['title'] ?? '-'} (${s['subtitle'] ?? '-'}) — ${s['hospital'] ?? '-'}')),
                pw.SizedBox(height: 16),
              ],

              // Visits — REAL DATA
              if (includeVisits) ...[
                _buildPdfSectionTitle('الزيارات الطبية'),
                if (visits.isEmpty)
                  _buildPdfItem('لا توجد زيارات مسجلة')
                else
                  ...visits.map((v) => _buildPdfItem(
                      '${v['title'] ?? '-'} (${v['subtitle'] ?? '-'})')),
                pw.SizedBox(height: 16),
              ],

              // AI Insights — REAL DATA
              if (insights.isNotEmpty) ...[
                pw.Divider(),
                _buildPdfSectionTitle('تحليلات الذكاء الاصطناعي'),
                ...insights.take(3).map((ins) {
                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(ins.summary,
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text(ins.recommendation),
                      ],
                    ),
                  );
                }),
              ],
            ];
          },
        ),
      );

      final bytes = await pdf.save();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'health_record_${profile?.name ?? 'patient'}.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء الإنشاء: $e')),
        );
      }
    }
  }

  pw.Widget _buildPdfSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8.0, top: 4.0),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 18,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.blueGrey800,
        ),
      ),
    );
  }

  pw.Widget _buildPdfItem(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4.0),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('• ',
              style: pw.TextStyle(
                  color: PdfColors.blue800, fontWeight: pw.FontWeight.bold)),
          pw.Expanded(child: pw.Text(text)),
        ],
      ),
    );
  }

  Widget _buildCheckboxChip(
      String title, bool value, void Function(bool) onChanged) {
    return FilterChip(
      label: Text(title,
          style: TextStyle(
              color: value ? AppTheme.pureWhite : AppTheme.textColor)),
      selected: value,
      onSelected: onChanged,
      selectedColor: AppTheme.azureBlue,
      checkmarkColor: AppTheme.pureWhite,
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildReportSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.textColor,
        ),
      ),
    );
  }

  Widget _buildReportItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0, right: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(
                  color: AppTheme.azureBlue, fontWeight: FontWeight.bold)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
