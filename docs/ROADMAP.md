# Roadmap

What is not done yet, in the order it makes sense. No dates. The version numbers are a plan, not a promise.

## 0.2.0: fewer requests

- [x] **Cache the answers.** A widget that is removed and created again asked Google again (a long list, a reopened screen).
  - Start in memory, with a limit on the number of texts. Key: text, `from`, `to`, service.
  - Two widgets with the same text at the same time should share one request.
  - Saving on disk: leave the storage to the app through a small interface, no database in this package.
- [x] **Clear the cache.** Comes with the cache.
- [x] **Retry when it fails.** Only for no network and 5xx, with a growing delay. The timeout covers all the tries, so a timeout is not tried again.
  - Not for 429, and no try on the other Google address: asking again makes it worse.

## 0.3.0: rich text

- [ ] `Text.rich` widget and extension. Today `Text.rich(...).translate()` comes back as it is.
- [ ] `RichText` widget and extension.
  - Open question: a sentence cut into spans loses its meaning when each span is translated alone, and the styles are lost when it is translated whole.
  - Checked on 2026-12-26: both addresses keep `<b>` and `<a href>` around the right words (one sentence, English to French and Vietnamese). So send the whole text with tags.
  - Still to check: nested tags, many spans, and `<` or `&` in the original text.

## Later: pronunciation

- [ ] **How to read the translation**, for example `Ohayō` for `おはよう`. A new field in `TranslationResult`.
  - Checked on 2026-12-26: `translate.googleapis.com` sends it when the request also has `dt=rm`, in a last piece without text. Not checked on `clients5.google.com`.

## Later: other services

- [ ] **Yandex.** Check first: is there an address without a key, and do its terms allow it?
- [ ] **AI and ML services.** They need a key, and a key must not be inside an app. Likely a public interface, so an app can plug in its own server.

## Before 1.0.0

- [x] Check the pub.dev score of 0.1.0: 160/160 on 2026-12-28.
- [x] Verified publisher: no, decided on 2026-12-28. A package moved to a publisher cannot go back to a personal account.
- [ ] Try the package on Windows and Linux. The example has no project for them.
- [ ] Move the example to `package:material_ui`: Flutter 3.50 marks `package:flutter/material.dart` as deprecated.
