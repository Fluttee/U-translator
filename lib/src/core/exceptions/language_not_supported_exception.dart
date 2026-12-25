import 'translation_exception.dart';

/// Exception that is thrown when a language is not supported
class LanguageNotSupportedException extends TranslationException {
  /// Creates an exception, usually by the package itself.
  const LanguageNotSupportedException(
    this.language, {
    this.isOutputLanguage = false,
  });

  /// The language code that is not in the list
  final String? language;

  /// Whether it is the language to translate to
  final bool isOutputLanguage;

  @override
  String toString() {
    return 'Not supported language: $language ${isOutputLanguage ? '(output)' : '(source)'}';
  }
}
