# DEEN

**A source-aware Islamic learning library for Muslims across Asia.** DEEN is a free, ad-free, account-free Flutter Android learning app focused on study paths, references and responsible source attribution—not prayer tracking, a Quran text mirror, or an AI authority.

## What is implemented

- Five destinations: Home, Learn, Quran, Hadith and Library.
- Ten original introductory learning modules with source references, searchable topics, visible review status, version labels, bookmarks and local reading progress.
- Search across lesson text, categories and religious references, including Qur’an reference search such as `2:177`.
- Quran includes six selected Arabic excerpts copied verbatim from the linked Tanzil Navigator verse pages under its published CC BY 3.0 terms, with the complete required notice bundled, visible attribution and direct source links. The exact text-type label is not asserted. The selection is not a complete Quran edition. No translation, tafsir or Hadith wording is reproduced because rights for those editions have not been cleared.
- Dark reading theme, responsive layouts, and an English-first interface. Noto Naskh Arabic is bundled for the six excerpt panels only; device-level Arabic shaping/rendering has not been validated.
- Bookmarks, progress and theme preference stored on-device using shared preferences. No account, analytics, ad SDK, tracking, location, health access or developer-operated network service is used by the DEEN entry point.
- Clear source/review limitations in the UI. The current lesson records are **not scholar-reviewed** and do not issue fatwas.

## Important launch boundary

This is a working, offline-first mobile MVP—not a deployed global platform. Only the English interface is available. Urdu, Arabic, Bengali, Hindi, Indonesian and Malay are planned, not shipped translations. Machine-translated religious content is not used.

The repository has no hosted CMS, qualified scholar partnership, or public multi-reviewer workflow. The local catalogue includes ten introductory modules, not fifty scholar-approved articles. Each carries version `0.1.0` and `Scholar review pending`; that is an honest warning, not an approval badge. A production content operation still needs the rights and review controls described in [`docs/CONTENT_WORKFLOW.md`](docs/CONTENT_WORKFLOW.md). Research limitations and consulted sources are in [`docs/RESEARCH.md`](docs/RESEARCH.md).

## Run locally

Prerequisites: Flutter stable / Dart matching `pubspec.yaml`, Android SDK, and JDK 17. The existing Android application ID remains `com.track.app` to avoid silently changing the installed app identity.

```bash
flutter pub get
flutter run
```

For an Android release build:

```bash
flutter build appbundle --release
```

Signing and Play Console preparation still require operator setup; see [`docs/RELEASE.md`](docs/RELEASE.md) and [`docs/PLAY_CHECKLIST.md`](docs/PLAY_CHECKLIST.md). Those legacy documents contain prior Track Pro details and must be reconciled before a DEEN store submission; do not use old listing copy, permissions, or privacy declarations.

## Test

```bash
dart format lib/deen_app.dart lib/deen lib/main.dart test/deen_test.dart
flutter analyze
flutter test
```

## Repository architecture

- `lib/deen/content.dart` — typed lesson/source records, review states and reference-aware local search.
- `lib/deen/library_state.dart` — local-only bookmarks, completion and theme persistence.
- `lib/deen_app.dart` — DEEN shell, reading surfaces, source links and accessible responsive UI.
- `docs/RESEARCH.md` — audience, platform, source and licensing desk research.
- `docs/CONTENT_WORKFLOW.md` — publication gate requirements and current CMS boundary.

The old tracker code and tests remain in the checkout to preserve existing work. They are not mounted or initialized by DEEN's entry point. Android launcher label and active manifest have been changed to DEEN and no longer request the previous tracker’s app permissions/components.
