# App Store listings — JP gap apps

Each app is named after the exact Japanese search phrase (Steve Young method), one
idea per app. Bundle IDs and product IDs use `com.twotouch.*`; change them to your
own team prefix before creating App Store Connect records.

All four: Category Utilities (Green Noise: Lifestyle), Age 4+, Privacy "データを収集しません",
no network calls except StoreKit, all processing on device.

---

## 1. PDF パスワード 解除 — PDFPassUnlock

- Bundle ID: `com.twotouch.pdfpassunlock`
- IAP (non-consumable): `com.twotouch.pdfpassunlock.pro`
- App Store name: `PDF パスワード 解除`
- Subtitle: `パスワード付きPDFを端末内で解除・保存`
- Keywords: `PDF,パスワード,解除,ロック,暗号化,パスワード付き,保存,編集,pdf,unlock,password,protect`
- Promotional text: `自分が設定したパスワード付きPDFを、このアプリだけでロック解除して保存できます。ファイルは端末の外に出ません。`
- Description (JP):

  PDFのパスワード解除を、アプリひとつで。
  パスワード付きのPDFを選び、パスワードを入力するだけで、ロックを解除して保存できるシンプルなツールです。

  ■ できること
  ・パスワード付きPDFのロック解除（パスワードを入力して解除）
  ・解除したPDFをパスワードなしで保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・自分で設定したパスワードを忘れてしまった過去のPDFを開きたいとき
  ・パスワード付きで送られてきた書類を、保存用に開きたいとき

  ■ ご注意
  ・解除できるのは、あなた自身がパスワードをご存じのPDFのみです。パスワードの推測や解析は行いません。
  ・パスワードがわからないPDFは解除できません。

  ■ 料金
  無料でお試しいただけます。3回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Unlock password-protected PDFs you already have the password for, on-device, then save them without the password. No uploads, no password guessing or cracking.
- Screenshot 1 text overlay: `PDF パスワード 解除`
- Review notes: Unlock only works when the user supplies the correct password (`PDFDocument.unlock(withPassword:)`). No decryption brute force, no network calls.
- Suggested price: ¥1,500 (test ¥2,980 after initial traction)

---

## 2. PDF ページ 削除 — PDFPageRemover

- Bundle ID: `com.twotouch.pdfpageremover`
- IAP: `com.twotouch.pdfpageremover.pro`
- App Store name: `PDF ページ 削除`
- Subtitle: `不要なページを削除・並び替え・保存`
- Keywords: `PDF,ページ,削除,並び替え,整理,分割,削除アプリ,pdf,remove,delete,reorder,pages`
- Promotional text: `不要なページを削除し、順番を並び替えて、すっきりしたPDFに保存。処理はすべて端末内で完結します。`
- Description (JP):

  PDFのページ削除と並び替えを、無駄なくひとつに。
  ページのサムネイルを見ながら、不要なページを選んで削除。ドラッグで並び替えもできます。

  ■ できること
  ・ページのサムネイル表示
  ・選んだページを一括削除
  ・ドラッグでページを並び替え
  ・編集したPDFを保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・ダウンロードしたPDFから不要なページを消したい
  ・表紙や付録を外して、必要なページだけにしたい
  ・ページの順番を整えてから送りたい

  ■ 料金
  無料でお試しいただけます。3回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Delete, reorder and save PDF pages on device. No uploads.
- Screenshot 1 text overlay: `PDF ページ 削除`
- Review notes: PDFKit only, files stay on device.
- Suggested price: ¥1,500

---

## 3. グリーンノイズ — GreenNoise

- Bundle ID: `com.twotouch.greennoise`
- IAP: `com.twotouch.greennoise.pro`
- App Store name: `グリーンノイズ`
- Subtitle: `眠りを誘うやわらかいグリーンノイズ`
- Keywords: `グリーンノイズ,睡眠,ノイズ,ホワイトノイズ,ブラウンノイズ,ピンクノイズ,安眠,快眠,green noise,sleep,noise,集中`
- Promotional text: `やわらかい中間帯のグリーンノイズを、アプリを閉じても再生し続けます。スリープタイマー付き。`
- Description (JP):

  眠れない夜のための、グリーンノイズアプリ。
  低すぎず高すぎない「中間帯」のやわらかいノイズが、やさしく耳を包みます。

  ■ できること
  ・グリーンノイズの再生（バックグラウンド再生にも対応）
  ・スリープタイマー（15分〜8時間）
  ・音量スライダー
  ・オフラインで動作

  ■ こんなときに
  ・寝つきが悪いとき
  ・作業や読書に集中したいとき
  ・周囲の音が気になるとき

  ■ ご注意
  ・音量は小さめからお試しください。
  ・運転中は安全に配慮してください。
  ・本アプリは医療機器ではありません。睡眠に関するお悩みは専門家にご相談ください。

  ■ 料金
  無料でお試しいただけます。15分より長いスリープタイマーはPro（App内課金・買い切り）で解放されます。

