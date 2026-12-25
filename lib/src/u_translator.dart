import 'package:http/http.dart' as http;

import 'constants/enums/translation_services.dart';
import 'constants/languages/language_list.dart';
import 'constants/strings/string.dart';
import 'core/exceptions/exceptions.dart';
import 'core/utils/log_utils.dart';
import 'models/translation_result.dart';
import 'services/translation_service.dart';
import 'services/translation_service_factory.dart';

typedef OnTranslated = void Function(String);

/// Singleton class that provides access to the Translation Service.
class UTranslator {
  factory UTranslator() => _instance;
  UTranslator._();
  static final UTranslator _instance = UTranslator._();
  static UTranslator get instance => _instance;

  /// The translation service to be used
  TranslationService _translationService =
      TranslationServiceFactory.create(TranslationServices.google);

  /// The output language used for translation in the application's lifecycle
  /// If not provided, it will not translate the text, return the original text
  String? _outputLanguage;

  /// Initialize the [UTranslator] instance
  ///
  /// Only needed to change the defaults. It can be called again.
  ///
  /// [service] The translation service to be used, default is [TranslationServices.google]
  ///
  /// [outputLanguage] The output language used for translation in the application's lifecycle
  /// If not supported, it will not translate the text, return the original text
  ///
  /// [enableLogging] Whether to enable logging to show details error messages, default is false.
  /// The log has the original and the translated text, in debug mode only.
  ///
  /// [timeout] How long to wait for an answer, default is 15 seconds
  ///
  /// [client] Sends the requests, for example a `MockClient` in tests
  Future<void> init({
    final TranslationServices service = TranslationServices.google,
    required String outputLanguage,
    final bool enableLogging = false,
    final Duration timeout = TranslationService.defaultTimeout,
    final http.Client? client,
  }) async {
    LogUtils.enableLogging = enableLogging;

    _translationService = TranslationServiceFactory.create(
      service,
      client: client,
      timeout: timeout,
    );

    if (ULanguageList.isSupportedLanguage(outputLanguage)) {
      _outputLanguage = outputLanguage;
    } else {
      _outputLanguage = null;
      LogUtils.printLog(
        LanguageNotSupportedExeption(outputLanguage, isOutputLanguage: true),
      );
    }
  }

  /// Set the output language used for translation in the application's lifecycle
  ///
  /// If not provided, it will not translate the text, return the original text
  ///
  /// Example:
  /// ```dart
  /// UTranslator.instance.setOutputLanguage('fr');
  /// ```
  void setOutputLanguage(String? outputLanguage) {
    if (ULanguageList.isSupportedLanguage(outputLanguage)) {
      _outputLanguage = outputLanguage;
    }
  }

  /// Translate the given [text] from [from] language to [to] language if [to] is not null.
  ///
  /// If [from] is not provided, it will default to [StringConstant.auto]
  ///
  /// If [to] is null, it will use the output language set in [init].
  ///
  /// If [onTranslated] is not null, it will call [onTranslated] with the translated text.
  ///
  /// If translation fails, it will return the original [text]. Use
  /// [translateOrThrow] to know that it failed.
  ///
  /// Example:
  /// ```dart
  /// await UTranslator.instance.translate(
  ///   'Hello, World!',
  ///   from: 'en',
  ///   to: 'fr',
  /// );
  /// ```
  ///
  /// Output:
  /// ```text
  /// Bonjour le monde!
  /// ```
  Future<String> translate(
    final String text, {
    final String? from,
    final String? to,
    OnTranslated? onTranslated,
  }) async {
    try {
      final result = await translateOrThrow(text, from: from, to: to);
      onTranslated?.call(result.text);
      return result.text;
    } catch (e) {
      LogUtils.printLog(e);
    }

    return text;
  }

  /// Like [translate], but it also tells the language of the original text,
  /// and throws a [TranslationException] if translation fails.
  ///
  /// Example:
  /// ```dart
  /// try {
  ///   final result = await UTranslator.instance.translateOrThrow(
  ///     'Hello, World!',
  ///     to: 'fr',
  ///   );
  ///   print('${result.from}: ${result.text}'); // en: Bonjour le monde!
  /// } on TranslationException catch (e) {
  ///   print(e.statusCode);
  /// }
  /// ```
  Future<TranslationResult> translateOrThrow(
    final String text, {
    final String? from,
    final String? to,
  }) async {
    final fromLanguage = from ?? StringConstant.auto;
    final toLanguage = to ?? _outputLanguage;

    if (!ULanguageList.isSupportedLanguage(fromLanguage)) {
      throw LanguageNotSupportedExeption(fromLanguage);
    }

    if (toLanguage == null ||
        toLanguage.toLowerCase() == StringConstant.auto ||
        !ULanguageList.isSupportedLanguage(toLanguage)) {
      throw LanguageNotSupportedExeption(toLanguage, isOutputLanguage: true);
    }

    // Nothing to translate: do not ask the service.
    if (text.trim().isEmpty) {
      return TranslationResult(text: text);
    }

    final result = await _translationService.translate(
      text,
      fromLanguage,
      toLanguage,
    );

    LogUtils.printLog('''
=============================================================================
Translated from "${result.from ?? fromLanguage}" to "$toLanguage"
-----------------------------------------------------------------------------
Original text: $text
-----------------------------------------------------------------------------
Translated text: ${result.text}
=============================================================================
''');

    return result;
  }
}
