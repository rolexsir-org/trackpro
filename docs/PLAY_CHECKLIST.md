# Google Play submission checklist — Track Pro

Verify each item against the **current** Play Console requirements at release
time; policies move. Items marked ⚠ are known open items for this app.
Technical readiness ≠ account eligibility, policy approval or publication.

> **Repository status (2026-11-29): the app is a free release** — no
> subscriptions, no billing service to deploy, no verification backend. What
> remains on this list is ordinary Play-side work: keystore, hosted legal pages,
> store assets. No Flutter artifact has ever been built and CI is not active;
> this checklist is the Play Console side only.

## Repository & CI (prerequisites)
- [ ] **CI activated** — `.github/workflows/ci.yml` is on the remote and has run green (format, codegen freshness, analyze, test, Python gates, Node billing-server suite [archived code, kept green], release APK/AAB). It is staged in `ci/workflows/` but **not active** (moving it to `.github/workflows/` was rejected for lack of the `workflows` permission). See `ci/README.md`.
- [ ] **Flutter gates have actually run** — `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release`. None has ever run in this repository.
- [ ] **Upload keystore exists** and `android/key.properties` is configured (git-ignored). Verify the AAB certificate is not "Android Debug".
- [ ] **`release-defines.json` exists** with HTTPS `TRACK_TERMS_URL`, `TRACK_PRIVACY_URL` and `TRACK_SUPPORT_EMAIL` (no verification define — the free release has no billing backend; see `MONETIZATION.md`).
- [ ] **Privacy policy and terms hosted** at public HTTPS URLs (the app falls back to a bundled sheet, but Play requires a URL).
- [ ] **License file** — the repository has no `LICENSE`; add one before publishing the source.
- [ ] **Wear claim resolved** — do not claim a Wear tile anywhere in the listing; the only Wear code is in `android_overlay/wear/` and is not in the build.

## Identity & artifact
- [ ] Application ID `com.track.app` — permanent, matches `_packageName` in `lib/main.dart`.
- [ ] `versionCode` strictly greater than every previous upload (`pubspec.yaml` `+n`).
- [ ] AAB built with `--dart-define-from-file=release-defines.json` and signed with the **upload keystore** (verify: `keytool -printcert -jarfile app-release.aab` shows your cert, not "Android Debug").
- [ ] Play App Signing enrolled at first upload; R8 `mapping.txt` uploaded for the release.
- [ ] Target API: targetSdk 36 — confirm it meets the current Play target-API deadline at submission time.
- [ ] 64-bit: Flutter ships arm64-v8a — confirmed in CI artifact check.

## App content declarations (Play Console → App content)
- [ ] **Privacy policy URL** — must be live, public, HTTPS (⚠ must be hosted before submission; the same URL goes in `TRACK_PRIVACY_URL`).
- [ ] **Data safety form** — truthful baseline for this app: all tracker data stored locally (SQLite, no cloud sync, backups disabled); the app makes no developer-operated network call; Health Connect data (steps/sleep/weight) read-only, never leaves the device; no ads SDK, no third-party analytics SDK, no third-party data sharing. "No analytics SDK" means **none that we integrated** — it is not a claim that the process never contacts Google: Play services and the Health Connect client ship their own Clearcut/CCT transport, which logs SDK diagnostics to `firebaselogging.googleapis.com`. Verify with `adb logcat | grep -iE 'cct|firebaselogging'` on a release build and word the policy accordingly. Cross-check `docs/PRIVACY_DATA_FLOW.md` §2.
- [ ] **Health apps / Health Connect declaration** — required because the app requests `android.permission.health.READ_*`. Complete the Health Connect data-use declaration; expect extra review.
- [ ] **Foreground service (`specialUse`)** — written justification for the Focus Lock session detector (user-started, user-visible session; subtype `focus_session_detector`). ⚠ Rejection here is a release blocker.
- [ ] **ACTIVITY_RECOGNITION / Physical activity** permission declaration (step counting).
- [ ] **PACKAGE_USAGE_STATS** — App needs the Usage Access sensitive-permission declaration (Focus Lock: detect foreground app chosen by the user). ⚠ High-scrutiny permission; justification text should mirror the manifest rationale.
- [ ] **SYSTEM_ALERT_WINDOW** — declared use: user-started focus covering panel.
- [ ] **Ads declaration**: no ads.
- [ ] **Content rating questionnaire** (likely "Everyone"; health & fitness category).
- [ ] **News/COVID/financial/government**: not applicable — answer "no".
- [ ] **Account deletion requirement**: app has **no accounts** — answer "no account creation". Local data deletion exists in Settings → Data.

## Monetisation
- [ ] **Declare "No in-app purchases"** — the app has no purchases of any kind (`MONETIZATION.md`). Verify with `grep -rn "in_app_purchase\|com.android.vending" android/app/src/main/AndroidManifest.xml pubspec.yaml` (expect no matches).
- [ ] No subscription products exist in Play Console for this app; if any were ever created under a prior draft, delete them.

## Store listing
- [ ] **No store assets exist in the repo** — zero PNG/JPG/WebP files. Create: app icon 512×512, feature graphic 1024×500, ≥ 2 phone screenshots (8 recommended), short + full description, category, support email, "What's new".
- [ ] Category: Health & Fitness (or Productivity — pick once, keep).
- [ ] Support email (same as `TRACK_SUPPORT_EMAIL`).

## Review access & rollout
- [ ] App access: no login → "All functionality available without special access". No reviewer note needed — every feature is free.
- [ ] Track order: internal testing → closed testing → production. New personal accounts must meet Play's closed-testing requirement (14 days / 12+ testers at the time of writing — verify current rule).
- [ ] Staged rollout (e.g. 10% → 50% → 100%) with Android vitals watched between stages.
- [ ] Pre-launch report reviewed (Play runs it automatically on upload).

## Must never ship
- [ ] No keystore/passwords/`key.properties` in the repo (git-ignored; verify `git ls-files | grep -Ei 'jks|keystore|key.properties'` is empty).
- [ ] No demo/seeded data path (removed at source — `EntryRepository.bootstrap()` takes no seeder).
- [ ] No `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` unless `NotificationService(exactScheduling: true)` is ever enabled — then the Console exact-alarm declaration is mandatory.
