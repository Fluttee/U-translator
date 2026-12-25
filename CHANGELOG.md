## 0.1.0

* New `translateOrThrow`: throws a `TranslationException` when it fails, and tells the language of the original text.
* It stops waiting for an answer after 15 seconds. Change it with `timeout` in `init`.
* The text is sent in the body, not in the URL.
* `init` is optional, can be called again, and takes an HTTP `client` for tests.
* Fix: `googleClient` returned the original text when `from` was set.
* Fix: `ULanguageList.getLanguageName` returned null for `zh-CN` and `zh-TW`.
* The exceptions are exported. `LanguageNotSupportedExeption` is a `TranslationException`.

## 0.0.1

* First version: Google Translate without a key, with widgets and extensions.
