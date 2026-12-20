# DEEN content governance and release workflow

## Current implementation boundary

This repository is a Flutter/Android application. It has no hosted CMS, staff login, server API, multi-reviewer workflow, or scholar partnership. Do not describe the local content catalogue as a production CMS or approved religious content. The ten bundled lessons are original editorial introductions, carry source references, are versioned `0.1.0`, and are explicitly marked **Scholar review pending**. This label means no qualified scholar has approved them. A source link does not mean DEEN has permission to copy that source.

User bookmarks and completed lessons are local-only preferences and are not submitted to an editor. The public app has no mechanism for an end user to publish or approve religious content.

## Record requirements before any future publication

Each versioned lesson record must include:

- Stable content ID, semantic version, title, language, category, audience level, and publication state.
- Content body authored by a named editor; scripture, translation, tafsir, hadith, scholarly quotation, and editorial explanation must be separate typed records.
- Every source: canonical locator, work/collection, author/editor/translator, edition/version, retrieval/update date, and exact attribution.
- Rights register for each included text/audio/font: copyright holder, license or written permission, allowed use (display, caching, offline bundle, modification), required attribution, and expiry/review date. A blank rights field means the material is link-only and must not be copied into DEEN.
- Review history as append-only events, each recording the content version/hash, reviewer identity and role, decision, timestamp, and notes. A changed version requires fresh review.
- For translated religious content, named human translator and human language review; machine-only translation can never transition to a publishable state.
- For source text, exact-text checks and source-specific attribution/update rules. Quran translations and Hadith editions require edition-level rights review independently from the Arabic source text.

## Review gates

1. **Draft** — editorial text, clearly separated source notes; not discoverable as authoritative guidance.
2. **Source checked** — each citation has been checked against the named edition; no claim of scholar approval.
3. **Rights cleared** — each reproduced source has documented permission for the specific distribution and offline behavior. If not, show a link/reference only.
4. **Qualified review** — an identifiable qualified reviewer has reviewed this exact version in the stated tradition and language. Record review scope; do not infer endorsement of unrelated content.
5. **Published** — release only after all applicable gates pass. Preserve a prior version and allow corrections/removal with a reason and date.

A reviewer must never be generated or inferred by the app. Do not present consensus unless a specific reliable source establishes consensus for the exact question and scope. Personal religious questions should link to appropriate local qualified guidance; DEEN does not issue fatwas.

## Versioning and corrections

Lesson versions are semantic version strings in `lib/deen/content.dart`. Any change to religious wording, source mapping, translation, or legal claims increments the content version and invalidates the previous review. Maintain a release diff and record the reason for corrections. In production, store content revisions and review events in an access-controlled, append-only backend; do not let client devices edit approval records. Never overwrite a published source record without preserving its prior version.

The current in-app record is intentionally limited: a version string, source list, and honest review-state label. It is not a substitute for an append-only hosted audit log. Before operating a public multi-locale library, implement the server-side controls above and perform a security review.

## Updating source permissions

- **Tanzil Arabic text:** may be used verbatim under Tanzil's CC BY 3.0 terms with the required notice, attribution, link and no alteration. Check [current text license](https://tanzil.net/docs/text_license) and updates before bundling.
- **Tanzil translations:** hosted translations have separate restrictions; its page states non-commercial use and limits redistribution. A no-paywall app is not automatically exempt. Check [current translation terms](https://tanzil.net/trans/) and obtain written rights if needed.
- **Quran Foundation:** follow current developer terms, sync limits, attribution and edition-specific license conditions. Do not bundle API output or establish an independent dataset without the permitted basis. See [developer terms](https://api-docs.quran.foundation/legal/developer-terms/) and [FAQ](https://api-docs.quran.com/docs/tutorials/faq/).
- **Hadith / tafsir / translations:** a public page or API does not grant a right to scrape, bundle or redistribute text. Obtain the collection/database and translation holder's written terms; preserve edition, numbering and named grading attribution.
- **Fonts:** Inter and Noto Naskh Arabic are bundled under SIL OFL 1.1 with their notices in `assets/fonts/`. The Noto face is applied to the six Arabic excerpt panels only. Its glyph coverage was checked, but Android device shaping/rendering remains unverified; do not claim broad Arabic-script locale or Quranic typography support. See the font records in `lib/deen/content_rights.dart`.

The current app has a typed, source-level inventory in `lib/deen/content_rights.dart`, surfaced in the in-app Content Register. It distinguishes conditional Tanzil excerpt use, link-only material, permission-required material, font licenses and unknown-rights records for the ten bundled lesson drafts (author/rights assignment not documented) and in-repository Android launcher/launch-screen vector assets (creator/assignment not documented). Review records for all ten existing lesson IDs and version `0.1.0` remain pending with reviewer “Not assigned”; these are status records, not independent review events or approval badges. This build's `ReviewState` and review-record status types intentionally have no approved value, so no lesson can display scholar approval without a future, explicitly implemented evidence-backed workflow. Before release or any new content integration, update the record with exact author/translator, edition, rights holder, permitted channels (including offline use), terms URL, attribution and review date. Do not convert `conditional`, `permission required`, `link only`, or `unknown` into cleared based on attribution or public availability alone.
