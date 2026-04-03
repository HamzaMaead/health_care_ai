import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';
import 'package:pdf/widgets.dart'
    as pw
    show
        Border,
        BorderRadius,
        BoxDecoration,
        Center,
        Column,
        Container,
        Context,
        CrossAxisAlignment,
        Document,
        EdgeInsets,
        FontWeight,
        Header,
        Image,
        MainAxisAlignment,
        MemoryImage,
        MultiPage,
        Radius,
        Row,
        SizedBox,
        Text,
        TextDirection,
        TextStyle,
        ThemeData;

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
          final mDate = m['timestamp'] as DateTime;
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

            // Patient generic info (placeholder, could integrate ProfileProvider if available)
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'معلومات المريض:',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    'الاسم: --     |     العمر: --     |     الجنس: --',
                  ), // Mock since Profile isn't explicitly requested to be bound, but needed per requirements.
                ],
              ),
            ),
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
