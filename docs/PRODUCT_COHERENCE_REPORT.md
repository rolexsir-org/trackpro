# Product coherence report — removed gate checks

`tools/release_gate.py` has two rules of authorship (see its header): a check
that has to be weakened to pass must be deleted instead, and deletions are
recorded here rather than quietly dropped.

The 2026-11 free release removed monetization from the active app
(`MONETIZATION.md` §2 records what and why). The billing-era checks below were
deleted for exactly that reason: their subject no longer exists, so keeping them
would mean either dead checks or checks rewritten into contradictions. Each
entry records what the check pinned and where its subject lives now, so the
check can be restored from git history if the commercial model is ever
revisited.

## Removed 2026-11-29 (free release)

| Check | What it pinned | Why removed | Where the subject lives now |
|---|---|---|---|
| P-10 | `Entitlement.active` fail-closed: `if (!verified) return false;` and the pending rule in `pro_config.dart` | `Entitlement` and `pro_config.dart` are deleted; there is no entitlement to fail closed | `MONETIZATION.md` §1/§2; gate F-02 bans the symbols from returning |
| P-11 | Provisional entitlements marked `pending: true` (`Entitlement.provisional`) | Same — the provisional state no longer exists | Same as P-10 |
| P-12 | `AppEnvironment.hasVerifyBackend` decides the verifier; `validate()` enforces it; CI wires `TRACK_VERIFY_URL`; a test calls `assertNotMisconfigured()` | The verification backend seam was removed from `AppEnvironment` (legal defines only now), from CI and from the example defines | `MONETIZATION.md` §2; gate F-06 bans `TRACK_VERIFY_URL`; F-07 keeps `validate()`/`assertNotMisconfigured()` wired for the defines that remain; `test/app_environment_test.dart` pins the remaining contract |
| P-13 | Acknowledgement ordered before verification (`_iap.completePurchase` then `_verify(productId:`) | There is no purchase flow to order | Restorable for a future purchase flow |
| P-14 | Purchase tokens never logged (receipt logging ban in `billing_service.dart`) | The billing service is deleted; the rule "no purchase token reaches a log" transfers to any future purchase code | Restorable for a future purchase flow |
| P-15 | Exactly one `PurchaseVerifier` declaration | The seam is deleted | Restorable for a future purchase flow |
| P-16 | `planForProduct` matches product ids exactly, never by substring | The product catalogue is deleted | Restorable for a future purchase flow |
| P-17 | Refund/trial copy promises only what the app grants | There is no paywall copy; F-04 bans purchase copy outright | Gate F-04 |
| P-25 | `AppState.dispose()` cancels the billing subscription and removes the billing listener | There is no billing subscription; dispose keeps its other unlisten work, probed by the P-25 probe's replacement in `gate_probe.py` (dispose-presence probe was removed with it; the dispose contract is exercised by `test/startup_test.dart` and the state tests) | — |
| P-53 | `_messageFor(IAPError?)` keeps the federated error type (a `BillingResponse` parameter is a type error or a lie) | The purchase-error translator is deleted with the billing service | Restorable for a future purchase flow |

## Added 2026-11-29 (free release)

The replacement checks pin the *inverse* contract — that the monetization
machinery stays out and every feature stays reachable without an entitlement:

- **F-01** — no purchase SDK in `pubspec.yaml` or imported under `lib/`.
- **F-02** — no entitlement/billing/paywall/gate-widget symbol compiles into the
  app.
- **F-03** — no free-tier ceiling getter (`freeTrackerLimit` and friends)
  survives in the state layer.
- **F-04** — no purchase management copy (restore, manage subscription, trial,
  upgrade prompts) in shipped strings.
- **F-05** — the widget snapshot carries no `pro`/`lockedRings` tier flags.
- **F-06** — no verification endpoint (`TRACK_VERIFY_URL`, verifier types) in
  the app, CI or the example defines.
- **F-07** — `AppEnvironment.validate()`/`assertNotMisconfigured()` stay called
  (the P-12 lesson: a documented-but-unwired guard is worse than none).
- **F-08** — the unlock contract: `AppState` still exposes `recordedDays`,
  `exportJson`, `exportCsv`, `syncHealth`, `focusHistory`, `insights`, and
  `syncHealth` never returns the old entitlement refusal code.

All eight are probed by `tools/gate_probe.py` (each defect is made real, the
matching check must fire, and the tree must come back clean).
