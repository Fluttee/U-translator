# Roadmap

What is not done yet, in the order it makes sense. No dates. The version numbers are a plan, not a promise.

## 0.2.0: fewer requests

- [x] **Cache the answers.** A widget that is removed and created again asked Google again (a long list, a reopened screen).
  - Start in memory, with a limit on the number of texts. Key: text, `from`, `to`, service.
  - Two widgets with the same text at the same time should share one request.
  - Saving on disk: leave the storage to the app through a small interface, no database in this package.
- [x] **Clear the cache.** Comes with the cache.
- [x] **Retry when it fails.** Only for no network and 5xx, with a growing delay. The timeout covers all the tries, so a timeout is not tried again.
  - Not for 429: asking the same address again makes it worse.

## 0.2.0: rich text

- [x] `Text.rich` widget and extension.
- [x] `RichText` extension, and `UTranslatorSpanBuilder` for any other widget.
  - The problem: a sentence cut into spans loses its meaning when each span is translated alone, and the styles are lost when it is translated whole.
  - Checked on 2026-12-26: both addresses keep `<b>` and `<a href>` around the right words (one sentence, English to French and Vietnamese). So send the whole text with tags.
  - Checked on 2026-12-28, both addresses: numbered tags (`<a i=0>`) come back in the order of the new language, empty ones for widgets too. `&lt;` and `&amp;` come back as `<` and `&`.
  - Checked on 2026-12-29: 3 sentences in 12 languages, 35 of 36 could be read. The other one had a closing tag twice, which is read now.
  - Google can break a tag (seen with 26 one-word spans) or empty one (English to German). Then the original stays if a link or a widget is lost.

## 0.3.0: when Google refuses

- [ ] **`fallbackService` in `init`: ask the other Google address once.** For later, agreed on 2026-12-29. Off by default (null), the app names the service to ask.
  - For: the block is per address. Seen on 2026-12-26: 0 of 30 calls passed on `translate.googleapis.com`, 30 of 30 on `clients5.google.com`. Seen again on 2026-12-29, as a 302.
  - Against: the second address can translate worse, and `service` is the choice of the app.
  - When: any status but 200 and 5xx, or a 200 that is not JSON. Not for a timeout. On the web a refusal can look like no network.
  - Remember a refusal for 5 minutes, so each text does not ask the blocked address first.
  - Start in `UTranslator` (`lib/src/u_translator.dart`: `init`, the cache key) and `TranslationService`.
  - Tests: one more call after a 302, 429 or a page that is not JSON, none after a 500 or a timeout; nothing changes when it is null; two widgets with the same text share the call.
  - One timeout for both calls. If both fail, throw the error of the first one. Keep each answer in the cache under the service that gave it.

## Later: pronunciation

- [ ] **How to read the translation**, for example `Ohayō` for `おはよう`. A new field in `TranslationResult`.
  - Checked on 2026-12-26: `translate.googleapis.com` sends it when the request also has `dt=rm`, in a last piece without text. Not checked on `clients5.google.com`.

## Later: other services

- [ ] **Yandex.** Check first: is there an address without a key, and do its terms allow it?
- [ ] **AI and ML services.** They need a key, and a key must not be inside an app. Likely a public interface, so an app can plug in its own server.

## Before 1.0.0

- [x] Check the pub.dev score of 0.1.0: 160/160 on 2026-12-28.
- [x] Verified publisher: no, decided on 2026-12-28. A package moved to a publisher cannot go back to a personal account.
- [ ] Try the package on Windows and Linux. The example has a project for both since 2026-12-28, made on a Mac: never built or run yet.
- [ ] Look at the example on the web: 0.2.0 was only built for it, not opened.
- [ ] Example in landscape on a small phone (Pixel 7a): the bottom bar covers part of the input box.
- [x] Move the example to `package:material_ui`. It needs Flutter 3.47, the package itself still works from 3.24.
