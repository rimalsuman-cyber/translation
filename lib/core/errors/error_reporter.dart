import '../../utils/app_logger.dart';

class ErrorReporter {
  const ErrorReporter._();

  static void report(
    Object error, {
    StackTrace? stackTrace,
    String context = 'unknown',
  }) {
    AppLogger.error(
      'Unhandled error in $context',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
