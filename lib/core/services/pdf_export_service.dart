import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../features/models/profile_model.dart';
import '../../features/models/biometric_reading_model.dart';
import '../../features/models/health_insight_model.dart';
import '../utils/app_logger.dart';

class PdfExportService {
  Future<void> generatePatientReport({
    required ProfileModel profile,
    required List<BiometricReadingModel> readings,
    required List<HealthInsightModel> insights,
  }) async {
    try {
      final doc = pw.Document();

      // Ensure Arabic support by fetching an Arabic font
      final font = await PdfGoogleFonts.cairoRegular();
      final boldFont = await PdfGoogleFonts.cairoBold();

      final dateFormat = DateFormat('yyyy-MM-dd HH:mm', 'en');

      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(
            base: font,
            bold: boldFont,
          ),
          textDirection: pw.TextDirection.rtl, // Arabic standard
          build: (pw.Context context) {
            return [
              _buildHeader(),
              pw.SizedBox(height: 20),
              _buildPatientDemographics(profile, dateFormat),
              pw.SizedBox(height: 20),
              if (readings.isNotEmpty) _buildReadingsTable(readings, dateFormat),
              pw.SizedBox(height: 20),
              if (insights.isNotEmpty) _buildAiInsightsSection(insights, dateFormat),
            ];
          },
          footer: (pw.Context context) {
            return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(top: 10),
              child: pw.Text(
                'تم الإنشاء بواسطة تطبيق Healthy Care AI - ${dateFormat.format(DateTime.now())}',
                style: const pw.TextStyle(color: PdfColors.grey, fontSize: 10),
              ),
            );
          },
        ),
      );

      final Uint8List bytes = await doc.save();
      
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Medical_Report_${profile.id}_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } catch (e, stack) {
      AppLogger.error('Failed to generate PDF', e, stack);
    }
  }

  pw.Widget _buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.blue, width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Healthy Care AI', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
              pw.Text('تقرير طبي رقمي', style: const pw.TextStyle(fontSize: 16)),
            ],
          ),
          pw.Container(
            height: 50,
            width: 50,
            decoration: const pw.BoxDecoration(color: PdfColors.blue100, shape: pw.BoxShape.circle),
            child: pw.Center(child: pw.Text('+AI', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900))),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPatientDemographics(ProfileModel profile, DateFormat dateFormat) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('معلومات المريض:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.Text('الاسم: ${profile.name}', style: const pw.TextStyle(fontSize: 14)),
          pw.Text('تاريخ الميلاد: ${dateFormat.format(profile.birthDate)}', style: const pw.TextStyle(fontSize: 14)),
          pw.Text('الجنس: ${profile.gender}', style: const pw.TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  pw.Widget _buildReadingsTable(List<BiometricReadingModel> readings, DateFormat dateFormat) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('القياسات الحيوية الأخيرة:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table.fromTextArray(
          headers: ['التاريخ والوقت', 'نوع القياس', 'القيمة', 'مؤشر غير طبيعي'],
          data: readings.take(20).map((r) => [
            dateFormat.format(r.timestamp),
            r.type,
            r.value.toString(),
            r.isAbnormal ? 'نعم (تحذير)' : 'مطمئن',
          ]).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
          cellAlignment: pw.Alignment.center,
        ),
      ],
    );
  }

  pw.Widget _buildAiInsightsSection(List<HealthInsightModel> insights, DateFormat dateFormat) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('تحليلات الذكاء الاصطناعي الحديثة:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        ...insights.take(5).map((insight) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 12),
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('التاريخ: ${dateFormat.format(insight.timestamp)}', style: pw.TextStyle(color: PdfColors.grey700)),
                pw.SizedBox(height: 4),
                pw.Text('الملخص: ${insight.summary}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('التوصيات: ${insight.recommendation}'),
              ],
            ),
          );
        }),
      ],
    );
  }
}
