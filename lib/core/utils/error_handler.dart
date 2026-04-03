import 'package:flutter/material.dart';
import '../errors/failures.dart';
import '../theme/app_theme.dart';
import 'app_logger.dart';

class ErrorHandler {
  static String mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure _:
        return 'حدث خطأ في الخادم. يرجى المحاولة لاحقاً.';
      case NetworkFailure _:
        return 'يرجى التحقق من اتصالك بالإنترنت.';
      case CacheFailure _:
        return 'حدثت مشكلة في تحميل البيانات المحلية.';
      case ValidationFailure _:
        return failure.message;
      default:
        return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  static void showSnackBar(BuildContext context, Failure failure) {
    final message = mapFailureToMessage(failure);
    AppLogger.error('Showing Error SnackBar', failure.message);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.softCrimson,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Future<void> showErrorDialog(BuildContext context, Failure failure) {
    final message = mapFailureToMessage(failure);
    AppLogger.error('Showing Error Dialog', failure.message);

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.softCrimson, size: 28),
              const SizedBox(width: 8),
              const Text('تنبيه', style: TextStyle(color: AppTheme.softCrimson)),
            ],
          ),
          content: Text(message, style: const TextStyle(fontSize: 16)),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('حسنًا', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
