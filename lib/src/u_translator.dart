import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'constants/enums/translation_services.dart';
import 'constants/languages/language_list.dart';
import 'constants/strings/string.dart';
import 'core/exceptions/exceptions.dart';
import 'core/translation_cache.dart';
import 'core/utils/log_utils.dart';
import 'models/translation_result.dart';
import 'services/translation_service.dart';
import 'services/translation_service_factory.dart';

/// Called with the translated text.
typedef OnTranslated = void Function(String);

/// Singleton class that provides access to the Translation Service.
class UTranslator {
  /// The one [instance]
  factory UTranslator() => _instance;
  UTranslator._();
  static final UTranslator _instance = UTranslator._();

  /// The one instance of this class
  static UTranslator get instance => _instance;

  /// The translation service to be used
  TranslationService _translationService =
      TranslationServiceFactory.create(TranslationServices.google);

  TranslationServices _service = TranslationServices.google;

  TranslationCache _cache = MemoryTranslationCache();

  /// The requests without an answer yet, so the same text shares one. A new
  /// map drops them: their answers are not saved.
  Map<String, Future<TranslationResult>> _pending = {};

  /// The writes to the cache that are not done yet
  final Set<Future<void>> _writes = {};

  /// The output language used for translation in the application's lifecycle
  /// If not provided, it will not translate the text, return the original text
  String? get outputLanguage => _outputLanguage.value;

  /// Tells when [outputLanguage] changes
  ValueListenable<String?> get outputLanguageListenable => _outputLanguage;
  final ValueNotifier<String?> _outputLanguage = ValueNotifier(null);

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
  /// [timeout] How long to wait for an answer, default is 15 seconds. The
  /// retries are in this time.
  ///
  /// [retries] How many times to ask again when there is no network or the
  /// service is down (5xx), default is 2. Use 0 to never ask again.
  ///
  /// [client] Sends the requests, for example a `MockClient` in tests
  ///
  /// [cache] Keeps the translations, default is a new [MemoryTranslationCache]
  Future<void> init({
    final TranslationServices service = TranslationServices.google,
    required String outputLanguage,
    final bool enableLogging = false,
    final Duration timeout = TranslationService.defaultTimeout,
    final int retries = TranslationService.defaultRetries,
    final http.Client? client,
    final TranslationCache? cache,
  }) async {
    RangeError.checkNotNegative(retries, 'retries');
    LogUtils.enableLogging = enableLogging;

    _service = service;
    _cache = cache ?? MemoryTranslationCache();
    _pending = {};
    _translationService = TranslationServiceFactory.create(
      service,
      client: client,
      timeout: timeout,
      retries: retries,
    );

    setOutputLanguage(outputLanguage);
    if (_outputLanguage.value == null) {
      LogUtils.printLog(
        LanguageNotSupportedException(outputLanguage, isOutputLanguage: true),
      );
    }
  }

  /// Set the output language used for translation in the application's lifecycle
  ///
  /// If null or not supported, it will not translate the text, return the original text
  ///
  /// The widgets without their own output language are translated again.
  ///
  /// Example:
  /// ```dart
  /// UTranslator.instance.setOutputLanguage('fr');
  /// ```
  void setOutputLanguage(String? outputLanguage) {
    _outputLanguage.value = ULanguageList.normalizeCode(outputLanguage);
  }

  /// Forget the saved translations.
  ///
  /// The widgets on the screen keep their text.
  Future<void> clearCache() async {
    _pending = {};
    // A write that ends after the clear would bring its text back.
    await Future.wait(_writes.toList());
    await _cache.clear();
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
    final TranslationResult result;
    try {
      result = await translateOrThrow(text, from: from, to: to);
    } catch (e) {
      LogUtils.printLog(e);
      return text;
    }

    onTranslated?.call(result.text);
    return result.text;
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
    final fromLanguage =
        ULanguageList.normalizeCode(from ?? StringConstant.auto);
    final toLanguage = ULanguageList.normalizeCode(to ?? _outputLanguage.value);

    if (fromLanguage == null) {
      throw LanguageNotSupportedException(from);
    }

    if (toLanguage == null || toLanguage == StringConstant.auto) {
      throw LanguageNotSupportedException(
        to ?? _outputLanguage.value,
        isOutputLanguage: true,
      );
    }

    // Nothing to translate: do not ask the service.
    if (text.trim().isEmpty) {
      return TranslationResult(text: text);
    }

    final key = '${_service.name}|$fromLanguage|$toLanguage|$text';
    final pending = _pending;

    return pending[key] ??= _load(key, text, fromLanguage, toLanguage)
        .whenComplete(() => unawaited(pending.remove(key)));
  }

  /// Saves [result]. It never throws.
  Future<void> _write(
    TranslationCache cache,
    String key,
    TranslationResult result,
  ) async {
    try {
      await cache.write(key, result);
    } catch (e) {
      LogUtils.printLog('Cannot write the cache: $e');
    }
  }

  /// The saved translation, or a new one from the service.
  Future<TranslationResult> _load(
    String key,
    String text,
    String fromLanguage,
    String toLanguage,
  ) async {
    final service = _translationService;
    final cache = _cache;
    final pending = _pending;

    try {
      final saved = await cache.read(key);
      if (saved != null) {
        return saved;
      }
    } catch (e) {
      LogUtils.printLog('Cannot read the cache: $e');
    }

    final result = await service.translate(text, fromLanguage, toLanguage);

    if (identical(pending, _pending)) {
      final write = _write(cache, key, result);
      _writes.add(write);
      await write;
      _writes.remove(write);
    }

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
