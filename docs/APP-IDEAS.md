# App ideas — Steve Young keyword-gap research (JP + US App Store)

Method (Steve Young / Side Hustle Show): pick a phrase people search in the App
Store, count apps with that phrase in their name, check the top app's rating
count, drop anything with thousands of ratings; name the app exactly after the
phrase and put the phrase in screenshot 1.

Data source: iTunes Search API, names containing every word of the phrase,
Dec 22 2026. US = country=us, JP = country=jp. `max` = top app's rating count.

## Shipped (4 apps in this repo)

| Phrase | Store | Apps w/ phrase | Top ratings | App |
|---|---|---|---|---|
| PDF パスワード 解除 | JP | 5 | 3 | PDFPassUnlock |
| PDF ページ 削除 | JP | 6 | 38 | PDFPageRemover |
| グリーンノイズ | JP | 2 | 0 | GreenNoise (US green noise is taken: 17,986) |
| webp JPG 変換 | JP | 2 | 0 | WebPToJPG |

## New: 5th app built in this pass

| Phrase | Store | Apps w/ phrase | Top ratings | App |
|---|---|---|---|---|
| JPEG PDF 変換 | JP | 10 | 63 | JPEGToPDF (com.twotouch.jpegpdfconvert) |
| jpeg to pdf | US | 9 | 60 | same concept, US equivalent |

Implementation: pick one or more JPEG/PNG images, PDFKit builds the PDF, save via Files.
Free tier: 1 export, then Pro.

## Next candidates (measured, not yet built)

JP store:
- PDF エクセル 変換 — 4 apps, top 1 (US pdf to excel: 16 apps, top 107). Harder: table extraction.
- PDF パスワード 解除 — already shipped.
- PDF ページ 削除 / PDF 並び替え — shipped; reorder lives inside the delete app.
- PDF ワード 変換 — 2 apps, top 0. Needs DOCX generation (zip + XML).
- 動画 GIF 変換 — 12 apps, top 8 (US top is 4,641 → JP is open). Needs ImageIO GIF encoding.
- 手書き 文字 認識 — 7 apps, top 3. Vision OCR + cleanup UI.
- 領収書 読み取り — 5 apps, top 34; 名刺 読み取り — 4 apps, top 5. Vision + field parsing.
- 画像 回転 — 3 apps, top 3. Trivial with CIImage but low monetisation.
- SVG PNG 変換 — 4 apps, top 5. Niche/developer.
- MOV MP4 変換 — 7 apps, top 80; 動画 MP4 変換 — 6 apps, top 55. AVAssetExportSession transcode.
- M4A MP3 変換 — 1 app, 18; WAV MP3 変換 — 4 apps, 3. Note: iOS cannot encode MP3 natively.
- ピンクノイズ 4 apps/19; ブルーノイズ 0; 飛行機 ノイズ 0 — noise-colour long shots.

US store:
- pdf to excel — 16 apps, top 107.
- unlock pdf — 14 apps, top 57; pdf password remove — 7 apps, top 24.
- mov to mp4 — 12 apps, top 86.
- wav to mp3 — 7 apps, top 58; m4a to mp3 — 6 apps, top 37; aac to mp3 — 2 apps, top 3.
- delete pdf pages — 4 apps, top 3; pdf page remover — 6 apps, top 8.
- video cropper — 6 apps, top 37.
- heic to pdf — 7 apps, top 17.
- video to gif — US crowded (4,641) but JP open.

Rejected by the rule (top app has thousands of ratings): jpg to pdf (75,252),
pdf to word (33,755), pdf to jpg (75k), sign pdf (34k), remove background
(134k), enhance photo (362k), white/rain/fan noise (200k+), speech to text
(531k), qr scanner (670k), screen recorder (459k), passport photo (25k),
watermark (32k), green noise US (17,986).

## Rule of thumb for the next build

Build only where (a) the name phrase has ≤10 apps, (b) top rating count < 200,
(c) the feature is doable with system frameworks in 1–2 days, and (d) the
free tier can still give real value. The best remaining fit: 動画 GIF 変換
(ImageIO) and PDF エクセル 変換 (Vision OCR table extraction).
