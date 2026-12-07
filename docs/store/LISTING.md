# AyaIlmu store listing draft (Google Play and App Store)

Draft, 2026-11-26. **Nothing here has been entered in Play Console or App Store Connect.** It describes the
account-free builds that exist today: Android `id.petalytix.ayailmu` 0.1.0 (1) built without release inputs, and
the iOS Release built without an account origin. If an account-enabled build ships instead, the data answers in
§5 and §6 change and must be redone.

What the builds contain, checked by running them (Android emulator, iPhone 17 Pro Max simulator):
one maths unit for adults, «Hitung cepat sehari-hari» (mental arithmetic with rupiah: rounding, ×5, ×25, ×11,
splitting a bill), about a dozen questions per session plus review questions after a mistake. Indonesian and
English. No account, no ads, no purchases, nothing sent to a server.

## 1. Fixed facts

| Field | Value |
|---|---|
| Developer / seller | PT Petalytix Teknologi Indonesia (decided 2026-11-16) |
| Privacy policy | https://ayailmu.amarmarf.workers.dev/privacy |
| Support URL | https://ayailmu.amarmarf.workers.dev/support |
| Account deletion URL | https://ayailmu.amarmarf.workers.dev/delete-account (Play asks for it only when the app has accounts; the account-free build has none) |
| Support email | support@petalytix.id (ownership still to confirm, see RELEASE_STATUS) |
| Default language | Indonesian (id-ID); English (en-US) as a second listing language |
| Category | Play: **Education**. App Store: primary **Education**, no secondary |
| Price | Free. No in-app purchases in this build |
| Devices | Android phones; iPhone only (no iPad) |
| Audience | Adults (18+). No child or family wording anywhere in the listing |

## 2. Name, subtitle, short description

| Field (limit) | Indonesian | English note |
|---|---|---|
| App name, App Store (30) | AyaIlmu | Same in every language |
| App name, Play (30) | AyaIlmu: Hitung Cepat | "AyaIlmu: Quick Maths". Optional; plain «AyaIlmu» also works |
| Subtitle, App Store (30) | Latihan hitung cepat harian | "Daily quick-maths practice" (26) |
| Short description, Play (80) | Latihan hitung cepat untuk sehari-hari: belanja, patungan, dan bensin. | "Quick mental maths for daily life: shopping, splitting bills, fuel." |

## 3. Full description (Play ≤ 4000, App Store ≤ 4000)

Indonesian (primary):

> Hitung di kepala itu soal trik, bukan bakat.
>
> AyaIlmu melatih hitung cepat untuk kebutuhan sehari-hari: menjumlah struk belanja, mengalikan harga
> Rp19.900, membagi tagihan makan bersama, dan memperkirakan biaya bensin. Sesi singkat, beberapa menit saja.
>
> Yang ada sekarang
> • Satu unit matematika untuk dewasa: «Hitung cepat sehari-hari».
> • Trik yang bisa langsung dipakai: bulatkan lalu sesuaikan, kali 5, kali 25, kali 11, dan bagi rata.
> • Berbagai bentuk latihan: isi angka, pilih jawaban, benar atau salah, geser untuk memperkirakan,
>   pasangkan, dan susun langkahnya.
> • Penjelasan singkat setelah setiap jawaban, dan soal ulangan bila ada yang belum tepat.
> • Bahasa Indonesia dan Inggris.
>
> Tanpa akun, tanpa iklan
> Kamu bisa langsung belajar tanpa mendaftar. Jawaban dan kemajuanmu tersimpan di HP ini saja dan tidak
> dikirim ke server kami.
>
> Materi lain sedang disiapkan.
>
> AyaIlmu ditujukan untuk pengguna dewasa.

English (second listing language):

> Mental maths is about tricks, not talent.
>
> AyaIlmu trains quick maths for everyday life: adding up a receipt, multiplying a Rp19,900 price, splitting a
> meal bill and estimating fuel costs. Short sessions of a few minutes.
>
> Available now
> • One adult maths unit: "Everyday mental math".
> • Tricks you can use straight away: round then adjust, times 5, times 25, times 11, and splitting evenly.
> • Different kinds of practice: type a number, pick an answer, true or false, slide to estimate, match pairs,
>   and put the steps in order.
> • A short explanation after every answer, and review questions when something wasn't right.
> • Indonesian and English.
>
> No account, no ads
> Start learning without signing up. Your answers and progress stay on this phone and are not sent to our
> servers.
>
> More lessons are on the way.
>
> AyaIlmu is meant for adults.

