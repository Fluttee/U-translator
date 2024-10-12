import '../constants/endpoints/translation_endpoints.dart';

/// [TranslationService] abstract class that provides access to the Translation Service.
abstract class TranslationService {
  /// The endpoints for the translation service
  TranslationEndPoints get enpoints;

  /// Translate the given [text] from [from] language to [to] language if [to] is not null.
  Future<String> translate(
    final String text,
    final String from,
    final String to,
  );

  /// Parse the result from API
  Object? parser(Object? input);
}
