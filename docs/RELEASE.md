# DEEN Android build and release

DEEN is a Flutter Android MVP. No production release, Play Console listing, hosted legal page, signing key, or CI run is claimed by this document.

## Local build

Prerequisites: Flutter/Dart versions matching `pubspec.yaml`, Android SDK and JDK 17.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Release candidate:

```bash
flutter build appbundle --release
```

The output is `build/app/outputs/bundle/release/app-release.aab`. Configure and protect a Play upload key using the official Android/Play documentation; do not commit keystores, signing credentials, or local `key.properties`.

## Production gates before any store upload

1. Run formatter, analyzer, full tests and release build on the release toolchain; inspect and resolve all warnings.
2. Audit the **merged** Android manifest and all bundled SDKs. The source manifest requests no runtime permissions, but plugin manifests can merge additional components or permissions.
3. Host public privacy policy, terms and support pages. The app id remains `com.track.app` to preserve the existing Android identity; decide on final package branding before submission.
4. Reconcile the Play Data safety form to the final bundle and SDK behavior; see `docs/PRIVACY_DATA_FLOW.md`.
5. Audit every religious source, language edition, content license, attribution, update cadence and review record. Do not promote the current unreviewed lessons as scholarly-approved content.
6. Obtain qualified human review for each content version and human translation review for every localized religious text. No approval, partnership, or scholarly review is in place in this repository.
7. Add reviewed store assets and accurate listing copy. Existing artwork and old tracker listing assets are not valid DEEN materials.
8. Test Android RTL, Arabic shaping, large font scale, TalkBack, contrast, low-end device performance, offline reading, external source-link failure and local data deletion on physical devices.
9. Run security and accessibility reviews; verify app signing, target API policy and Play Console requirements at submission time.
10. Roll out through internal testing first and review Android vitals before widening availability.

## Current limitations

- English interface only; no human-reviewed Urdu, Arabic, Bengali, Hindi, Indonesian or Malay translations have shipped.
- Six selected Arabic Quran excerpts are bundled verbatim from the linked Tanzil Navigator verse pages with the required notice; no full Quran corpus, translations, tafsir, Hadith wording or audio are bundled. The Navigator text type is not asserted as Uthmani.
- No hosted content CMS, reviewer accounts, backend, update service or production deployment infrastructure exists.
- Ten lessons are editorial drafts and are explicitly marked **Scholar review pending**.
- The legacy release/checklist materials in this repository were rewritten for DEEN, but all Play declarations still require verification against the actual release artifact.
