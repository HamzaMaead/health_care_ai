import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';
import 'package:health_care_ai/features/models/profile_model.dart';

class AiReportPdfPreviewScreen extends StatelessWidget {
  final Map<String, dynamic> extraData;
  const AiReportPdfPreviewScreen({super.key, required this.extraData});

  Future<Uint8List> generatePdf(PdfPageFormat format) async {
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

    final String aiNotes = extraData['aiNotes'] ?? '';
    final String timeRange = extraData['timeRange'] ?? 'الكل';
    final String measurementType = extraData['measurementType'] ?? 'الكل';

    final Uint8List? bpBytes = extraData['bpBytes'];
    final Uint8List? sugarBytes = extraData['sugarBytes'];
    
    // Comprehensive Patient Data
    final ProfileModel? profile = extraData['profile'];
    final List<Map<String, dynamic>> diagnoses = extraData['diagnoses'] ?? [];
    final List<Map<String, dynamic>> medications = extraData['medications'] ?? [];
    final List<Map<String, dynamic>> vaccinations = extraData['vaccinations'] ?? [];
    final List<Map<String, dynamic>> allergies = extraData['allergies'] ?? [];
    final List<Map<String, dynamic>> surgeries = extraData['surgeries'] ?? [];
    final List<Map<String, dynamic>> visits = extraData['visits'] ?? [];

    // Calculating the averages again to render text
    final List<BiometricReadingModel> allMeasurements =
        extraData['allMeasurements'] ?? [];
    int bpCount = 0;
    int sysSum = 0;
    int diaSum = 0;

    int sugarCount = 0;
    int sugarSum = 0;

    final now = DateTime.now();
    DateTime startDate;
    if (timeRange == 'أسبوعي') {
      startDate = now.subtract(const Duration(days: 7));
    } else if (timeRange == 'شهري') {
      startDate = now.subtract(const Duration(days: 30));
    } else {
      startDate = now.subtract(const Duration(days: 365));
    }

    final filtered =
        allMeasurements.where((m) {
          final mDate = m.timestamp;
          if (mDate.isBefore(startDate)) return false;
          if (measurementType != 'الكل') {
            if (m.type != measurementType) return false;
          }
          return true;
        }).toList();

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

    String bpAvgStr =
        bpCount > 0
            ? '${(sysSum / bpCount).round()}/${(diaSum / bpCount).round()}'
            : '--/--';
    String sugarAvgStr =
        sugarCount > 0
            ? '${(sugarSum / sugarCount).round()} mg/dL'
            : '-- mg/dL';

    final hour12 =
        now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final amPm = now.hour >= 12 ? 'مساءً' : 'صباحاً';
    final minuteStr = now.minute.toString().padLeft(2, '0');
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${hour12.toString().padLeft(2, '0')}:$minuteStr $amPm';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'التقرير التحليلي الشامل',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800,
                    ),
                  ),
                  pw.Text(
                    'تاريخ التقرير:\n$dateStr',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),

            // Real Patient Demographics Row
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              margin: const pw.EdgeInsets.only(bottom: 20),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                border: pw.Border.all(color: PdfColors.blue200),
              ),
              child: pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _infoText('اسم المريض:', profile?.name ?? 'غير متوفر', fontBold),
                      _infoText('تاريخ الميلاد:', profile != null ? DateFormat('yyyy-MM-dd').format(profile.birthDate) : 'غير متوفر', fontBold),
                      _infoText('الجنس:', profile?.gender ?? 'غير متوفر', fontBold),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _infoText('فصيلة الدم:', profile?.bloodType ?? 'غير متوفر', fontBold),
                      _infoText('الطول:', profile != null ? '${profile.height} سم' : '--', fontBold),
                      _infoText('الوزن:', profile != null ? '${profile.weight} كجم' : '--', fontBold),
                    ],
                  ),
                ],
              ),
            ),

            // Clinical Summary Sections
            if (diagnoses.isNotEmpty) ...[
              _sectionHeader('التشخيصات الطبية', fontBold),
              _buildTable(['التشخيص', 'التاريخ', 'الحالة'], diagnoses.map((d) => [d['title'], d['subtitle'], d['status']]).toList()),
              pw.SizedBox(height: 15),
            ],

            if (medications.isNotEmpty) ...[
              _sectionHeader('الأدوية الحالية', fontBold),
              _buildTable(['الدواء', 'الجرعة', 'التكرار'], medications.map((m) => [m['title'], m['dosage'], m['frequency']]).toList()),
              pw.SizedBox(height: 15),
            ],

            if (vaccinations.isNotEmpty) ...[
              _sectionHeader('التطعيمات', fontBold),
              _buildTable(['التطعيم', 'التاريخ', 'رقم التشغيلة'], vaccinations.map((v) => [v['title'], v['subtitle'], v['lotNumber']]).toList()),
              pw.SizedBox(height: 15),
            ],

            if (allergies.isNotEmpty) ...[
              _sectionHeader('الحساسية', fontBold),
              _buildTable(['المادة المسببة', 'النوع', 'الشدة'], allergies.map((a) => [a['title'], a['type'], a['severity']]).toList()),
              pw.SizedBox(height: 15),
            ],

            if (surgeries.isNotEmpty) ...[
              _sectionHeader('العمليات الجراحية', fontBold),
              _buildTable(['الإجراء', 'التاريخ', 'المستشفى'], surgeries.map((s) => [s['title'], s['subtitle'], s['hospital']]).toList()),
              pw.SizedBox(height: 15),
            ],

            if (visits.isNotEmpty) ...[
              _sectionHeader('سجل الزيارات', fontBold),
              _buildTable(['سبب الزيارة', 'التاريخ', 'الطبيب'], visits.map((v) => [v['title'], v['subtitle'], v['doctorName']]).toList()),
              pw.SizedBox(height: 20),
            ],
            pw.SizedBox(height: 20),

            pw.Text(
              'تفاصيل الفلترة ($timeRange)',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),

            // Averages Section
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'متوسط القياسات:',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      if (measurementType == 'الكل' ||
                          measurementType == 'ضغط الدم')
                        pw.Column(
                          children: [
                            pw.Text(
                              'ضغط الدم',
                              style: pw.TextStyle(color: PdfColors.grey600),
                            ),
                            pw.Text(
                              bpAvgStr,
                              style: pw.TextStyle(
                                fontSize: 18,
                                color: PdfColors.red600,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      if (measurementType == 'الكل' ||
                          measurementType == 'السكر')
                        pw.Column(
                          children: [
                            pw.Text(
                              'مستوى السكر',
                              style: pw.TextStyle(color: PdfColors.grey600),
                            ),
                            pw.Text(
                              sugarAvgStr,
                              style: pw.TextStyle(
                                fontSize: 18,
                                color: PdfColors.blue600,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // AI Insights
            pw.Text(
              'ملاحظات وتفسيرات الذكاء الاصطناعي',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              aiNotes,
              style: pw.TextStyle(fontSize: 12, lineSpacing: 1.5),
            ),
            pw.SizedBox(height: 30),

            // Charts representations
            pw.Text(
              'الرسوم البيانية:',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            if (bpBytes != null &&
                (measurementType == 'الكل' ||
                    measurementType == 'ضغط الدم')) ...[
              pw.Text(
                'اتجاهات ضغط الدم (الانقباضي والانبساطي)',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.Center(child: pw.Image(pw.MemoryImage(bpBytes), height: 200)),
              pw.SizedBox(height: 20),
            ],

            if (sugarBytes != null &&
                (measurementType == 'الكل' || measurementType == 'السكر')) ...[
              pw.Text(
                'اتجاهات مستوى السكر في الدم',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Image(pw.MemoryImage(sugarBytes), height: 200),
              ),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _infoText(String label, String value, pw.Font fontBold) {
    return pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(text: '$label ', style: pw.TextStyle(font: fontBold, fontWeight: pw.FontWeight.bold, fontSize: 10)),
          pw.TextSpan(text: value, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _sectionHeader(String title, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5, top: 10),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, font: fontBold, color: PdfColors.blue800),
      ),
    );
  }

  pw.Widget _buildTable(List<String> headers, List<List<dynamic>> data) {
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
      cellHeight: 25,
      cellAlignments: {
        0: pw.Alignment.centerRight,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
      },
      cellStyle: const pw.TextStyle(fontSize: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معاينة تقرير المستند (PDF)')),
      body: PdfPreview(
        build: (format) => generatePdf(format),
        allowPrinting: true,
        allowSharing: true,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        pdfFileName:
            'التقرير_التحليلي_${DateTime.now().millisecondsSinceEpoch}.pdf',
        previewPageMargin: const EdgeInsets.all(12),
      ),
    );
  }
}
