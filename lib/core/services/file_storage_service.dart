import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../utils/app_logger.dart';
import 'local_file_service.dart';

class ImageUploadResult {
  final String localPath;
  final String? cloudUrl;

  ImageUploadResult({required this.localPath, this.cloudUrl});
}

class FileStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final LocalFileService _localService = LocalFileService();

  /// Handles profile image processing: Saves locally and attempts Firebase Upload.
  Future<ImageUploadResult?> handleProfileImage({
    required String uid,
    required File imageFile,
    String? profileId,
  }) async {
    if (!imageFile.existsSync()) {
      AppLogger.error('Upload failed: File does not exist', null, StackTrace.current);
      return null;
    }

    try {
      // 1. Save locally first (Always succeeds and is fast)
      final localPath = await _localService.saveFileLocally(imageFile, 'profiles/$uid');
      if (localPath == null) return null;

      // 2. Attempt Firebase Upload
      String? cloudUrl;
      try {
        final String fileName = profileId ?? 'main';
        final String path = 'profiles/$uid/$fileName.jpg';
        final ref = _storage.ref().child(path);
        
        final metadata = SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'userId': uid},
        );
        
        await ref.putFile(imageFile, metadata);
        cloudUrl = await ref.getDownloadURL();
        AppLogger.info('Profile image uploaded to Firebase: $cloudUrl');
      } catch (cloudError) {
        AppLogger.warning('Firebase upload failed, will use local only for now: $cloudError');
      }

      return ImageUploadResult(localPath: localPath, cloudUrl: cloudUrl);
    } catch (e, stack) {
      AppLogger.error('Failed to handle profile image', e, stack);
      return null;
    }
  }

  /// Uploads a medical record file to Firebase Storage AND saves a local copy.
  Future<ImageUploadResult?> handleMedicalFile({
    required String uid,
    required File file,
    required String category, 
  }) async {
    if (!file.existsSync()) {
      AppLogger.error('File not found: ${file.path}', null, StackTrace.current);
      return null;
    }

    try {
      // 1. Save locally first
      final localPath = await _localService.saveFileLocally(file, 'medical_records/$uid/$category');
      if (localPath == null) return null;

      // 2. Attempt Firebase Upload
      String? cloudUrl;
      try {
        final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        final String originalName = file.path.split('/').last;
        final String path = 'medical_records/$uid/$category/${timestamp}_$originalName';
        
        final ref = _storage.ref().child(path);
        
        String contentType = 'application/octet-stream';
        if (path.toLowerCase().endsWith('.pdf')) contentType = 'application/pdf';
        else if (path.toLowerCase().endsWith('.jpg') || path.toLowerCase().endsWith('.jpeg')) contentType = 'image/jpeg';
        else if (path.toLowerCase().endsWith('.png')) contentType = 'image/png';

        final metadata = SettableMetadata(contentType: contentType);
        await ref.putFile(file, metadata);
        
        cloudUrl = await ref.getDownloadURL();
        AppLogger.info('Medical file uploaded to Firebase: $cloudUrl');
      } catch (cloudError) {
        AppLogger.warning('Firebase medical upload failed, using local copy: $cloudError');
      }

      return ImageUploadResult(localPath: localPath, cloudUrl: cloudUrl);
    } catch (e, stack) {
      AppLogger.error('Failed to handle medical file', e, stack);
      return null;
    }
  }

  Future<void> deleteProfileImage(String url) async {
    try {
      if (url.startsWith('http')) {
        final ref = _storage.refFromURL(url);
        await ref.delete();
      } else {
        await _localService.deleteLocalFile(url);
      }
    } catch (e) {
      AppLogger.warning('Could not delete image: $e');
    }
  }
}
