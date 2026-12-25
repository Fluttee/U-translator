import 'translation_exception.dart';

/// Exception that is thrown when a language is not supported
class LanguageNotSupportedExeption extends TranslationException {
  const LanguageNotSupportedExeption(
    this.language, {
    this.isOutputLanguage = false,
  });

  final String? language;
  final bool isOutputLanguage;

  @override
  String toString() {
    return 'Not supported language: $language ${isOutputLanguage ? '(output)' : '(source)'}';
  }
}
