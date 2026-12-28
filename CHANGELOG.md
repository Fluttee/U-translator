## 0.2.0

* It asks again, two times, when there is no network or Google is down (5xx). Change it with `retries` in `init`.

## 0.1.0

First version on pub.dev.

* Google Translate without an API key: `translate.googleapis.com` (default) or `clients5.google.com`.
* `UTranslator.instance.translate` gives back the original text when it fails.
* `UTranslator.instance.translateOrThrow` throws a `TranslationException` when it fails, and tells the language of the original text.
* `UTranslatorText`, `UTranslatorBuilder`, and `translate()` on `String` and `Text`.
* More than 240 languages. Capitals do not matter in a code, and `zh_CN` works like `zh-CN`.
* It stops waiting for an answer after 15 seconds. Change it with `timeout` in `init`.
