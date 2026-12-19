# DEEN Play release checklist

No DEEN Play Console submission or release is claimed. Verify current Google Play policy when preparing an actual upload.

## Build and identity
- [ ] `flutter analyze`, `flutter test`, release AAB and Android device smoke tests have run successfully.
- [ ] Final merged manifest and all transitive SDK behavior reviewed.
- [ ] Existing app ID `com.track.app` and app-store account identity confirmed as intended; version code incremented.
- [ ] Release signing key configured and protected outside Git.
- [ ] Target API, 64-bit support, signing, Play App Signing and store-specific requirements verified at submission time.

## Content and rights (release blockers)
- [ ] Qualified reviewer(s) have reviewed every religious-content version; identities, scope and review dates recorded.
- [ ] Translation languages have human translation and language review; no machine-published religious translations.
- [ ] Rights and attribution register complete for each text, translation, tafsir, hadith edition, image, font and audio resource.
- [ ] Quran/Hadith content is updated, exact and presented with clearly separated original, translation and editorial explanation.
- [ ] Current scholar-review-pending content is not represented as approved or authoritative.

## Privacy, accessibility and product
- [ ] Public HTTPS privacy policy, terms and support contact hosted and verified.
- [ ] Play data-safety form matches the actual release bundle and SDK disclosures.
- [ ] No ad, paywall, forced account, unwanted tracking or unnecessary permission is introduced.
- [ ] Test small screens, low-end Android, slow/offline conditions, Arabic RTL and shaping, screen readers, large text and contrast.
- [ ] Verify no source link failure, save failure or offline limitation leaves misleading confirmation.
- [ ] Review final app icon, screenshots, feature graphic, category and content-rating answers.

## Operational readiness
- [ ] Hosted content-management and qualified review workflow deployed, access-controlled, versioned and backed up—or explicitly keep the product as a small static library.
- [ ] Security, accessibility and performance reviews completed and findings resolved.
- [ ] Internal testing track, reviewer access and staged rollout prepared.
- [ ] Monitoring and a correction/removal path for content are operational.

The current app is an English-first mobile MVP with ten unreviewed introductory modules and no hosted CMS or scholar partnership. It is not ready for claims of comprehensive multilingual or scholar-approved coverage.
