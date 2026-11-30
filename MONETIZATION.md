# Track Pro — free release policy

Track Pro ships **every feature to every user, for free**. There is no
subscription, no lifetime product, no trial, no entitlement and no purchase
surface anywhere in the active app. This file records what that means, what was
removed with the monetization era, and where the archived billing code lives.

> **Status (2026-11-29):** the free release is complete. Play Billing, the
> paywall, the entitlement model, the verification client and the funnel
> analytics are all out of the active app (`lib/`, `pubspec.yaml`, the Android
> manifest and CI). The subscription-era server is kept **archived** in
> `billing_server/` — see §3. It is not deployed, not connected, and nothing in
> `lib/` reads it.

---

## 1. The commercial model — everything is free

There is no free/pro split any more, so there is no limits table. The one rule:

**Every capability ships open.** Unlimited active and custom trackers, full
history back to day one, all insights including correlations, heatmaps and the
90-day range, Health Connect sync, streak saver, the weekly report, profiles and
schedules, unlimited focus apps, every widget ring, and JSON + CSV export. The
old freemium ceilings (3 or 5 active trackers, a 7-day history window, 3 focus
apps, 7 focus-history sessions, 5 commitments) no longer exist as code and must
not come back — `tools/release_gate.py` check F-03 fails the build if a
`freeTrackerLimit`-style getter reappears.

Two of the freemium era's deliberate decisions carry over unchanged, because
they were product decisions, not paywall decisions:

1. **Nothing already logged is ever withheld.** The history is the user's own
   record; the data layer was always written as if the gates did not exist, so
   the unlock was a read-path change only. That property now applies to
   everyone.
2. **Export is always free** — it was never gated, and it still is not.

## 2. What was removed from the active app

- `lib/config/pro_config.dart`, `lib/services/billing_service.dart`,
  `lib/services/pro_analytics.dart`, `lib/screens/paywall_screen.dart`,
  `lib/widgets/pro_gate.dart` — deleted outright.
- The `in_app_purchase` and `in_app_purchase_android` plugins — removed from
  `pubspec.yaml`; the app declares no purchase SDK.
- The `com.android.vending.BILLING` permission and the Play Billing `<queries>`
  entry — removed from `AndroidManifest.xml`.
- Purchase verification: `TRACK_VERIFY_URL` no longer exists as a dart-define,
  in `release-defines.example.json`, or in CI.
- The paywall route, restore purchases, manage-subscription deep link, trial
  countdown, purchase loading/error states, and the PRO badges/chips on screens.
- `ProAnalytics` event logging (the local `track_events` funnel).

The `purchases` and `track_events` database tables remain in the schema
(v4, migrated in place) so an upgrade never rewrites a user's database. The
legacy `pro.*` settings keys an old build may have written are read by nothing
and deleted by nothing. See `docs/PRIVACY_DATA_FLOW.md` and
`docs/SECURITY_REVIEW.md` for what this means for the data-safety and
threat-model paperwork.

## 3. `billing_server/` — archived, not deleted

The subscription-era verification service (Node, zero runtime dependencies,
78/78 tests) stays in the repository at `billing_server/` with its README and
operations runbook. Rules for it:

- It is **not deployed**, **not connected** to the app, and its tests still run
  in CI (`npm --prefix billing_server test`) purely to keep the archived code
  from rotting.
- Nothing in `lib/`, `pubspec.yaml`, the Android manifest or the CI release
  build references it. Restoring that reference is a monetization regression
  and fails release gate checks F-01/F-02/F-06.
- Do not delete it: it is the reference implementation if the commercial model
  is ever revisited, and deleting archived history is how decisions get made
  twice.

## 4. Reintroducing monetization — deliberately hard

The free release is a product decision, not a temporary state. The release gate
(`tools/release_gate.py`) polices it with the F-01..F-08 checks: no purchase SDK
in the manifest, no entitlement/billing/paywall symbol under `lib/`, no free-tier
ceiling getter, no purchase copy in shipped screens, no tier flags in the widget
payload, no verification endpoint anywhere in the build, the configuration guard
still wired, and the unlock contract pinned. `tools/gate_probe.py` makes each of
those defects real and proves the matching check fires.

If the commercial model is ever revisited, that is a new decision to be made
consciously — the old checks (P-10..P-17, P-25, P-53) are recorded in
`docs/PRODUCT_COHERENCE_REPORT.md` and can be restored from git history, not
improvised from memory.
