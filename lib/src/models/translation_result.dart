/// A translated text
class TranslationResult {
  /// Creates a result.
  const TranslationResult({required this.text, this.from});

  /// The translated text
  final String text;

  /// The language of the original text, when the service tells it
  final String? from;

  @override
  String toString() => 'TranslationResult(from: $from, text: $text)';
}