- English: Looping green noise (mid-band noise) for sleep and focus, with background playback, sleep timer up to 8 hours and volume slider. Not a medical device.
- Screenshot 1 text overlay: `グリーンノイズ`
- Review notes: no health diagnosis/treatment claims; only a sound player with background audio (`UIBackgroundModes: audio`).
- Suggested price: ¥1,200

---

## 4. webp JPG 変換 — WebPToJPG

- Bundle ID: `com.twotouch.webptojpg`
- IAP: `com.twotouch.webptojpg.pro`
- App Store name: `webp JPG 変換`
- Subtitle: `WebP画像をJPGに一括変換・保存`
- Keywords: `webp,jpg,変換,画像,画像変換,jpeg,png,heic,コンバーター,convert,image,保存`
- Promotional text: `WebP画像を選んで、JPGとして保存。ファイルは端末の外に出ず、処理はすべてオフラインで完結します。`
- Description (JP):

  WebP画像を、iPhoneにやさしいJPGに変換。
  Webサイトから保存したWebP画像を選んで、JPGとして保存できるシンプルな変換ツールです。

  ■ できること
  ・WebP画像をJPGに変換（画質90%）
  ・ファイルに保存して共有
  ・プレビューで確認してから保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・WebP画像を、メール添付や書類で使いやすいJPGにしたいとき
  ・SNSやWebから保存した画像を、写真アプリで扱いやすい形式にしたいとき

  ■ 料金
  無料でお試しいただけます。3回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Convert WebP images to JPG (quality 90%) on device, preview and save to Files. Offline only.
- Screenshot 1 text overlay: `webp JPG 変換`
- Review notes: uses `UIImage(data:)` decode and `jpegData(compressionQuality:)`; no network.
- Suggested price: ¥1,200

---

## 5. JPEG PDF 変換 — JPEGToPDF

- Bundle ID: `com.twotouch.jpegpdfconvert`
- IAP: `com.twotouch.jpegpdfconvert.pro`
- App Store name: `JPEG PDF 変換`
- Subtitle: `JPEG画像をまとめてPDFに変換・保存`
- Keywords: `JPEG,PDF,変換,JPG,画像,画像変換,pdf,jpeg,convert,image,保存,書類`
- Promotional text: `JPEG画像を選んでまとめるだけで、PDFを一発作成。処理はすべて端末内で完結します。`
- Description (JP):

  JPEG画像を、かんたんPDFに。
  複数のJPEG画像を選んで、順番どおりに1つのPDFへまとめるシンプルな変換ツールです。

  ■ できること
  ・複数のJPEG/PNG画像を1つのPDFに変換
  ・画像の追加・削除・順番の確認
  ・作成したPDFをファイルに保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・撮った写真やスクリーンショットを、1つのPDFにまとめて送りたいとき
  ・レシートや書類のJPEGをPDFに変換したいとき

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Combine JPEG/PNG images into a single PDF on device, reorder/remove images, save via Files. No uploads.
- Screenshot 1 text overlay: `JPEG PDF 変換`
- Review notes: PDFKit only (`PDFPage(image:)`), files stay on device.
- Suggested price: ¥1,500

---

## 6. PDF 回転 - PDFRotate

- Bundle ID: `com.twotouch.pdfrotate`
- IAP: `com.twotouch.pdfrotate.pro`
- App Store name: `PDF 回転`
- Subtitle: `PDFを90度ずつ回転して保存`
- Keywords: `PDF,回転,向き,90度,横向き,縦向き,回転保存,pdf,rotate,rotation,ページ,編集`
- Promotional text: `ページごとに90度ずつ回転して、PDFの向きをすっきり整えて保存。処理はすべて端末内で完結します。`
- Description (JP):

  PDFの向きを、ページごとに回転して保存。
  PDFを選んで、ページごとに「右に90°」「左に90°」を押すだけ。全ページまとめて回転することもできます。

  ■ できること
  ・ページごとに90度ずつ回転
  ・全ページをまとめて回転
  ・回転したPDFをファイルに保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・スキャンしたPDFが横向きになっていて読みにくいとき
  ・送られてきた書類の向きを直してから保存したいとき

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Rotate PDF pages 90 degrees at a time (per page or all pages) and save. PDFKit only, on-device.
- Screenshot 1 text overlay: `PDF 回転`
- Review notes: Uses PDFKit page.rotation and dataRepresentation(); no network calls, no login.
- Suggested price: ¥1,500 ($9.99)

