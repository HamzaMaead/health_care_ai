import 'dart:io';
import 'package:flutter/material.dart';
import 'app_logger.dart';

class SafeImage {
  /// Returns an [ImageProvider] for the given [urlOrPath].
  /// Gracefully handles missing local files and invalid URLs.
  static ImageProvider? provider(String? urlOrPath) {
    if (urlOrPath == null || urlOrPath.isEmpty) return null;

    if (urlOrPath.startsWith('http')) {
      return NetworkImage(urlOrPath);
    }

    try {
      // Robust path cleaning
      String cleanPath = urlOrPath;
      if (cleanPath.startsWith('file://')) {
        cleanPath = Uri.parse(cleanPath).toFilePath();
      }
      
      final file = File(cleanPath);
      if (file.existsSync()) {
        try {
          if (file.lengthSync() > 0) {
            return FileImage(file);
          }
        } catch (e) {
          AppLogger.warning('SafeImage: File exists but cannot be read at $cleanPath: $e');
        }
      }
      // If it's a local path but file doesn't exist, we just return null silently.
      // This happens when data synced from another device or local storage was cleared.
    } catch (e) {
      AppLogger.warning('SafeImage: Error parsing path $urlOrPath: $e');
    }

    return null;
  }

  /// Builds a [CircleAvatar] backgroundImage logic safely.
  static ImageProvider? avatarImage(String? urlOrPath) {
    return provider(urlOrPath);
  }
}
