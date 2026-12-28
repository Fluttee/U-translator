import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:u_translator/u_translator.dart';

/// An answer as Google sends it: UTF-8 JSON.
http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

final _google = _json([
  [
    ['Xin chào. ', 'Hello. ', null, null, 3],
    ['Ứng dụng bị lỗi.', 'The app crashes.', null, null, 3],
  ],
  null,
  'en',
]);

Future<List<http.Request>> _init(
  FutureOr<http.Response> Function() answer, {
  TranslationServices service = TranslationServices.google,
  Duration timeout = const Duration(seconds: 5),
  int retries = 0,
  TranslationCache? cache,
}) async {
  final requests = <http.Request>[];
  await UTranslator.instance.init(
    service: service,
    outputLanguage: 'vi',
    timeout: timeout,
    retries: retries,
    cache: cache,
    client: MockClient((request) async {
      requests.add(request);
      return answer();
    }),
  );
  return requests;
}

Matcher _fails({int? status, Object? cause = anything}) => throwsA(
      isA<TranslationException>()
          .having((e) => e.statusCode, 'statusCode', status)
          .having((e) => e.cause, 'cause', cause),
    );

/// Each write waits until the test lets it go.
class _SlowCache extends MemoryTranslationCache {
  final Completer<void> gate = Completer();

  @override
  Future<void> write(String key, TranslationResult result) async {
    await gate.future;
    super.write(key, result);
  }
}

class _BrokenCache implements TranslationCache {
  @override
  Future<TranslationResult?> read(String key) async => throw StateError('disk');

  @override
  Future<void> write(String key, TranslationResult result) async =>
      throw StateError('disk');

  @override
  Future<void> clear() async {}
}

