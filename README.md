# U_Translator

Unofficial translations for popular translation services

# Supported services

|Service|Supported|Note|
|:--|:-:|:--|
|Unofficial Google translate API (translate.googleapis.com)|✅|Long text is already supported|
|Unofficial Google translate Url (clients5.google.com)|✅|Long text is already supported|
|Yandex|❌||
|Any AI/ML services|❌||


# Supported features
|Feature|Supported|Note|
|:--|:-:|:--|
|Custom Text widget (`UTranslatorText`)|✅|Is rebuilt everytime the widget is rebuilt|
|Custom Builder widget (`UTranslatorBuilder`)|✅|Is rebuilt everytime the widget is rebuilt|
|Translate method (`UTranslator.instance`)|✅||
|Translate method that throws (`translateOrThrow`)|✅|Also tells the source language|
|Translate method (String extension)|✅||
|Translate method (Text widget extension)|✅|Is rebuilt everytime the widget is rebuilt|
|Custom `Text.rich` widget|❌||
|`Text.rich` widget extension|❌||
|Custom `RichText` widget|❌||
|`RichText` widget extension|❌||
|Cache response|❌||
|Clear cache|❌||
|Retry if tranlation fails|❌||

# Usage

## Example
```dart
const String _kOriginalText =
    'Traveling introduces new cultures, broadens horizons, and creates connections.';
Text(
    _kOriginalText,
    style: textContentStyle,
),
```

## 1. Translate with UTranslatorText
```dart
UTranslatorText(
    _kOriginalText,
    style: textContentStyle,
    to: outputLanguage,
),
```

## 2. Translate with UTranslatorBuilder
```dart
UTranslatorBuilder(
    text: _kOriginalText,
    to: outputLanguage,
    onTranslatedBuilder: (context, translatedText) {
        return Text(
            translatedText,
            style: textContentStyle,
        );
    },
),
```

## 3. Translate with ValueNotifier with UTranslator instance
```dart
ValueNotifier<String> textNotifier = ValueNotifier(_kOriginalText);

UTranslator.instance.translate(
    textNotifier.value,
    to: _outputLanguageNotifier.value,
    onTranslated: (translatedText) {
        // Update the notifier when the translation is done
        textNotifier.value = translatedText;
    },
);

ValueListenableBuilder(
    valueListenable: textNotifier,
    builder: (context, translatedText, child) {
        return Text(
            translatedText,
            style: textContentStyle,
        );
    },
),
```

## 4. Translate with setState with String extension
```dart
String text = _kOriginalText;

_kOriginalText.translate(
    to: _outputLanguageNotifier.value,
    onTranslated: (translatedText) {
        // Update the UI when the translation is done
        setState(() {
            text = translatedText;
        });
    },
);

Text(
    text,
    style: textContentStyle,
),
```

## 5. Translate with text widget extension
```dart
Text(
    _kOriginalText,
    style: textContentStyle,
).translate(
    to: outputLanguage,
),
```

## 6. Know the source language and why it failed
```dart
try {
    final result = await UTranslator.instance.translateOrThrow(
        _kOriginalText,
        to: 'vi',
    );
    print('${result.from}: ${result.text}');
} on TranslationException catch (e) {
    print(e.statusCode); // 429: Google refuses this IP address for now
}
```

# Notes

- These Google endpoints are not official: Google can change or block them at any time. They need no key.
- Call them from the user's device. Google answers 429 to many server IP addresses.
- The text goes to Google: say so in your privacy policy.

# Demo

<img src="./resources/demo.gif" width="200" />

---
Made by Chung Xon with ❤️ :)