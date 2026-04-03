import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2, 
      errorMethodCount: 8, 
      lineLength: 120, 
      colors: true, 
      printEmojis: true, 
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void info(String message) {
    _logger.i(message);
  }

  static void warning(String message) {
    _logger.w(message);
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  static void fatal(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Specialized method for catching global Flutter errors
  static void logFlutterError(dynamic errorDetails) {
    error('Flutter Error Caught', errorDetails.exception, errorDetails.stack);
  }

  /// Specialized method for catching platform platform dispatcher errors
  static void logPlatformError(Object errorDetails, StackTrace stackTrace) {
    error('Platform Error Caught', errorDetails, stackTrace);
  }
}