void main() {
  final translator = UTranslator.instance;

  test('joins the pieces and tells the source language', () async {
    final requests = await _init(() => _google);
    final result = await translator.translateOrThrow('Hello. The app crashes.');

    expect(result.text, 'Xin chào. Ứng dụng bị lỗi.');
    expect(result.from, 'en');
    final request = requests.single;
    expect(request.url.host, 'translate.googleapis.com');
    expect(request.url.queryParameters['sl'], 'auto');
    expect(request.url.queryParameters['tl'], 'vi');
  });

  test('sends the text in the body, not in the URL', () async {
    final requests = await _init(() => _google);
    final text = 'Lỗi & "treo" máy? ' * 500;
    await translator.translateOrThrow(text, from: 'vi', to: 'en');

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.bodyFields, {'q': text});
    expect(request.url.queryParameters, isNot(contains('q')));
    expect(request.url.queryParameters['tl'], 'en');
  });

  test('googleClient reads both answers', () async {
    await _init(
      () => _json([
        ['Xin chào', 'en'],
      ]),
      service: TranslationServices.googleClient,
    );
    final auto = await translator.translateOrThrow('Hello');
    expect(auto.text, 'Xin chào');
    expect(auto.from, 'en');

    await _init(
      () => _json(['Xin chào']),
      service: TranslationServices.googleClient,
    );
    final named = await translator.translateOrThrow('Hello', from: 'en');
    expect(named.text, 'Xin chào');
    expect(named.from, isNull);
  });

  group('failures', () {
    test('a refused request keeps its status', () async {
      await _init(() => _json(null, 429));
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(status: 429, cause: isNull),
      );
    });

    test('no network', () async {
      await _init(() => throw http.ClientException('offline'));
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(cause: isA<http.ClientException>()),
      );
    });

    test('no answer in time', () async {
      await _init(
        () => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 20),
      );
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(cause: isA<TimeoutException>()),
      );
    });

    test('an answer without a translation', () async {
      for (final service in TranslationServices.values) {
        for (final body in <Object?>[null, <Object?>[], 'x', <String, int>{}]) {
          await _init(() => _json(body), service: service);
          await expectLater(
            translator.translateOrThrow('Hello'),
            _fails(status: 200),
          );
        }
      }
      await _init(() => http.Response('<html></html>', 200));
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(status: 200, cause: isA<FormatException>()),
      );
    });

    test('an unknown language, without a request', () async {
      final requests = await _init(() => _google);
      for (final call in [
        () => translator.translateOrThrow('Hello', to: 'xx'),
        () => translator.translateOrThrow('Hello', to: 'auto'),
        () => translator.translateOrThrow('Hello', from: 'xx'),
      ]) {
        await expectLater(
          call(),
          throwsA(
            allOf(
              isA<TranslationException>(),
              isA<LanguageNotSupportedException>(),
            ),
          ),
        );
      }
      expect(requests, isEmpty);
    });

    test('translate gives back the original', () async {
      await _init(() => _json(null, 429));
      var called = false;
      final text = await translator.translate(
        'Hello',
        onTranslated: (_) => called = true,
      );
      expect(text, 'Hello');
      expect(called, isFalse);
    });
  });

  group('retries', () {
    test('no network, then 503, then an answer', () async {
      var count = 0;
      final requests = await _init(
        () => switch (count++) {
          0 => throw http.ClientException('offline'),
          1 => _json(null, 503),
          _ => _google,
        },
        retries: 2,
      );
      final result = await translator.translateOrThrow('Hello');
      expect(result.from, 'en');
      expect(requests, hasLength(3));
      expect(requests.last.bodyFields, {'q': 'Hello'});
    });

    test('gives up with the last failure', () async {
      final requests = await _init(() => _json(null, 500), retries: 1);
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(status: 500),
      );
      expect(requests, hasLength(2));
    });

    test('never on 429', () async {
      final requests = await _init(() => _json(null, 429), retries: 2);
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(status: 429),
      );
      expect(requests, hasLength(1));
    });

    test('stops at the timeout', () async {
      final requests = await _init(
        () => throw http.ClientException('offline'),
        timeout: const Duration(milliseconds: 100),
        retries: 5,
      );
      await expectLater(
        translator.translateOrThrow('Hello'),
        _fails(cause: isA<TimeoutException>()),
      );
      // The first retry was waiting for its delay of 500 ms.
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(requests, hasLength(1));
    });
  });

  group('cache', () {
    test('the same text is asked once', () async {
      final requests = await _init(() => _google);
      final first = await translator.translateOrThrow('Hello');
      final second = await translator.translateOrThrow('Hello');
      expect(second.text, first.text);
      expect(second.from, 'en');
      expect(requests, hasLength(1));

      await translator.translateOrThrow('Hello', to: 'fr');
      await translator.translateOrThrow('Hello', from: 'en');
      await translator.translateOrThrow('Bye');
      expect(requests, hasLength(4));
    });

    test('the same text at the same time shares one request', () async {
      final requests = await _init(() => _google);
      final texts = await Future.wait([
        translator.translate('Hello'),
        translator.translate('Hello'),
      ]);
      expect(texts.toSet(), {'Xin chào. Ứng dụng bị lỗi.'});
      expect(requests, hasLength(1));
    });

    test('a failure is shared but not kept', () async {
      var status = 500;
      final requests = await _init(
        () => status == 200 ? _google : _json(null, status),
      );
      await Future.wait([
        expectLater(translator.translateOrThrow('Hello'), _fails(status: 500)),
        expectLater(translator.translateOrThrow('Hello'), _fails(status: 500)),
      ]);
      expect(requests, hasLength(1));

      status = 200;
      expect((await translator.translateOrThrow('Hello')).from, 'en');
    });

    test('clearCache forgets, and drops a late answer', () async {
      final late = Completer<http.Response>();
      var first = true;
      final requests = await _init(() {
        if (first) {
          first = false;
          return late.future;
        }
        return _google;
      });
      final waiting = translator.translateOrThrow('Hello');
      await pumpEventQueue();
      await translator.clearCache();
      late.complete(_google);
      await waiting;

      await translator.translateOrThrow('Hello');
      expect(requests, hasLength(2));
      await translator.clearCache();
      await translator.translateOrThrow('Hello');
      expect(requests, hasLength(3));
    });

    test('clearCache waits for a write', () async {
      final cache = _SlowCache();
      final requests = await _init(() => _google, cache: cache);
      final waiting = translator.translateOrThrow('Hello');
      await pumpEventQueue();
      final cleared = translator.clearCache();
      cache.gate.complete();
      await Future.wait([waiting, cleared]);

      await translator.translateOrThrow('Hello');
      expect(requests, hasLength(2));
    });

    test('memory keeps the last used texts', () {
      const result = TranslationResult(text: 'x');
      final cache = MemoryTranslationCache(maxEntries: 2)
        ..write('a', result)
        ..write('b', result)
        ..read('a')
        ..write('c', result);
      expect(cache.read('a'), result);
      expect(cache.read('b'), isNull);
      expect(cache.read('c'), result);

      final off = MemoryTranslationCache(maxEntries: 0)..write('a', result);
      expect(off.read('a'), isNull);
    });

    test('a broken cache does not stop a translation', () async {
      await _init(() => _google, cache: _BrokenCache());
      expect((await translator.translateOrThrow('Hello')).from, 'en');
    });
  });

  test('init with an unknown language drops the one before', () async {
    await _init(() => _google);
    await translator.init(outputLanguage: 'xx');
    await expectLater(
      translator.translateOrThrow('Hello'),
      throwsA(isA<LanguageNotSupportedException>()),
    );
  });

  test('the output language can be changed and cleared', () async {
    final requests = await _init(() => _google);
    translator.setOutputLanguage('fr');
    await 'Hello'.translate();
    expect(requests.single.url.queryParameters['tl'], 'fr');

    for (final language in [null, 'xx']) {
      translator
        ..setOutputLanguage('fr')
        ..setOutputLanguage(language);
      expect(translator.outputLanguage, isNull);
      expect(await 'Hello'.translate(), 'Hello');
    }
    expect(requests, hasLength(1));
  });

  test('the String extension passes on its options', () async {
    final requests = await _init(() => _google);
    String? seen;
    final text = await 'Hello'.translate(
      from: 'en',
      to: 'de',
      onTranslated: (value) => seen = value,
    );
    expect(text, 'Xin chào. Ứng dụng bị lỗi.');
    expect(seen, text);
    expect(requests.single.url.queryParameters['sl'], 'en');
    expect(requests.single.url.queryParameters['tl'], 'de');
  });

  test('googleClient calls its own address', () async {
    final requests = await _init(
      () => _json(['Xin chào']),
      service: TranslationServices.googleClient,
    );
    await translator.translateOrThrow('Hello');
    expect(requests.single.url.host, 'clients5.google.com');
    expect(requests.single.bodyFields, {'q': 'Hello'});
  });

  test('translate calls back with the translation', () async {
    await _init(() => _google);
    String? seen;
    final text = await translator.translate(
      'Hello',
      onTranslated: (value) => seen = value,
    );
    expect(text, 'Xin chào. Ứng dụng bị lỗi.');
    expect(seen, text);
  });

  test('an error in the callback is not hidden', () async {
    await _init(() => _google);
    await expectLater(
      translator.translate('Hello', onTranslated: (_) => throw StateError('x')),
      throwsStateError,
    );
  });

  test('a blank text is not sent', () async {
    final requests = await _init(() => _google);
    expect((await translator.translateOrThrow(' \n')).text, ' \n');
    expect(requests, isEmpty);
  });

  test('sends the code as Google writes it', () async {
    final requests = await _init(() => _google);
    await translator.translateOrThrow('Hello', from: 'EN', to: 'zh_tw');
    expect(requests.single.url.queryParameters['sl'], 'en');
    expect(requests.single.url.queryParameters['tl'], 'zh-TW');

    translator.setOutputLanguage('PT_pt');
    expect(translator.outputLanguage, 'pt-PT');
  });

  test('capitals and _ do not matter in a language code', () {
    for (final code in ULanguageList.languages.keys) {
      for (final written in [
        code,
        code.toLowerCase(),
        code.toUpperCase(),
        code.replaceAll('-', '_'),
      ]) {
        expect(ULanguageList.normalizeCode(written), code);
        expect(ULanguageList.isSupportedLanguage(written), isTrue);
      }
    }
    for (final code in [null, '', 'xx', 'zh-XX']) {
      expect(ULanguageList.normalizeCode(code), isNull);
      expect(ULanguageList.isSupportedLanguage(code), isFalse);
    }
  });

  test('names a language code with capitals', () {
    expect(ULanguageList.getLanguageName('zh-CN'), 'Chinese (Simplified)');
    expect(ULanguageList.getLanguageName('auto'), 'Auto Detect');
    expect(ULanguageList.getLanguageName('EN'), 'English');
    expect(ULanguageList.getLanguageName('xx'), isNull);
  });
}
