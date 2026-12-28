import 'dart:async';

import '../models/translation_result.dart';

/// Keeps the translations, so the same text is not asked twice.
///
/// Implement it to save them on disk, and give it to `UTranslator.init`. An
/// error thrown here does not stop a translation.
abstract interface class TranslationCache {
  /// The translation saved for [key], null if there is none
  FutureOr<TranslationResult?> read(String key);

  /// Saves the translation for [key].
  ///
  /// The [key] holds the service, both languages and the original text.
  FutureOr<void> write(String key, TranslationResult result);

  /// Forgets every translation.
  FutureOr<void> clear();
}

/// Keeps the translations in memory, until the app closes.
class MemoryTranslationCache implements TranslationCache {
  /// Creates a cache for the last [maxEntries] texts, 0 to keep nothing.
  MemoryTranslationCache({this.maxEntries = 500})
      : assert(maxEntries >= 0, 'maxEntries cannot be negative');

  /// How many texts to keep. The one not used for the longest time goes first.
  final int maxEntries;

  /// From the oldest use to the last one
  final Map<String, TranslationResult> _results = {};

  @override
  TranslationResult? read(String key) {
    final result = _results.remove(key);
    if (result != null) {
      _results[key] = result;
    }
    return result;
  }

  @override
  void write(String key, TranslationResult result) {
    _results
      ..remove(key)
      ..[key] = result;
    if (_results.length > maxEntries) {
      _results.remove(_results.keys.first);
    }
  }

  @override
  void clear() => _results.clear();
}
