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

## Shared screenshot checklist (each app)

1. Shot 1 — exact search phrase large (`PDF パスワード 解除`, `PDF ページ 削除`, `グリーンノイズ`, `webp JPG 変換`) with the main action visible.
2. Shot 2 — before/after or success state ("解除できました", list of pages, player running).
3. Shot 3 — "端末内で処理 / アップロードなし" trust strip.
4. App name (30 chars max), subtitle (30), keyword field (100 chars) entered per App Store Connect rules.