Notes:
- The listing addresses the reader as «kamu», like the app (owner decision, 2026-11-30).
- Don't add "sains", "bahasa", "anak", "keluarga" or "kurikulum": none of that ships.
- Promotional text (App Store, 170, editable without review), optional:
  «Trik hitung cepat untuk belanja, patungan, dan perjalanan. Tanpa akun, tanpa iklan.»
- What's new (first version): «Versi pertama: unit Hitung cepat sehari-hari.»

## 4. Keywords (App Store, 100 characters, comma-separated, no spaces)

Indonesian: `hitung,matematika,berhitung,mental,cepat,belanja,patungan,rupiah,latihan,otak,aritmatika,dewasa`
(97 characters). English listing: `mental math,arithmetic,maths,quick math,practice,rupiah,shopping,bill split,adults`
(84 characters). The app name is indexed already, so it isn't repeated.

## 5. Content rating and age

Play (IARC questionnaire), category **Reference, News, or Educational**. Answer **No** to every content question:
violence, blood, sexual content, nudity, crude humour, profanity, drugs, alcohol, tobacco, gambling and
simulated gambling, fear, discrimination. Users interacting / sharing content: **No** (no chat, no user
content leaves the device). Shares location: **No**. Digital purchases: **No** in this build. Expected rating:
lowest band (IARC 3+ / Everyone).

Play **Target audience and content**: age groups **18 and over** only. "Could the app unintentionally appeal
to children?" **No**: adult everyday-money arithmetic, adult wording, no child characters marketed. The app
still has a child-profile path on Android (an adult can add a child profile on the device), which is why this
answer needs the owner's confirmation. If they don't want to stand behind "18+ only" with that path present,
the path has to be removed first, or the Families policy work (`families_self_review.md`) is needed.

App Store age rating: answer **None** to every content description, **No** to unrestricted web access (the
privacy link opens Safari outside the app), **No** to gambling, contests and user-generated content. Result:
**4+**. Apple's age rating describes content, not the intended audience; the description says it is for
adults.

## 6. Data safety (Play) and privacy label (App Store), account-free build

Checked against the code and the running build on 2026-11-26:
- Android: the only HTTP clients are in `core/sync` (accounts and sync), disabled when no account origin is
  built in. `REMOTE_CONFIG_URL` is empty and unused. Since this change the app no longer queries Google Play
  purchases when billing is off. No analytics, crash-reporting or ads SDKs.
- iOS: `AppTransport` is only used by the account store, which does not exist without an origin; device-only
  learning makes no network calls.
- The only outbound action is the user tapping «Kebijakan privasi», which opens the browser.

**Play Data safety**:
- Does your app collect or share any of the required user data types? **No.**
- Encrypted in transit / deletion request: not applicable when nothing is collected.
- Note for the form: Android Auto Backup may copy app data to the user's own Google account under the
  device's backup settings. Google treats that as the platform's, not the developer's, so it is not declared.
- Data export (Settings → «Ekspor data belajar») only hands a file to an app the user picks; nothing goes to us
  unless they send it. Play does not count user-initiated sharing as collection.

**App Store privacy**: **Data Not Collected.** The shared `PrivacyInfo.xcprivacy` lists the account data types
because the same project builds the account-enabled app. That over-declares for this build, which Apple
accepts. The label in App Store Connect is what users see.

**Export compliance (iOS)**: `ITSAppUsesNonExemptEncryption = NO` in Info.plist. The app uses only HTTPS (system
TLS) and SHA-256 hashing of bundled content, both exempt.

## 7. Screenshots

- App Store, 6.9-inch (1320 × 2868), Indonesian: `docs/store/appstore/screenshots/`.
- Play, phone (1080 × 2400), Indonesian: `docs/store/play/screenshots/`.

All taken from the account-free builds; no account screens. Captions and framing are not done. Play also needs
a 512 × 512 icon and a 1024 × 500 feature graphic, which don't exist yet.

## 8. Open before submission

1. ~~App icon approval~~: approved by the owner on 2026-11-27 (`ios/AyaIlmu/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`).
2. The privacy policy blockers in `privacy_policy.md` (see RELEASE_STATUS «Privacy policy: owner inputs»).
   The live `/privacy` page is the published version; `privacy_policy.md` is the older internal draft.
3. Owner confirmation of the 18+ target audience given the Android child-profile path (§5).
4. Play feature graphic and 512 px icon.
