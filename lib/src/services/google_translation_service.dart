import 'package:http/http.dart' as http;

import '../constants/endpoints/translation_endpoints.dart';
import '../core/exceptions/translation_exception.dart';
import '../core/utils/parser_utils.dart';
import 'translation_service.dart';

/// [GoogleTranslationService] class that provides access to the Google Translation Service.
class GoogleTranslationService extends TranslationService {
  GoogleTranslationService({required TranslationEndPoints enpoints})
      : _enpoints = enpoints;

  final TranslationEndPoints _enpoints;

  @override
  TranslationEndPoints get enpoints => _enpoints;

  @override
  Future<String> translate(
    final String text,
    final String from,
    final String to,
  ) async {
    try {
      final uri = Uri.https(
        enpoints.baseUrl,
        enpoints.translate,
        {
          'client': 'gtx',
          'dt': 't',
          'op': 'translate',
          'q': text,
          'sl': from,
          'tl': to,
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final body = response.body;
        return ParserUtils.parseGoogleTranslateResult(body) ?? text;
      }

      throw TranslationException(
        message: 'Failed to translate',
        statusCode: response.statusCode,
      );
    } catch (e) {
      rethrow;
    }
  }
}
