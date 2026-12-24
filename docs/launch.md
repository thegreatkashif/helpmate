# Android launch runbook

2.0 ships as an unsigned Android bundle and Windows x64 installer and ZIP. The default build has no checkout. A GitHub release is separate from Play distribution.

## Build and monitor

Use Flutter 3.50.3 with the committed lockfile. From app/ run flutter pub get --enforce-lockfile, flutter analyze, flutter test --coverage and flutter build apk --debug. CI also builds a release bundle and Windows executable. From backend/ use Node 22, npm ci --ignore-scripts, npm test and npm audit. Test the deployed service with node smoke.mjs. The test creates a temporary registration and deletes it.

Production and staging have separate Netlify sites, credentials and data. Deploy only backend/ with netlify.toml. Verify staging first. Production uses helpmate-accounts-k19.netlify.app. Staging uses helpmate-staging-k19.netlify.app and the Flutter flag --dart-define=HELPMATE_STAGING=true. Use synthetic records only on staging. Roll back via the previous known-good Netlify deploy if health or registration fails.

GitHub Actions checks HTTPS availability and an anonymous 401 every six hours. Watch failed workflow notifications and Netlify function errors. The handlers log generic failure codes. Never log authorization headers, recovery keys, Play receipts or uploaded documents. Review provider usage before setting budget alerts or raising rate limits. No cloud AI service is called. Registered devices are addressed directly by a hash. Counts paginate in batches of ten reads, but still scan all records daily. Check runtime before scaling.

The daily job duplicates aggregates in counts-backup. Recover a missing aggregate by copying its date key to daily-counts. This is same-site redundancy only. Registration data has no independent backup. Before broad distribution configure encrypted off-site retention, practice a restore in staging and exclude deletions from restores.

## Internal Play testing only

1. Configure a Play Console app for com.thegreatkashif.helpmate, a payments profile, internal testers and license testers. Choose a Plus subscription with one base plan and no introductory offers for this test. Restrict the track to testers using Play test cards.
2. Only in staging Netlify Functions, set PLAY_TEST_ENABLED=true, PLAY_PLUS_PRODUCT and PLAY_SERVICE_JSON. Use a dedicated, least-privilege Android Publisher service account. Never pass this credential to Flutter or store it in a repository. Use the same public product ID in the build. Redeploy after setting environment variables.
3. Configure an upload key using STORE_FILE, STORE_PASSWORD, KEY_ALIAS and KEY_PASSWORD in a protected build environment. Use Play App Signing. The v2.0.x series explicitly skips signing. For future tags the GitHub release workflow accepts KEYSTORE_BASE64 instead of STORE_FILE. Keep a secure independent copy of the upload key. Never submit the debug-signed APK.
4. Build a signed internal bundle from app/ with flutter build appbundle --release --dart-define=HELPMATE_STAGING=true --dart-define=PLAY_PLUS_PRODUCT="$PLAY_PLUS_PRODUCT". Assign a unique increasing build number. Verify the AAB signature with jarsigner before upload.
5. Install via Play. Create a staging account, then open Plans. Verify the product and renewal terms on Google's checkout sheet. Only use a license tester payment method. Cancel once, test pending and declined purchases, purchase, restore, export a Word letter and test expiry, grace, refund and account mismatch. The server checks a Google test purchase and matching account before acknowledgement and again at export. Restore after restarting. No card information goes to Helpmate.

## Before accepting money

Public builds cannot activate test checkout. Implement production entitlement persistence, lifecycle notifications and robust acknowledgement retries. Add subscription management, support, cancellation, refund and deletion guidance. Verify each advertised benefit, show live localized prices and renewal terms, review costs, test revocation and prevent accidental real charges. Do not sell unimplemented services. Review [Google Play Billing security](https://developer.android.com/google/play/billing/security).

Confirm business identity, private contact channel, processing basis, hosting regions, retention, rights and consent obligations with qualified local counsel. Review the [policy and deletion page](https://helpmate-accounts-k19.netlify.app/#delete), Play Data safety disclosures, content rating, target audience, accessibility, microphone permission, device compatibility, third-party licenses, 16 KB native library support, current target SDK and Play testing requirements. Complete the store listing, graphics, internal tests and pre-launch report before requesting production review. No compliance or Play approval is implied.

## Draft store copy

**Helpmate — Offline Letters**

Read documents, listen to text and draft letters in English or Hindi.

Open a document, check the extracted text and find important lines. Draft a leave request, complaint or formal letter, edit it and save a text copy. The core works without signing up. Speech requires installed voices and supported recognition services. Optional local model downloads need internet access. Verify extracted text against the original.


## Listing assets

Use [the 512 px icon](store/icon.png) and [1024 × 500 feature graphic](store/feature.png). Capture current device screenshots with fictional data and check the final signed bundle in Play Console. The optional website support link is independent of app entitlements and must stay outside the app.
