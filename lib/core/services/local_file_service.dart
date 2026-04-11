import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../utils/app_logger.dart';

class LocalFileService {
  static final LocalFileService _instance = LocalFileService._internal();
  factory LocalFileService() => _instance;
  LocalFileService._internal();

  /// Saves a file to the application's permanent documents directory.
  Future<String?> saveFileLocally(File file, String subFolder) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/$subFolder';
      final folder = Directory(folderPath);
      
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(file.path)}';
      final String filePath = '$folderPath/$fileName';
      
      final File localFile = await file.copy(filePath);
      AppLogger.info('File saved locally at: ${localFile.path}');
      
      // Ensure we return a clean system path, some platforms might return file://
      return localFile.path.replaceFirst('file://', '');
    } catch (e, stack) {
      AppLogger.error('Failed to save file locally', e, stack);
      return null;
    }
  }

  /// Deletes a local file if it exists.
  Future<void> deleteLocalFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.info('Local file deleted: $filePath');
      }
    } catch (e) {
      AppLogger.warning('Could not delete local file: $e');
    }
  }
}