---

## 7. PDF ページ番号 - PDFPageNumbers

- Bundle ID: `com.twotouch.pdfpagenumbers`
- IAP: `com.twotouch.pdfpagenumbers.pro`
- App Store name: `PDF ページ番号`
- Subtitle: `PDFに連番をまとめて追加`
- Keywords: `PDF,ページ番号,番号,ページ,連番,フォント,挿入,追加,pdf,page,numbers,番号付け`
- Promotional text: `PDFの全ページに連番をまとめて追加。開始番号・形式・位置を選んで、そのまま保存できます。`
- Description (JP):

  PDFにページ番号を、まとめて追加。
  開始番号、表示形式（`1`／`1 / 5`／`- 1 -`）、位置（下中央・下右・上右）を選んで、全ページに連番を付けます。

  ■ できること
  ・全ページに連番のページ番号を追加
  ・開始番号を自由に設定
  ・3種類の形式と3種類の位置から選択
  ・1ページ目のイメージで仕上がりを確認
  ・番号付きのPDFをファイルに保存（端末内で完結）

  ■ こんなときに
  ・配布する資料にページ番号を付けたいとき
  ・印刷前に書類のページ番号を整えたいとき

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Stamp sequential page numbers onto every page of a PDF (start number, format, position). PDFKit free-text annotations, on-device.
- Screenshot 1 text overlay: `PDF ページ番号`
- Review notes: Uses PDFKit PDFAnnotation(.freeText); no network calls, no login.
- Suggested price: ¥1,500 ($9.99)

---

## 8. PDF 白黒 - PDFBlackWhite

- Bundle ID: `com.twotouch.pdfblackwhite`
- IAP: `com.twotouch.pdfblackwhite.pro`
- App Store name: `PDF 白黒`
- Subtitle: `カラーPDFを白黒グレースケールに`
- Keywords: `PDF,白黒,グレースケール,モノクロ,印刷,節約,変換,カラー,pdf,grayscale,monochrome,印刷用`
- Promotional text: `カラーPDFを白黒（グレースケール）に変換。印刷代やインク代の節約に役立ちます。`
- Description (JP):

  カラーPDFを、白黒（グレースケール）に変換。
  PDFを選んでボタンを押すだけで、全ページを白黒に変換したPDFを作成します。

  ■ できること
  ・カラーPDFを白黒（グレースケール）に変換
  ・1ページ目のプレビューで仕上がりを確認
  ・変換したPDFをファイルに保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・カラーの書類をモノクロ印刷して印刷代を節約したいとき
  ・配布用に白黒のPDFを作りたいとき

  ■ ご注意
  ・白黒変換では元のテキスト選択や検索はできなくなります（画像ベースのPDFになります）。
  ・パスワード付きPDFは先にロックを解除してからご利用ください。

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Convert a color PDF to grayscale on device; preview first page, export a new PDF. Core Image CIColorControls saturation=0.
- Screenshot 1 text overlay: `PDF 白黒`
- Review notes: Renders pages with PDFKit, desaturates via Core Image, rebuilds a PDF of images. No network calls, no login.
- Suggested price: ¥1,500 ($9.99)

---

## 9. 写真 日付 修正 - PhotoDateFix

- Bundle ID: `com.twotouch.photodatefix`
- IAP: `com.twotouch.photodatefix.pro`
- App Store name: `写真 日付 修正`
- Subtitle: `写真の撮影日をまとめて修正`
- Keywords: `写真,日付,変更,撮影日,EXIF,修正,時刻,メタデータ,写真整理,photo,date,fix`
- Promotional text: `写真の撮影日（EXIF）をまとめて変更して、写真ライブラリに保存。処理はすべて端末内で完結します。`
- Description (JP):

  写真の撮影日を、まとめて変更。
  写真を選んで新しい日付と時刻を指定するだけ。撮影日（EXIF）を書き換えた写真を、新しい写真としてライブラリに保存します。

  ■ できること
  ・複数の写真をまとめて選択
  ・新しい日付と時刻を指定して撮影日を変更
  ・変更後の写真を写真ライブラリに保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・古い写真の撮影日が間違っていて、並び順を直したいとき
  ・別の日付として整理したい写真があるとき

  ■ ご注意
  ・変更後の写真は新しい写真として追加されます。元の写真はそのまま残ります。
  ・写真ライブラリへの追加の許可が必要です。

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Rewrite EXIF DateTimeOriginal/DateTime for selected photos via PHPicker + ImageIO CGImageDestination, save as new assets to Photos. On-device only.
- Screenshot 1 text overlay: `写真 日付 修正`
- Review notes: Uses PHPickerViewController, ImageIO metadata, PHPhotoLibrary addOnly authorization (NSPhotoLibraryAddUsageDescription). No network calls, no login.
- Suggested price: ¥1,200 ($7.99)

