/// Translation Endpoints
abstract class TranslationEndPoints {
  /// Base URL of the translation service.
  /// Must be the domain only.
  /// Example: 'translate.google.com'
  String get baseUrl;

  /// Translate endpoint. Must start with '/'
  String get translate;
}
