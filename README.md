# u_translator

[![pub package](https://img.shields.io/pub/v/u_translator.svg)](https://pub.dev/packages/u_translator)

Translate text in Flutter with Google Translate, free and without an API key.

> **Unofficial.** Not made or supported by Google. It uses public endpoints without a contract: Google can change, limit or block them at any time. For a service you can count on, use the official [Cloud Translation API](https://cloud.google.com/translate).

<img src="https://raw.githubusercontent.com/Fluttee/U-translator/master/resources/demo.gif" width="200" alt="The example app translating text" />

## Features

- One call to translate, the source language is found for you
- Errors you can handle: status code, timeout, no network
- `UTranslatorText`, `UTranslatorBuilder`, and `translate()` on `String`, `Text` and `RichText`
- `Text.rich` with styles, links and icons
- Long texts
- Android, iOS, web, macOS, Windows, Linux

## Supported services

| Service | Supported |
|:--|:-:|
| Google Translate (`translate.googleapis.com`) | ✅ |
| Google Translate (`clients5.google.com`) | ✅ |
| Yandex | Planned |
| AI and ML services | Planned |

More is planned, see the [roadmap](https://github.com/Fluttee/U-translator/blob/master/docs/ROADMAP.md).

## Install

```sh
flutter pub add u_translator
```

On macOS, add `com.apple.security.network.client` to both entitlements files. On Android, a release build needs the `INTERNET` permission in the main manifest.

## Use

### Translate a text

```dart
import 'package:u_translator/u_translator.dart';

final text = await UTranslator.instance.translate('Hello, World!', to: 'fr');
// Bonjour le monde!
```

It gives back the original text when it fails. To know why it failed, and the language of the original:

```dart
try {
  final result = await UTranslator.instance.translateOrThrow(
    'Hello, World!',
    to: 'fr',
  );
  print('${result.from}: ${result.text}'); // en: Bonjour le monde!
} on TranslationException catch (e) {
  print(e.statusCode); // 429 or 302: Google refuses this IP address for now
}
```

### Widgets

They show the original first, then the translation. A rebuild does not translate again, a change of the text or the language does.

```dart
UTranslatorText('Hello, World!', to: 'fr', style: style)

const Text('Hello, World!').translate(to: 'fr')

UTranslatorBuilder(
  text: 'Hello, World!',
  to: 'fr',
  onTranslatedBuilder: (context, translatedText) => Text(translatedText),
)
```

### Rich text

```dart
Text.rich(
  TextSpan(
    text: 'Please read the ',
    children: [
      TextSpan(text: 'terms', style: bold, recognizer: onTapTerms),
      const TextSpan(text: ' first.'),
    ],
  ),
).translate(to: 'fr')
```

`UTranslatorText.rich`, `RichText(...).translate()` and `UTranslatorSpanBuilder` do the same. The whole sentence is translated at once, and each piece keeps its style and its link. If Google loses a link or a widget, the original stays.

### One language for the whole app

Set it once, then leave out `to`:

```dart
await UTranslator.instance.init(outputLanguage: 'fr');

UTranslatorText('Hello, World!')
```

`init` is optional. Its other options:

| Option | Default | |
|:--|:--|:--|
| `service` | `TranslationServices.google` | `googleClient` uses another Google address |
| `timeout` | 15 seconds | How long to wait for an answer, with the retries |
| `retries` | 2 | Asks again when there is no network or Google is down (5xx), never on 429 |
| `enableLogging` | `false` | Prints the texts, in debug mode only |
| `client` | | Your own `http.Client` |
| `cache` | `MemoryTranslationCache()` | Where the translations are kept |

`UTranslator.instance.setOutputLanguage('vi')` changes the language later. Widgets without `to` are translated again.

The language codes are in `ULanguageList.languages`, more than 240 languages. Capitals do not matter, and `zh_CN` works like `zh-CN`.

### Cache

The last 500 texts are kept in memory until the app closes, so the same text is asked once.

```dart
await UTranslator.instance.clearCache();

// Keep more, or 0 to keep nothing
await UTranslator.instance.init(
  outputLanguage: 'fr',
  cache: MemoryTranslationCache(maxEntries: 2000),
);
```

To keep them on disk, implement `TranslationCache` (`read`, `write`, `clear`) with the storage of your app.

### In your tests

```dart
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

await UTranslator.instance.init(
  outputLanguage: 'fr',
  client: MockClient(
    (request) async => http.Response('[[["Bonjour","Hello"]],null,"en"]', 200),
  ),
);
```

## Good to know

- Call it from the user's device. Google refuses many server addresses, and a device that asks too much, with 429 or 302.
- The text goes to Google. Say so in your privacy policy, and do not send secrets.
- Nothing is saved on disk, unless you give it your own `TranslationCache`.
- Do not translate a whole app with it. Use [Flutter localizations](https://docs.flutter.dev/ui/internationalization) for your own texts, and this for what your users write.

## Issues

Found a bug or miss something? [Open an issue](https://github.com/Fluttee/U-translator/issues).

Made by Chung Xon with ❤️