---

## 10. 画像 左右反転 - ImageMirror

- Bundle ID: `com.twotouch.imagemirror`
- IAP: `com.twotouch.imagemirror.pro`
- App Store name: `画像 左右反転`
- Subtitle: `画像を左右（鏡）反転して保存`
- Keywords: `画像,左右反転,反転,ミラー,鏡,反転画像,画像編集,png,image,mirror,flip,反転保存`
- Promotional text: `画像を左右（鏡）反転してPNGで保存。プレビューで確認してから保存できます。`
- Description (JP):

  画像を左右（鏡）反転して保存。
  画像を選んで、「元の画像」と「左右反転」を見比べながら反転してPNGで保存できます。

  ■ できること
  ・画像を左右（鏡）反転
  ・元の画像と反転後のプレビューを切り替えて確認
  ・反転した画像をPNGで保存
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・自撮り写真や文字入りの画像の向きを直したいとき
  ・デザインや素材画像を左右反転して使いたいとき

  ■ 料金
  無料でお試しいただけます。2回目以降の保存にはPro（App内課金・買い切り）が必要です。

- English: Horizontally mirror an image (switch preview original/mirrored) and export PNG. On-device.
- Screenshot 1 text overlay: `画像 左右反転`
- Review notes: UIGraphicsImageRenderer flip transform + pngData; no network calls, no login.
- Suggested price: ¥1,200 ($7.99)

---

## 11. ピクセル 定規 - PixelRuler

- Bundle ID: `com.twotouch.pixelruler`
- IAP: `com.twotouch.pixelruler.pro`
- App Store name: `ピクセル 定規`
- Subtitle: `画面上の長さをピクセルで測る定規`
- Keywords: `ピクセル,定規,ものさし,測定,画面,サイズ,計測,px,ruler,pixel,measure,長さ`
- Promotional text: `画面の上で2つのハンドルをドラッグするだけで、長さをピクセル単位で測定できる定規アプリ。`
- Description (JP):

  画面の上の長さを、ピクセルで測れる定規。
  画面の上端と左端に px 目盛りの定規を表示。2つのハンドルをドラッグして、2点間の長さをピクセルとポイントで表示します。

  ■ できること
  ・画面の上端・左端に px 目盛りの定規を表示
  ・2つのハンドルをドラッグして距離を測定
  ・測定値をピクセル（px）とポイント（pt）で表示
  ・測定値をワンタップでコピー

  ■ こんなときに
  ・スクリーンショットやUIのパーツのサイズを確認したいとき
  ・画像の要素の大きさを画面上で測りたいとき

  ■ 料金
  無料でお試しいただけます。コピー回数が2回目以降になる場合はPro（App内課金・買い切り）が必要です。

- English: On-screen pixel ruler with px tick marks along the top/left edges and a draggable two-handle caliper; shows distance in px and pt; copies the reading.
- Screenshot 1 text overlay: `ピクセル 定規`
- Review notes: Pure SwiftUI Canvas + DragGesture + UIPasteboard; no network calls, no login.
- Suggested price: ¥1,200 ($7.99)

---

## 12. テレプロンプター 原稿 - Teleprompter

- Bundle ID: `com.twotouch.teleprompter`
- IAP: `com.twotouch.teleprompter.pro`
- App Store name: `テレプロンプター 原稿`
- Subtitle: `声に合わせて原稿が進むテレプロンプター`
- Keywords: `テレプロンプター,プロンプター,カンペ,原稿,読み上げ,台本,自動スクロール,音声認識,動画撮影,teleprompter,原稿用紙,配信`
- Promotional text: `声に合わせて原稿が自動で進む、日本語のテレプロンプター。ミラー反転・セルフィー録画・速度モードもひとつに。`
- Description (JP): see `docs/metadata.json` (app `6850613345`)
- English: Japanese teleprompter with voice-follow scrolling (SFSpeechRecognizer ja-JP), speed mode, mirror/invert, margins, font sizing, selfie camera recording, tap focus/exposure + lock, mic meter, script library with TXT/RTF/PDF import and card sections.
- Screenshot 1 text overlay: `テレプロンプター 原稿`
- Review notes: On-device speech recognition, front-camera recording, Photos add-only. No login, no network.
- Suggested price: ¥2,000 ($12.99) — 買い切り Pro で音声追従・セルフィー録画・複数原稿を解放

