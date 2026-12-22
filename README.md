# JP Helper Apps

Tiny iOS 17 SwiftUI apps for Japanese App Store keyword gaps (first batch 2026-12-22, second batch same day):

| Target | App Store name | Gap measured (JP store) | Core |
|---|---|---|---|
| `PDFPassUnlock` | PDF パスワード 解除 | 5 apps, top 3 ratings | PDFKit `unlock(withPassword:)` |
| `PDFPageRemover` | PDF ページ 削除 | 6 apps, top 38 ratings | PDFKit remove/reorder pages |
| `GreenNoise` | グリーンノイズ | 2 apps, 0 ratings (US top 17,986) | AVAudioEngine green-noise synth |
| `WebPToJPG` | webp JPG 変換 | 2 apps, 0 ratings | `UIImage` → `jpegData` |
| `PDFRotate` | PDF 回転 | JP: 0 apps | PDFKit page rotation |
| `PDFPageNumbers` | PDF ページ番号 | JP: 2 apps, top 1 rating | PDFKit free-text annotations |
| `PDFBlackWhite` | PDF 白黒 | JP: 0 apps | render + Core Image grayscale |
| `PhotoDateFix` | 写真 日付 修正 | JP: 2 apps, both 0 ratings | PHPicker + ImageIO EXIF + Photos add |
| `ImageMirror` | 画像 左右反転 | JP: 0 apps | UIGraphicsImageRenderer flip → PNG |
| `PixelRuler` | ピクセル 定規 | JP: 0 apps | SwiftUI Canvas ruler + caliper |
| `Teleprompter` | テレプロンプター 原稿 | JP: leader 1,180 ratings vs US 12k+ | Speech-follow scroll, selfie record, mirror |
| `ZenKakuHankaku` | 全角 半角 変換 | JP: 0 apps, adjacency 半角カナ入力 2,302 | Full/half-width text transform |
| `TempoMeasure` | 曲 テンポ 測定 | JP: 0 apps, adjacency BPMメトロノーム 1,270 | Tap-tempo BPM measurement |

Each app is one keyword named exactly after the search phrase; first screen shows
that phrase as a large title (Steve Young method: name + first screenshot).

## Layout

```
project.yml              XcodeGen spec for all targets
Shared/                  ProStore (StoreKit 2 non-consumable), PaywallView, DataFileDocument
Apps/PDFPassUnlock/      PDFPassUnlockApp.swift
Apps/PDFPageRemover/     PDFPageRemoverApp.swift
Apps/GreenNoise/         GreenNoiseApp.swift
Apps/WebPToJPG/          WebPToJPGApp.swift
docs/APPSTORE-LISTINGS.md  names, subtitles, keywords, JP descriptions, review notes, prices
```

## Build (needs a Mac — not built on the Windows box yet)

1. `brew install xcodegen`
2. In this folder: `xcodegen generate`
3. Open `JPHelperApps.xcodeproj`, select a target, set Signing Team (or set
   `DEVELOPMENT_TEAM` in `project.yml`), pick an iPhone simulator, Run.
4. Add a 1024×1024 AppIcon per target (Assets.xcassets) before archiving.
5. Product › Archive › Distribute App › App Store Connect for each of the 4 targets.

Change `com.twotouch.*` bundle IDs and product IDs to your own team prefix.

## Build without a Mac (GitHub Actions)

Push this folder to a GitHub repo. Standard GitHub-hosted runners (including
`macos-15`) are free for **public** repos; on a private repo the free 2,000
minutes/month are billed at 10x for macOS (= 200 real macOS minutes). Keep the
repo public unless you want to pay, and keep uploads to a minimum:

1. Actions > iOS TestFlight > Run workflow, `upload` unchecked = compile check
   only. Fix Swift errors (send the log), push, re-run. No App Store Connect
   build is created by this run.
2. Once compile is green, run once with `upload` checked. It archives, signs,
   and uploads each of the four targets to TestFlight. The build number is set
   from the workflow run number, so every upload stays unique.
3. Only uploads consume App Store Connect/TestFlight builds; compile runs don't.

Repo secrets for the upload run: `APPLE_TEAM_ID`, `ASC_KEY_ID`,
`ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` (base64 of the `.p8` key).

## App Store Connect setup (per app)

- Create the app record with the bundle ID and the store name from `docs/APPSTORE-LISTINGS.md`.
- Create one **non-consumable** In-App Purchase with the product ID from `project.yml`
  (`com.twotouch.<app>.pro`), price tier per docs, localization JP.
- For local StoreKit testing, add a StoreKit Configuration file with the same product ID,
  or use the `DEBUG アンロック` button in the paywall (debug builds only).

## What works right now in code

- PDFPassUnlock: pick PDF → try unlock with typed password (no-op message when PDF
  isn't locked) → save unlocked bytes via Files exporter. Free: 1 export, then paywall.
- PDFPageRemover: pick PDF → thumbnail list → tap-select + delete (confirm), Edit mode
  drag to reorder → save. Free: 1 export, then paywall.
- GreenNoise: play/pause a procedural green-noise stream (white noise through a
  ~520 Hz band-pass), volume slider, sleep timer 15m/30m/1h/2h/4h/8h (timers >15m are Pro),
  background audio enabled in Info.plist.
- WebPToJPG: pick image (WebP or any UIImage-decodable file) → preview → save as JPEG 0.9.
  Free: 1 export, then paywall.

## Not verified yet

- Swift compilation, simulator run and App Store review: none of this has been built
  (Windows machine, no Xcode/Swift toolchain). Expect to fix a few compiler errors on
  first build on the Mac.
- App icons, screenshots, store metadata text and IAP products are not created yet.
- App Store name rules: keep exact phrase but avoid extra keywords in the name field.
