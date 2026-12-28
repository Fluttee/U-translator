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
- [ ] **When Google refuses, ask the other Google address once?** To decide.
  - For: the block is per address. Seen on 2026-12-26: 0 of 30 calls passed on `translate.googleapis.com`, 30 of 30 on `clients5.google.com`. A block can be a 302 too, not only a 429.
  - Against: the second address can translate worse.

## 0.2.0: rich text

- [x] `Text.rich` widget and extension.
- [x] `RichText` extension, and `UTranslatorSpanBuilder` for any other widget.
  - The problem: a sentence cut into spans loses its meaning when each span is translated alone, and the styles are lost when it is translated whole.
  - Checked on 2026-12-26: both addresses keep `<b>` and `<a href>` around the right words (one sentence, English to French and Vietnamese). So send the whole text with tags.
  - Checked on 2026-12-28, both addresses: numbered tags (`<a i=0>`) come back in the order of the new language, empty ones for widgets too. `&lt;` and `&amp;` come back as `<` and `&`.
  - Checked on 2026-12-29: 3 sentences in 12 languages, 35 of 36 could be read. The other one had a closing tag twice, which is read now.
  - Google can break a tag (seen with 26 one-word spans) or empty one (English to German). Then the original stays if a link or a widget is lost.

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
- [x] Move the example to `package:material_ui`. It needs Flutter 3.47, the package itself still works from 3.24.
