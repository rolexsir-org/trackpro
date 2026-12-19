# DEEN privacy and data flow

This document describes the DEEN entry point (`lib/main.dart` → `lib/deen_app.dart`), not the legacy tracker modules retained in the checkout. Re-check the merged Android manifest and plugin SDK behavior before every release.

## Data stored on device

| Data | Storage | Purpose |
|---|---|---|
| Bookmarked lesson IDs | Android app-private shared preferences | Find saved material |
| Completed lesson IDs | Android app-private shared preferences | Optional reading progress |
| Dark theme preference | Android app-private shared preferences | Display preference |

There is no sign-in, user profile, analytics, advertising, developer-operated API, location, health access, user-generated religious question collection, or cloud sync in the active DEEN app. Android backup is disabled in the app manifest. The user can clear bookmarks and reading progress in Library.

## Network behavior

The app itself does not fetch religious content. Source links are opened in the user's external browser through Android intents; the external site may process the request under its own policies. The app has no embedded webview or Quran/Hadith API credentials. It bundles only six selected Tanzil Quran verses with attribution—not a full text dataset.

## Permissions and components

The active app manifest declares no runtime permissions. It exposes only the launcher `MainActivity` and Android text-selection processing query. The previous tracker permissions, scheduled-notification receivers, widget receiver, Health Connect rationale and Focus Lock service are not declared in the active manifest. Legacy Flutter source and dependencies remain in the repository to preserve prior work; confirm the final merged manifest after building, because plugins may contribute their own entries.

## Content processing

The lesson catalogue is bundled editorial text, and the selected Quran excerpts are source text; neither is personal data. User learning data is not attached to a person on a server. Source URLs are opened externally on user action. No AI or automated religious Q&A is present. Lessons display that scholar review is pending; no scholarly approval is claimed.

## Before production

- Inspect the final merged manifest and Play SDK data-safety declarations, including all transitive/plugin SDK behavior.
- Publish a public privacy policy and terms before store submission.
- Test local deletion on a real Android device and verify app backup behavior.
- If adding external APIs, analytics, ads, accounts, audio, or source downloads, update this document and disclose the data flow before release.
