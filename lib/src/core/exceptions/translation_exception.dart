/// Exception that is thrown when a translation fails
class TranslationException implements Exception {
  const TranslationException({
    this.message,
    this.statusCode,
  });

  final String? message;
  final int? statusCode;

  @override
  String toString() {
    return 'Translation Exception: $message, statusCode: $statusCode';
  }
}
