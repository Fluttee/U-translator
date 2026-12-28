import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/retry.dart';

import '../constants/endpoints/translation_endpoints.dart';
import '../core/exceptions/translation_exception.dart';
import '../models/translation_result.dart';

/// [TranslationService] abstract class that provides access to the Translation Service.
abstract class TranslationService {
  TranslationService({
    this.client,
    this.timeout = defaultTimeout,
    this.retries = defaultRetries,
  });

  static const defaultTimeout = Duration(seconds: 15);
  static const defaultRetries = 2;

  /// Sends the requests. If null, each request uses its own client.
  final http.Client? client;

  /// How long to wait for an answer, with the retries
  final Duration timeout;

  /// How many times to ask again when there is no network or the service is
  /// down (5xx). Never on 429: asking again makes it worse.
  final int retries;

  /// The endpoints for the translation service
  TranslationEndPoints get endPoints;

  /// The query parameters, without the text
  Map<String, String> query(String from, String to);

  /// Read the JSON answer from API, null if it holds no translation
  TranslationResult? parser(Object? json);

  /// Translate the given [text] from [from] language to [to] language.
  ///
  /// Throws a [TranslationException] if it fails.
  Future<TranslationResult> translate(
    final String text,
    final String from,
    final String to,
  ) async {
    final uri = Uri.https(
      endPoints.baseUrl,
      endPoints.translate,
      query(from, to),
    );

    final http.Response response;
    final ownClient = client == null ? http.Client() : null;
    var done = false;
    try {
      // The text is in the body: a long text does not fit in every URL.
      response = await RetryClient(
        client ?? ownClient!,
        retries: retries,
        when: (response) => !done && response.statusCode >= 500,
        whenError: (error, _) => !done && error is http.ClientException,
        onRetry: (_, __, ___) {
          // The timeout came during the delay: stop before the next request.
          if (done) {
            throw http.ClientException('No answer in time', uri);
          }
        },
      ).post(uri, body: {'q': text}).timeout(timeout);
    } on Exception catch (e) {
      throw TranslationException(message: 'No answer', cause: e);
    } finally {
      // After a timeout nobody waits for the answer: do not ask again.
      done = true;
      ownClient?.close();
    }

    if (response.statusCode != 200) {
      throw TranslationException(
        message: 'Failed to translate',
        statusCode: response.statusCode,
      );
    }

    TranslationResult? result;
    try {
      result = parser(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException catch (e) {
      throw TranslationException(
        message: 'Unknown answer',
        statusCode: response.statusCode,
        cause: e,
      );
    }

    if (result == null || result.text.isEmpty) {
      throw TranslationException(
        message: 'No translation in the answer',
        statusCode: response.statusCode,
      );
    }

    return result;
  }
}
