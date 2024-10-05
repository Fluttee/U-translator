/// Exception that is thrown when a language is not supported
class LanguageNotSupportedExeption implements Exception {
  LanguageNotSupportedExeption(this.language, {this.isOutputLanguage = false});

  final String? language;
  final bool isOutputLanguage;

  @override
  String toString() {
    return 'Not supported language: $language ${isOutputLanguage ? '(output)' : '(source)'}';
  }
}
