/// Exception that is thrown when a translation fails
class TranslationException implements Exception {
  /// Creates an exception, usually by the package itself.
  const TranslationException({
    this.message,
    this.statusCode,
    this.cause,
  });

  /// What went wrong, for logs
  final String? message;

  /// The HTTP status of the answer, if there was one. 429 or 302 means that
  /// the service refuses this IP address for now.
  final int? statusCode;

  /// The error behind this one, such as a timeout or no network
  final Object? cause;

  @override
  String toString() {
    return 'Translation Exception: $message, statusCode: $statusCode, cause: $cause';
  }
}
