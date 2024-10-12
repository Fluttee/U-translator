# U_Translator

Unofficial translations for popular translation services

# Supported services

- [x] Unofficial Google translate API (translate.googleapis.com)
- [x] Unofficial Google translate Url (clients5.google.com)


# Supported features
|Feature|Supported|Note|
|:--|:-:|:--|
|Custom Text widget (`UTranslatorText`)|✅|Is rebuilt everytime the widget is rebuilt|
|Custom Builder widget (`UTranslatorBuilder`)|✅|Is rebuilt everytime the widget is rebuilt|
|Translate method (`UTranslator.instance`)|✅||
|Translate method (String extension)|✅||
|Translate method (Text widget extension)|✅|Is rebuilt everytime the widget is rebuilt|
|Custom `Text.rich` widget|❌||
|`Text.rich` widget extension|❌||
|Custom `RichText` widget|❌||
|`RichText` widget extension|❌||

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

# Demo

<img src="./resources/demo.gif" width="200" />

---
Made by Chung Xon with ❤️ :)