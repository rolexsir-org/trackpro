# DEEN security notes

This is a code-level review checklist, not a third-party security audit. No external audit or penetration test is claimed.

## Current client surface

- The DEEN entry point stores only bookmark IDs, completed lesson IDs and dark-theme preference in app-private shared preferences.
- There is no account, server API, authentication, analytics, ad integration, location or health-data integration in the active DEEN UI.
- The Android source manifest disables backup and requests no runtime permissions. Verify the **merged manifest** in the actual bundle because transitive plugins remain in `pubspec.yaml` for legacy code retained in this repository.
- Source sites open in an external browser only when the user taps a reference. The app does not fetch or cache source content.
- The content catalogue is bundled and not user-editable. Review state is static editorial metadata; it cannot serve as a hosted, tamper-evident review audit log.

## Risks and controls

| Risk | Current mitigation / remaining work |
|---|---|
| Unlicensed source text reproduced | Six selected Arabic Quran verses are reproduced verbatim from Tanzil under its published CC BY 3.0 terms with the required notice and links. No Quran translation, tafsir, Hadith wording or full Quran corpus is copied. Recheck every content change. |
| False claim of religious authority | Every lesson is marked scholar-review pending; source/interpretation distinctions and no-fatwa disclosure appear in the UI. |
| Local progress exposed on a compromised/rooted device | App-private storage and Android backup disabled; shared preferences are not encrypted. Avoid sensitive user notes; clear progress in Library. |
| Plugin permissions/components merge unexpectedly | Source manifest is minimal. Inspect `processReleaseMainManifest` output and final APK/AAB before shipping; remove legacy plugins when legacy modules are retired. |
| External source link fails or is changed | Launch failures are handled with a short message; source citations remain visible. Recheck URLs and source terms regularly. |
| No secure content approval workflow | No hosted CMS or approval actions exist. A production operator must deploy authenticated role-based editorial controls and append-only version history before scaling content. |

## Release review required

- Inspect merged manifest, dependency tree, exported components and SDK data disclosures.
- Test link handling, local data deletion, backup behavior, Android 26+ compatibility and accessibility.
- Review dependency updates and run analyzer/tests/release build.
- Establish public vulnerability/contact channels and a process for correcting or removing religious content.
- Perform external security review before introducing accounts, hosted content administration, API credentials, offline source downloads or user-generated content.
