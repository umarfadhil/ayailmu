# AyaIlmu store release status (2026-11-27)

Local preparation only. Nothing was uploaded, signed for distribution, registered or deployed.
Source: branch `ux/ayailmu-copy-and-design` on top of `c103717`.

## What builds today

| Build | Result | Notes |
|---|---|---|
| Android `:app:bundleProdRelease` | **Built**, 9.5 MB `app/build/outputs/bundle/prodRelease/app-prod-release.aab` | Unsigned. Default prod: `id.petalytix.ayailmu`, 0.1.0 (1), target SDK 36, local-only (no account, no sync, no billing). |
| Android `:app:assembleProdRelease` | **Built**, 6.0 MB `app-prod-release-unsigned.apk` | Minified, lint passed. Signed copy run on an emulator through a full lesson (2026-11-26). |
| Android `:app:bundlePublicReleaseCandidate` (account-enabled) | **Not built** | Needs the 11 values in `android/config/public-release-inputs.example.properties`; none exist yet. |
| iOS unsigned Release archive, device arm64, account-free | **Archive succeeded** (2026-11-26), 5.2 MB app, `UIDeviceFamily` [1] | No input values passed: the iOS counterpart of the local-only Android build. Lessons open on a device profile; no sign-in is shown and nothing is sent. |
| iOS Release, simulator, account-free | **Tapped through** (2026-11-26) | `AyaIlmuUITests` on an iPhone 17 Pro Max, iOS 26.1: full Indonesian lesson, answers kept after a relaunch. |
| iOS native app-hosted tests (simulator) | **51 run, 0 failed** | Includes an end-to-end test (device profile, the real Indonesian maths unit, real Kotlin core, answers kept across a restart) and a test that renders the real lesson screen at every step kind (`TEST_RUNNER_AYAILMU_SNAPSHOT_DIR=<dir>` writes the PNGs). |
| iOS Release, simulator, account-enabled | **Built and launched** | Live origin `https://ayailmu.amarmarf.workers.dev`, declaration `adult-owner-v1`, sync policy `owner-sync-v1`, bundled registry commit. Opens on lessons with the optional "Account & sync" section. Sign-in not tapped through here (no simulator input). Inputs file: `~/Desktop/AyaIlmu-release/ios-account-release.xcconfig` (public values only; team and bundle ID left unset). The server still has `UMAR_NORMAL_RELEASE_READY=false`. |
| iOS signed archive / IPA | **Not possible yet** | No team and no distribution identity. The app icon now exists; a backend is not needed for a first build. |

## Release-ready pass (2026-11-26): iPhone-only, run on devices, listing

Nothing was uploaded and no store entry, key or consent was created.

**Android, run on an emulator** (AVD Pixel-class, Android 16, the signed `prod-local` APK):
- First launch (language, birth year, nickname, avatar), a full Indonesian maths lesson (13 steps: number
  input, slider, choice, true/false, match pairs, tiles, info card), the summary, a kill mid-lesson that resumes
  at the same step, and a restart with the unit shown done. The privacy link opens the live `/privacy` page.
- Fixed: the home screen counted the info card as an answer (12 vs 11 on the summary); a one-unit free track
  offered «Lihat paket» and said a maths pack would unlock everything, though there is nothing to buy; the
  welcome text promised several subjects; the app asked Google Play about purchases in a build without billing;
  the AAB split resources by language, so choosing English in the app on an Indonesian phone would have stayed
  Indonesian (lint `AppBundleLocaleChanges`; language splits are now off).
- The repeated «Belum tepat» and the «kamu»/«Anda» mix were fixed on 2026-11-30 (below). The white
  navigation-bar strip under the app on Android 16 was fixed on 2026-11-27, below.

**iOS, iPhone-only**:
- `TARGETED_DEVICE_FAMILY = 1` for every target; the iPad orientation key removed; `ITSAppUsesNonExemptEncryption
  = NO` in Info.plist.
- The Debug-only private QA CA build phase and the Debug QA account values (`localhost:58443`, `qa-*`) are removed;
  the app refused a localhost origin anyway, so Debug was already account-free.
