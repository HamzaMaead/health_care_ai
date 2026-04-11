import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class FileViewerScreen extends StatefulWidget {
  final String fileName;
  final String fileUrl;
  final String fileType; // 'pdf' or 'image'

  const FileViewerScreen({
    super.key,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
  });

  @override
  State<FileViewerScreen> createState() => _FileViewerScreenState();
}

class _FileViewerScreenState extends State<FileViewerScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    final isPdf = widget.fileType.toLowerCase() == 'pdf';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fileName, style: const TextStyle(color: AppTheme.pureWhite)),
        backgroundColor: AppTheme.azureBlue,
        iconTheme: const IconThemeData(color: AppTheme.pureWhite),
        actions: isPdf
            ? [
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: () {
                    _pdfViewerController.zoomLevel = _pdfViewerController.zoomLevel + 0.25;
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: () {
                    _pdfViewerController.zoomLevel = _pdfViewerController.zoomLevel - 0.25;
                  },
                ),
              ]
            : null,
      ),
      body: isPdf ? _buildPdfViewer() : _buildImageViewer(context),
    );
  }

  Widget _buildPdfViewer() {
    // Guard: Empty URL
    if (widget.fileUrl.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('لا يوجد ملف لعرضه', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    // Network PDF
    if (widget.fileUrl.startsWith('http://') || widget.fileUrl.startsWith('https://')) {
      return SfPdfViewer.network(
        widget.fileUrl,
        controller: _pdfViewerController,
        onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
          debugPrint('PDF load failed: ${details.error}');
        },
      );
    }

    // Local File PDF
    final file = File(widget.fileUrl);
    if (file.existsSync()) {
      return SfPdfViewer.file(
        file,
        controller: _pdfViewerController,
      );
    }

    // Local asset PDF fallback
    return SfPdfViewer.asset(
      widget.fileUrl,
      controller: _pdfViewerController,
    );
  }

  Widget _buildImageViewer(BuildContext context) {
    return Container(
      color: Colors.black, // Dark background for image viewing
      child: Center(
        child: InteractiveViewer(
          maxScale: 5.0,
          minScale: 0.5,
          child: _buildImageWidget(context),
        ),
      ),
    );
  }

  Widget _buildImageWidget(BuildContext context) {
    if (widget.fileUrl.startsWith('http')) {
      return Image.network(
        widget.fileUrl,
        headers: const {'User-Agent': 'HealthCareAppDemo/1.0'},
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: _imageErrorBuilder,
      );
    }

    final file = File(widget.fileUrl);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.contain,
        errorBuilder: _imageErrorBuilder,
      );
    }

    return _imageErrorBuilder(context, 'File not found', null);
  }

  Widget _imageErrorBuilder(BuildContext context, Object error, StackTrace? stackTrace) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.broken_image, size: 80, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          'تعذر تحميل الصورة',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade300,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