---

## 13. 全角 半角 変換 - ZenKakuHankaku

- Bundle ID: `com.twotouch.zenkakuhankaku`
- IAP: `com.twotouch.zenkakuhankaku.pro`
- App Store name: `全角 半角 変換`
- Subtitle: `全角と半角をワンタップで変換`
- Keywords: `全角,半角,変換,全角半角,半角カナ,全角カナ,文字変換,英数字,記号,zenkaku,hankaku,convert`
- Promotional text: `全角と半角をワンタップで変換。英数字・記号・カナに対応し、処理はすべて端末内で完結します。`
- Description (JP):

  全角と半角を、ワンタップで変換。
  入力欄に文字を入れて「全角 → 半角」「半角 → 全角」を選ぶだけ。結果はコピー・共有して、そのまま使えます。

  ■ できること
  ・全角 → 半角、半角 → 全角の変換を切り替え
  ・全角英数字・記号・スペース ↔ 半角英数字・記号・スペース
  ・全角カナ ↔ 半角カナ（濁点・半濁点の合成にも対応）
  ・貼り付け・コピー・共有・クリア
  ・文字数の確認（変換前 → 変換後）
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・全角と半角が混ざった書類やフォームの文字を整えたいとき
  ・古いシステムの半角カナを、読みやすい全角カナに直したいとき
  ・入力条件に合わせて、半角英数字にそろえたいとき

  ■ 料金
  無料でお試しいただけます。2回目以降のコピー・共有にはPro（App内課金・買い切り）が必要です。

- English: Full-width ↔ half-width converter for Japanese text (kana, alphanumerics, symbols, spaces). Live result, paste/copy/share.
- Screenshot 1 text overlay: `全角 半角 変換`
- Review notes: SwiftUI text transform via String.applyingTransform(.fullwidthToHalfwidth/.halfwidthToFullwidth); no network calls, no login.
- Suggested price: ¥1,200 ($7.99)

---

## 14. 曲 テンポ 測定 - TempoMeasure

- Bundle ID: `com.twotouch.tempomeasure`
- IAP: `com.twotouch.tempomeasure.pro`
- App Store name: `曲 テンポ 測定`
- Subtitle: `タップで曲のテンポBPMを測定`
- Keywords: `テンポ,BPM,測定,曲,タップ,メトロノーム,音楽,リズム,拍子,tempo,beat,tap`
- Promotional text: `曲に合わせて一定の間隔でタップするだけ。手元でテンポ（BPM）を測れます。`
- Description (JP):

  曲のテンポを、タップで測定。
  音楽に合わせて画面を一定の間隔でタップするだけで、テンポ（BPM）を表示します。楽器の練習にも、DJの選曲にも。

  ■ できること
  ・タップでテンポ（BPM）を測定（小数第1位まで表示）
  ・平均間隔（秒）とタップ回数を表示
  ・3秒以上間隔が空くと自動で最初から数え直し
  ・測定結果を記録として保存（最新20件）
  ・タップのたびに触覚フィードバック
  ・すべての処理を端末内で完結（アップロードなし）

  ■ こんなときに
  ・好きな曲のテンポを調べたいとき
  ・楽器の練習で、曲に合わせた速さを確認したいとき
  ・DJや動画編集で、BPMの目安を知りたいとき

  ■ 料金
  無料でお試しいただけます。2回目以降の記録の保存にはPro（App内課金・買い切り）が必要です。

- English: Tap-tempo BPM measurement tool. Tap along to a song; shows BPM (1 decimal), average interval, tap count; saves up to 20 results; haptic feedback.
- Screenshot 1 text overlay: `曲 テンポ 測定`
- Review notes: Pure SwiftUI tap timing + UIImpactFeedbackGenerator + local UserDefaults history; no network calls, no login.
- Suggested price: ¥1,200 ($7.99)

---

## Shared screenshot checklist (each app)

1. Shot 1 — exact search phrase large (`PDF パスワード 解除`, `PDF ページ 削除`, `グリーンノイズ`, `webp JPG 変換`) with the main action visible.
2. Shot 2 — before/after or success state ("解除できました", list of pages, player running).
3. Shot 3 — "端末内で処理 / アップロードなし" trust strip.
4. App name (30 chars max), subtitle (30), keyword field (100 chars) entered per App Store Connect rules.