- Lesson rows now use the unit's own title («Hitung cepat sehari-hari»), as Android does, instead of
  «Matematika — Pemula (Dewasa) · 01».
- New UI test target `AyaIlmuUITests` (scheme of the same name, Release): a fresh install picks Indonesian, answers
  every step of the reviewed unit, finishes, relaunches and checks the answer count (11) is kept. Passed on an
  iPhone 17 Pro Max simulator, iOS 26.1. `TEST_RUNNER_AYAILMU_STORE_SHOTS=<dir>` saves the screenshots.

**Listing**: `docs/store/LISTING.md` (Indonesian with English, Play and App Store): name, subtitle, descriptions,
keywords, category, content rating answers, and data safety / privacy label "no data collected" for the
account-free builds, checked against the code (no network client outside the disabled account code).

### Privacy policy: owner inputs

From `privacy_policy.md`; not filled in here, because each is a fact only the owner can give:
1. Legal controller and registered company address (PT Petalytix Teknologi Indonesia's address).
2. Privacy contact, and who owns and answers the `support@petalytix.id` mailbox, with the request process.
3. Processors: hosting and email providers, what each receives and in which countries.
4. Lawful basis, and the child / guardian requirements if child profiles stay in the Android app.
5. Staff access roles, retention periods, deletion from backups and recovery, incident contact.
6. A tested deletion process, the log inventory, and whether the 6-month export retention promise stands.

The live `/privacy` page describes the account-enabled app; for the account-free release it already says
learning stays on the device. These inputs are needed before the account-enabled build ships, and the company
address and contact are needed for any store listing.

## Wording: «kamu» everywhere, «Belum tepat» once (2026-11-30)

Owner decision. Legal pages (privacy, delete-account) are unchanged.
- App UI (Android `strings.xml`, iOS `Localizable.strings`, the session screen) and the store listing now say
  «kamu» throughout; each «Anda» was rewritten («akun Anda» → «akunmu», etc.), not replaced blindly.
- Wrong answer: the heading says «Belum tepat» once and the feedback starts with the worked answer
  («Begini caranya: …»). Android already had the heading; iOS now shows the same heading («Betul»,
  «Belum tepat», «Tidak apa-apa») above the feedback, so the pack text no longer repeats it.
- The reviewed pack `mat-a-local` is now `mat-a-local-pemula-0.4`, SHA-256
  `de06a6151bc96d5528a642135e768fbe6f7aa703c667972b400f4b040f97089b` (was 0.3, `7ed58f96…`). Only wording
  changed; items, answers, keys, tolerances, pools, rules and scheduling are identical. The change is recorded in
  `provenance.json` («revision») and was not independently re-reviewed. Re-pinned in provenance, the asset test,
  the client proof, the iOS catalog and `LearningTests`.
- Follow-up, account-enabled builds only: the server registry (`backend-umar/candidates/reviewed-math/`) still
  pins 0.3 / `7ed58f96…` and was not changed or deployed. It must be re-pinned before an account build ships.
- Not changed: the unshipped packs under `android/content/src/main/assets/packs/` (not in prod) still say «Anda»
  and «Belum tepat.».
- Tests: Android gate (engine, content, sync, data, billing, app demoDebug/prodDebug/prodRelease, lint, prod
  release builds) passes; iOS app-hosted 51/0, Swift package 99/0, `ios/tests` 28/0. The iOS store UI test passes
  on a clean install.
- **Upgrade path, fixed the same day (owner-approved)**: at first, an iOS profile with progress recorded under pack
  0.3 could not open the 0.4 lesson («Pelajaran ini belum bisa dibuka»; home said «Kemajuan belajar belum bisa
  dipastikan»), because iOS stores the pack proof per track and refused any other one. Now:
  - The bundled catalog entry for 0.4 lists the pack it replaces (`"supersedes"`: 0.3 and its SHA-256) in
    `ios/AyaIlmu/Resources/ReviewedMath/ReviewedCatalog.json`. `LearningStore.adoptSupersedingPack` re-pins a
    profile from a listed pack of the same track and rules to the new one, keeps every recorded answer (and so the
    progress and review schedule the core derives from them), merges screens already seen, and drops only a
    lesson left mid-way under the old version, which the core cannot resume (Android does the same). It is saved
    once and is a no-op afterwards. It runs before progress is read and before a lesson opens.
  - Anything not listed (another hash, another version, other rules) is still refused exactly as before.
  - `ios/tests/test_superseded_packs.py` keeps an archived copy of each superseded pack
    (`ios/tests/fixtures/superseded-packs/`) and fails unless the new pack differs only in wording (prompts,
    feedback, screens, help lines, model answers, titles) and `content_version`: same items, IDs, answer keys,
    option IDs and labels, pools, units, skills, ordering and feedback IDs. It also checks that it catches such
    changes. The list therefore cannot carry a content change.
  - Tests: Swift `testListedEarlierPackMigratesOnceAndKeepsAnswers`, `testUnlistedTamperedOrDifferentRulesPackIsStillRefused`,
    and with the real Kotlin core `testActualNativeProgressUnderPack03CarriesOverToBundled04` (a full 0.3 lesson,
    then identical projected progress and history under 0.4). The Release UI test passes after an in-place
    upgrade from the 0.3 build with progress, as well as on a clean install.
  - Android: no lockout in the account-free build. History is read per profile and track without a version filter,
    progress and reviews ignore the version an answer was recorded under (new engine test «answers recorded under
    an earlier content version count exactly as before»), and a session saved under another version is not resumed
    but restarted. Only the account sync code compares versions. No Android app change, so the signed APK and AAB
    are unchanged.
  - Still open for account-enabled builds only: the iOS sync path re-checks downloaded answers against the current
    proof, and the server registry still pins 0.3. Both need handling with the backend re-pin above.
- Screenshots: App Store set re-taken (`docs/store/appstore/screenshots/`; 02-slider is the one whose text
  changed). **Play 03-slider still needs retaking**: it still shows «Geser ke perkiraan Anda.» (the emulator was
  unresponsive under host load). Play 02-feedback is a correct answer and is unchanged.

## Android navigation-bar strip fixed (2026-11-27)

- Cause: `enableEdgeToEdge()` with its defaults leaves the platform's navigation-bar contrast enforcement on, so
  with 3-button navigation Android drew its own near-white scrim over the paper: a white band under every screen
  (visible in the first Play screenshots). The paper background itself already ran behind the bars.
- Fix: `enablePaperEdgeToEdge()` (`android/app/src/main/java/id/petalytix/ayailmu/SystemBars.kt`): both bars
  transparent, contrast enforcement off, icon colour still following light/dark. `MainActivity` also re-applies it
  on a configuration change, because `uiMode` is handled without recreating the activity, so a live switch to
  dark mode left dark status icons on dark paper. Screens already keep content clear with `safeDrawingPadding()`.
- Test: `SystemBarsTest` (Robolectric, API 35 and API 29 night): navigation and status bars transparent,
  navigation contrast not enforced.
- Checked on the emulator (Android 16): 3-button and gesture navigation, light and dark, home, a lesson step with
  the keyboard open, and the summary. On this emulator image the 3-button icons are drawn white whatever the app
  asks (system Settings shows the same), so they are pale on the paper there; gesture navigation is clean.
- Play screenshots re-taken in gesture navigation (`docs/store/play/screenshots/`, 1080 × 2400, no strip).

## Android upload key and signed outputs (2026-11-15)

Created at the owner's request. The keystore and its password file are outside the repo, in
`~/.aya-secrets/ilmu/android/` (`upload.jks`, `upload.pass`, owner-only). Back both up; they are not
recoverable from anywhere else.

- Alias `upload`, RSA 4096, SHA256withRSA, `CN=AyaIlmu upload key`, valid 2026-11-15 to 2056-11-07.
- Certificate SHA-256: `AA:E1:52:39:64:C8:9B:57:BC:AD:E5:68:1B:3E:08:FB:18:D7:77:D2:E2:DB:DB:F8:E9:75:09:94:7B:8E:2D:F5`
- Certificate SHA-1: `53:25:C9:4E:2C:58:75:1E:3F:71:59:34:4B:DF:E4:62:11:67:AF:79`
- `~/Desktop/AyaIlmu-release/AyaIlmu-0.1.0-1-prod-local.apk`: zipaligned, `apksigner verify` passes
  (v2 and v3; v1 is not applied because minSdk is 26).
- `~/Desktop/AyaIlmu-release/AyaIlmu-0.1.0-1-prod-local.aab`: `jarsigner -verify` reports "jar verified".
- Both are the local-only prod build (no account, sync or billing switched on). The manifest still
  declares INTERNET and BILLING permissions because the prod flavour carries the account and billing code.
- Re-signed on 2026-11-15 after the app icon change, with the same key (certificate SHA-256 unchanged).
- Rebuilt and re-signed on 2026-11-26 after the release-ready fixes; run on an emulator. SHA-256:
  APK `99f19758f06793e67ed237eaa8e689ccd47a51a3b07f0a96eb54f286d583d77d`,
  AAB `1f97cd6a6391556c1af7e56b8bf8c54e917911f1f1acf309743eb7d6519194cd`.
- Rebuilt and re-signed on 2026-11-27 after the navigation-bar fix (same key); run on the emulator. SHA-256:
  APK `3e6708da9c0edee02a5c25063aa79366cc865a66495502aa6375093360ffdf84`,
  AAB `84cdb546a015be1c71dde6b63422ccdca9b7657c33f282faff489d2623a9339b`.
- Rebuilt and re-signed on 2026-11-30 after the «kamu» and «Belum tepat» wording change (same key, certificate
  SHA-256 unchanged); `apksigner verify` and `jarsigner -verify` pass. SHA-256:
  APK `bb35f1305b3867d2a140d9cccd8b161d1ec75631e0b27598c814d1a52701d615`,
  AAB `1eca28844ea40fc8068adadd43a08ce235f2cc092bb60b6fc91c714bb41d4b59`.

## iOS now works without an account, like Android (2026-11-15)

- The core has a device-only owner (`OwnerSession(deviceRegistrySourceCommit:)`). Profiles made with it are
  stored on the device under their own namespace, never sent anywhere, and cannot sync.
- The app opens on lessons. "Account & sync" is an optional, collapsed section, shown only in builds that
  have an approved origin. Without one (the default Release), the app has no sign-in at all.
- When signed in, the account's profiles are shown; device profiles stay on the device and come back after
  sign-out. Device progress is not moved into an account; that would be a separate feature.
- `validate-build-config.sh` now accepts a Release with no origin, declaration or sync policy, but rejects
  any partial account configuration. The registry source commit is still required and now defaults to the
  bundled content's commit (`b6e0d61…`). An account build must use the same commit, or the bundled lessons
  will not load.
- Still adult-only on iOS: there are no child profiles or guardian flow, unlike Android. The shipped content
  is adult-only on both.

## QA leftovers removed (2026-11-15)

- Android: the `syncLab` (synthetic accounts), `normalQa` (localhost QA) and `ownerRemote` (temporary tunnel)
  flavours are gone, with their sources, tests, Gradle options and CI steps. Only `demo` and `prod` remain.
- iOS: the Debug-only private-QA certificate trust and its build script are gone; the transport is now
  `AppTransport.swift` and uses the system trust store. The Debug bundle ID is `id.petalytix.ayailmu.ios.dev`.
- Mail templates are production text (5f0167d).
- Kept on purpose: the `synthetic` field in packs, answers and the server schema. It is an integrity flag that
  keeps AI-drafted content out of the store build and drives the "made-up practice sentence, not a verse of the
  Qur'an" note; the server registry and database rely on it.
- Removed server side (c476535): `cmd/lab-router`, `cmd/dev-auth-keys`, `integration/tunnel`, the local
  Keycloak/GoTrue QA realms. `cmd/server` defaults to and accepts only `UMAR_DATA_MODE=NORMAL_ONLY` and
  `UMAR_AUTH_PROVIDER=gotrue`. The `synthetic` field in the DB schema and wire protocol remains. Live deploy
  checked 2026-11-26: NORMAL_ONLY set explicitly in aya-hosting; `UMAR_NORMAL_RELEASE_READY` still false.

## App icon and lesson screens (2026-11-15)

- One drawing for both platforms: Aya waving in front of an ochre sun, on paper. Android uses it as the adaptive
  icon foreground (no inset; Aya sits in the 66 dp safe zone) with the existing one-colour themed layer; iOS uses a
  1024 px PNG of it. Seen on the simulator home screen. **Approved by the owner on 2026-11-27**
  (`ios/AyaIlmu/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` and the matching Android adaptive icon).
- iOS lesson screen: progress bar (as Android), intro and reading cards, full-width answer buttons, a clearer
  answer area for tiles with a Clear button, match pairs as a list of rows, one prominent Check button,
  "I don't know yet" as a quiet link. Rendered and checked at every step kind of the real Indonesian unit.
- The Android session screen already had these (progress bar, drag boards); not changed.

## Fixed in this pass (iOS)

1. The Release configuration did not link the Kotlin learning core at all, so a Release app would have
   shipped with lessons permanently unavailable. Release now requires and links it
   (`REQUIRE_SHARED_CORE`, `SharedLearningCore/build/bin/<target>/releaseFramework`) and fails if missing.
2. `scripts/build-shared-core.sh` now also links the release frameworks. Run on 2026-11-15: JVM tests and all
   four frameworks (debug and release, simulator and device) built, `BUILD SUCCESSFUL`.
3. Added `AyaIlmu/PrivacyInfo.xcprivacy` (no tracking; system boot time reason 35F9.1 for answer timing;
   email, user ID, product interaction and other user content, linked, app functionality). The collected-data
   list follows `data_safety.md` and needs the same review as the store answers.
4. ~~iPad orientations~~: superseded on 2026-11-26. The app is iPhone-only (`TARGETED_DEVICE_FAMILY = 1`), so the
   iPad orientation key was removed.
5. `ios/config/release-inputs.example.xcconfig`: the short list of iOS values, passed with `-xcconfig`.
   Checked that an xcconfig passed this way overrides the project values.

## Decided

- Store developer / seller name, for both Google Play and the App Store: **PT Petalytix Teknologi
  Indonesia** (owner, 2026-11-16). Every store listing draft uses it. The public pages already name it as the
  operator. No store entry has been created.

## Blockers, in the order they must be cleared

### Play internal testing (local-only build: nearest target)
1. Publishing goes through Umar's existing Google Play developer account (no new account). Needed: an app entry
   there and either an invite with release rights or Umar doing the upload. The package name is permanent from
   the first upload.
2. An upload key (a keystore only you create and keep) and acceptance of Play App Signing.
   The release build type has no signing config; sign the built AAB with
   `jarsigner -keystore <your.jks> app-prod-release.aab <alias>`, or decide to add a property-driven
   signing config to `app/build.gradle.kts`.
3. Run the release build on at least one real phone. Done on an emulator (2026-11-26, see below); no physical
   phone yet.
4. Console forms needed even for internal testing to be useful later: privacy policy URL, data safety,
   content rating, target audience. Internal testing itself accepts an upload before these are complete.

### Play, account-enabled build
5. Backend: deployed. Known inputs: origin `https://ayailmu.amarmarf.workers.dev`, `adult-owner-v1`,
   `owner-sync-v1`, registry commit `b6e0d6123cb359436f83ce3ae0685198ee13a815`,
   `privacy_policy_url=https://ayailmu.amarmarf.workers.dev/privacy`,
   `support_url=https://ayailmu.amarmarf.workers.dev/support`,
   `account_deletion_url=https://ayailmu.amarmarf.workers.dev/delete-account` (same URLs for App Store
   Connect). The in-app privacy link (`strings.xml` `privacy_policy_url`) now points at the same page; the
   old `petalytix.id/ayailmu/privasi` returned 404. Still missing: the Play licensing public key (from the
   app entry in Umar's console).
6. The pages themselves are `docs/store/public/{privacy,support,delete-account}.html` + `style.css`; live
   since 2026-11-16 (all three URLs return 200). The hosting repo serves a copy
   (`aya-hosting/cloudflare/ayailmu/public`), so a page change here needs a re-copy and redeploy there.
   Server-side account erasure is on (2026-11-16). `UMAR_NORMAL_RELEASE_READY` is still false on the live
   server, so account activation (`POST /v1/account`) returns 400, `/v1/packs` is empty and deletion has
   no account to find (404) until it is flipped.

### TestFlight
1. Accept the App Store Connect invitation; the role must allow uploads and certificate access
   (App Manager or Admin, or Developer with "Access to Certificates, Identifiers & Profiles").
2. Decide the bundle ID, register it, create the app record. Fill `DEVELOPMENT_TEAM`.
3. No longer a blocker for a first build: the account-free Release needs no backend. The five
   `AYAILMU_*` values are only for a later account-enabled build.
4. Done locally: Kotlin/Native 2.2.20 (Maven Central, SHA-1 `e5d2f65c8bbce4dadef4b8da53a6cc62c9c8dd4e` verified)
   and its LLVM/libffi dependencies are in `ayailmu-unified-source/ios-toolchain/` (1.4 GB+, outside the
   checkout). Rebuild the core with `scripts/build-shared-core.sh` after any change to the Android
   model/content/engine sources it is derived from.
5. App icon: done, approved by the owner on 2026-11-27. `AyaIlmu/Assets.xcassets/AppIcon.appiconset` holds a 1024 px
   opaque icon (Aya waving in front of an ochre sun), written by `art/tools/ios_icon.py` from the same drawing as
   the Android adaptive icon (`art_app_icon`, key `app_icon` in `art/tools/draw.py`).
6. Export compliance: done. `ITSAppUsesNonExemptEncryption = NO` is in Info.plist (the app uses only HTTPS
   and CryptoKit SHA-256), so App Store Connect will not ask per build.
7. Archive with automatic signing in Xcode 27.1 and upload. First real run on a physical iPhone is also
   still outstanding.

## Store requirements beyond the binary

- **Privacy policy URL**: `privacy_policy.md` is a working draft with open blockers (legal operator and
  address, contact mailbox, processors and countries). Needed for Play listing, App Store review and
  TestFlight external testers; not for TestFlight internal testers.
- **Account deletion**: in-app deletion exists in source on both platforms but has not been accepted
  end to end against a deployed backend; the hosting plan still lists the erasure route as your decision.
- **Data safety / privacy labels**: `data_safety.md` says "not submission-ready". For the local-only
  builds on both platforms the honest answer is close to "no data collected"; for the account-enabled
  builds it is email, user IDs, app activity and typed answers. `PrivacyInfo.xcprivacy` lists the account-enabled
  data types and is shared by both builds, so it stays as it is: listing types an account-free build does not
  collect is harmless, while an emptied list would be wrong for the account build. What users see is the App Store
  Connect privacy label, which should say "Data Not Collected" for the account-free release.
- **Age rating / audience**: the shipped content is one adult maths unit, but the Android app still has
  child profiles and a guardian flow. Declaring children in the target audience brings the Families
  policy and (on Apple) Kids-category rules. Simplest consistent choice for a first release: adults
  only, listing text that promises one maths unit and says more is coming, no "for kids" wording.
- **Screenshots**: Indonesian sets from the account-free builds are in `docs/store/appstore/screenshots/`
  (6.9-inch iPhone) and `docs/store/play/screenshots/` (phone). No iPad set is needed (iPhone-only).
  Captions and Play's feature graphic are not done.
- **Listing vs content**: `docs/BUILD_PLAN.md` describes several subjects and kids packs; prod ships
  only the reviewed adult maths unit. The listing must describe what is in the build.

## Notes

- The earlier local iOS identifier `id.petalytix.ayailmu.ios.local20261103` and the development
  provisioning profiles that expire on 17 November 2026 only matter for installing debug builds on your
  own devices. TestFlight uses a distribution profile that Xcode creates once the team is set.
- Proposed, not chosen: Android `id.petalytix.ayailmu`, iOS `id.petalytix.ayailmu.ios` (both already
  the source defaults), version 0.1.0 build 1. Using `id.petalytix.*` assumes you control petalytix.id.
