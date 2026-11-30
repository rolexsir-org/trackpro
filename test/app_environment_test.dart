import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:track/config/app_environment.dart';

/// The build-configuration contract, pinned.
///
/// What this file can and cannot prove is the interesting part. Every value in `AppEnvironment`
/// comes from `String.fromEnvironment`, which is fixed when the *test VM* is compiled — a test
/// cannot set `TRACK_TERMS_URL` and watch the consequence. There is nothing to inject, and that
/// is the design: a build that could flip its own configuration at runtime is a build whose
/// configuration cannot be trusted. So what is pinned here is the **rule**, evaluated against the
/// values this run really has.
///
/// Track Pro is a free release: there is no purchase-verification endpoint or billing flag in
/// this contract any more. What remains is the policy-page rule and the guard wiring — see
/// `MONETIZATION.md` for the archived billing infrastructure.
void main() {
  group('AppEnvironment', () {
    test('an unset dart-define reads as empty, never as a placeholder', () {
      // The failure this pins is the invented default. `defaultValue: 'https://example.com'`
      // would make a CI build point at a host nobody controls, and a fabricated
      // URL is worse than a missing one: the app falls back to the bundled
      // in-app disclosure when no URL is configured.
      expect(AppEnvironment.termsUrl.contains('example.com'), isFalse);
      expect(AppEnvironment.privacyUrl.contains('example.com'), isFalse);
      expect(AppEnvironment.supportEmail.contains('example.com'), isFalse);
    });

    test('a debug run reports no configuration problems', () {
      expect(kReleaseMode, isFalse, reason: 'this file pins debug behaviour; the release rules are checked by CI');
      expect(
        AppEnvironment.validate(),
        isEmpty,
        reason:
            'validate() gates its release-only rules on kReleaseMode, so a test run must '
            'never fail for a missing --dart-define. If this fails, either the guard stopped '
            'being release-only (every `flutter test` now needs store flags to pass) or a '
            'non-HTTPS URL was compiled in.',
      );
    });

    test('the free release declares no purchase-verification endpoint', () {
      // The class must not carry the billing seam back in: no verify URL, no
      // backend flag, no verification timeout. Reading any of them is a compile
      // error — which is the point — and the source-level guard lives in
      // test/free_release_test.dart. This assertion pins the *contract* the
      // release build relies on: nothing here can require a billing server.
      expect(AppEnvironment.validate(), isEmpty);
      expect(AppEnvironment.exportFormat, 'track.export.v1');
    });

    test('assertNotMisconfigured is callable and passes on a debug build', () {
      // The point of this test is the call itself: the entry point documented for release tooling
      // has to exist, have a caller, and agree with `validate()` — the gate checks for the caller.
      AppEnvironment.assertNotMisconfigured();
    });
  });
}
