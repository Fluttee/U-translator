import 'constants/enums/translation_services.dart';
import 'constants/languages/language_list.dart';
import 'constants/strings/string.dart';
import 'core/exceptions/language_not_supported_exeption.dart';
import 'core/utils/log_utils.dart';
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
  late final TranslationService? _translationService;

  /// The output language used for translation in the application's lifecycle
  /// If not provided, it will not translate the text, return the original text
  String? _outputLanguage;

  /// Initialize the [UTranslator] instance
  ///
  /// This method must be called before using [UTranslator]
  ///
  /// [service] The translation service to be used, default is [TranslationServices.google]
  ///
  /// [outputLanguage] The output language used for translation in the application's lifecycle
  /// If not provided, it will not translate the text, return the original text
  ///
  /// [enableLogging] Whether to enable logging to show details error messages, default is false
  Future<void> init({
    final TranslationServices service = TranslationServices.google,
    required String outputLanguage,
    final bool enableLogging = false,
  }) async {
    LogUtils.enableLogging = enableLogging;

    try {
      _translationService = TranslationServiceFactory.create(service);

      if (ULanguageList.isSupportedLanguage(outputLanguage)) {
        _outputLanguage = outputLanguage;
      } else {
        throw LanguageNotSupportedExeption(
          outputLanguage,
          isOutputLanguage: true,
        );
      }
    } catch (e) {
      LogUtils.printLog(e);
    }
  }

  /// Set the output language used for translation in the application's lifecycle
  ///
  /// If not provided, it will not translate the text, return the original text
  ///
  /// Example:
  /// ```dart
  /// await UTranslator.instance.setOutputLanguage('fr');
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
  /// If translation fails, it will return the original [text].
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
  /// Bonjour, Monde!
  /// ```
  Future<String> translate(
    final String text, {
    final String? from,
    final String? to,
    OnTranslated? onTranslated,
  }) async {
    try {
      final fromLanguage = from ?? StringConstant.auto;
      final toLanguage = to ?? _outputLanguage;

      if (toLanguage == null || toLanguage.isEmpty) {
        return text;
      }

      if (!ULanguageList.isSupportedLanguage(fromLanguage)) {
        throw LanguageNotSupportedExeption(fromLanguage);
      }

      if (!ULanguageList.isSupportedLanguage(toLanguage)) {
        throw LanguageNotSupportedExeption(
          toLanguage,
          isOutputLanguage: true,
        );
      }

      final translatedText = await _translationService?.translate(
        text,
        fromLanguage,
        toLanguage,
      );

      if (translatedText != null && translatedText.isNotEmpty) {
        onTranslated?.call(translatedText);
      }

      LogUtils.printLog('''
=============================================================================
Translated from "$fromLanguage" to "$toLanguage"
-----------------------------------------------------------------------------
Original text: $text
-----------------------------------------------------------------------------
Translated text: $translatedText
=============================================================================
''');

      return translatedText ?? text;
    } catch (e) {
      LogUtils.printLog(e);
    }

    return text;
  }
}
