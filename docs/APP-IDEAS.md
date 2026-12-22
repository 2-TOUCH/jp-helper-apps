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

---

# 2026-12-23 probe — new tool + second keyword sweep

Tool: `tools/app_store_ideas.mjs` (Node 22, no deps). For each phrase: iTunes Search API
(country, software) -> count apps whose name contains every phrase token -> strongest
name-matched rating count (competition) -> strongest adjacent result (demand) -> score 0-100.
Run: `node tools/app_store_ideas.mjs --country jp --out docs/idea-probe-2026-12-23.json`
Raw results: `docs/idea-probe-2026-12-23.json` (63 phrases, live data 2026-12-23).

Top of the sweep (score / matched apps / max ratings / strongest adjacent):
- 曲 テンポ 測定 — 98 / 0 / 0 / BPM測定&メトロノーム 1,270 + BPM Detector 63
- 全角 半角 変換 — 98 / 0 / 0 / 半角カナ入力 2,302
- 写真 縦横 回転 — 95 / 0 / 0 / PicGizmo 448, RFV 251
- 砂糖 大さじ — 93 / 0 / 0 / 大さじグラム 41
- パスタ 茹で時間 — 93 / 0 / 0 / ゆでタイマー 1
- 炊飯 水量 — 92 / 0 / 0 / (no results)
- CSV 編集 — 87 / 1 / 0 / CSVエディタ 0 (adjacent generic: Google Sheets)
- 海外 単位 変換 — 83 / 1 / 6 / 通貨両替電卓 27,725, 英語翻訳機 30,703
- 荷物 重量 — 80 / 1 / 0 / PackWeight 0
- PDF ワード 変換 — 79 / 2 / 0 / both 0
- 動画 縦横 変換 — 76 / 1 / 2 / StarCrop 2, Video Rotate & Flip 64
- 音声 速度 — 73 / 1 / 59

Three worth doing (judgement on top of the score):
1. 全角 半角 変換 — strongest real adjacency (半角カナ入力 has 2,302 ratings), zero named rivals, trivial text transform.
2. 曲 テンポ 測定 — tap-tempo BPM tool; BPMメトロノーム 1,270 ratings proves the audience, no app owns the phrase.
3. 海外 単位 変換 — travel unit converter (length/weight/temp/clothes); currency & translator apps show travel demand; only 1 low-rated rival.

Runners-up: 写真 縦横 回転 (easy, weaker demand), CSV 編集, 動画 無音, PDF ワード 変換 (needs DOCX writer).
Crowded in this sweep: 請求書 作成 (max 15,248), 漢字 練習 (10,717), カラーピッカー (24 matched), 重複 写真 削除, 見積書 作成, 割り勘/消費税 etc.
