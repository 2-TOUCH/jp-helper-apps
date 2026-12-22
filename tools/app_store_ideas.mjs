#!/usr/bin/env node
// App Store idea probe — measures keyword-gap candidates against the live
// iTunes Search API.
//
// For each phrase it counts how many store results carry every phrase token
// in the app name, takes the strongest rating count among them (competition),
// reads the strongest adjacent result (demand signal), and scores the gap
// 0-100. Output is a ranked table, plus a JSON dump.
//
// Usage:
//   node tools/app_store_ideas.mjs --country jp --out docs/idea-probe.json
//   node tools/app_store_ideas.mjs --terms-file tools/app_store_terms.txt --top 20
//
// Terms can be one phrase per line (blank lines and # comments ignored).
// Defaults to the built-in Japanese helper-app term list.

import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const option = (name, fallback = "") => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};
const flag = (name) => args.includes(`--${name}`);
const COUNTRY = String(option("country", "jp")).toLowerCase();
const LIMIT = Math.max(10, Math.min(200, Number(option("limit", "50")) || 50));
const TOP = Math.max(1, Number(option("top", "25")) || 25);
const OUT = option("out", "");
const TERMS_FILE = option("terms-file", "");
const MIN_SCORE = Number(option("min-score", "0")) || 0;

const DEFAULT_TERMS = `
# photo / image
画像 文字 入れ
画像 結合
証明写真 作成
画像 透過
画像 ぼかし
写真 縦横 回転
画像 回転
画像 縮小
実寸 印刷
# video
動画 トリミング
動画 回転
動画 無音
動画 字幕
動画 GIF 変換
MOV MP4 変換
動画 縦横 変換
# audio
周波数 発生
音声 速度
着信音 作成
効果音 作成
曲 テンポ 測定
# documents
PDF エクセル 変換
PDF ワード 変換
PDF 画像 変換
領収書 読み取り
名刺 読み取り
手書き 文字 認識
履歴書 作成
テキスト 差分
CSV 編集
# calculators / utility
割り勘 計算
消費税 計算
単位 変換
日数 計算
年齢 計算
営業日 計算
利益率 計算
割合 計算
文字数 カウント
全角 半角 変換
税込 税抜
乱数 生成
パスワード 生成
# travel
荷物 重量
旅行 持ち物 リスト
時差 計算
海外 単位 変換
# food
コーヒー 比率
砂糖 大さじ
炊飯 水量
パスタ 茹で時間
# health
睡眠 記録
水分 摂取
血圧 記録
座りすぎ リマインダー
# education
計算 ドリル
時計 読み方
漢字 練習
九九 練習
# business
請求書 作成
見積書 作成
# files / misc
重複 写真 削除
カラーピッカー
`.trim().split(/\r?\n/).map((s) => s.trim()).filter((s) => s && !s.startsWith("#"));

function readTerms() {
  if (!TERMS_FILE) return [...new Set(DEFAULT_TERMS)];
  const raw = fs.readFileSync(path.resolve(TERMS_FILE), "utf8");
  return [...new Set(raw.split(/\r?\n/).map((s) => s.trim()).filter((s) => s && !s.startsWith("#")))];
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function norm(text) {
  return String(text || "").normalize("NFKC").toLowerCase().replace(/\s+/g, " ").trim();
}
function tokens(phrase) {
  return norm(phrase).split(" ").filter(Boolean);
}

async function search(term) {
  const url = `https://itunes.apple.com/search?term=${encodeURIComponent(term)}&entity=software&country=${COUNTRY}&limit=${LIMIT}`;
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      const res = await fetch(url, { headers: { "user-agent": "Mozilla/5.0 (jp-helper-apps ideas probe)" } });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const data = await res.json();
      return Array.isArray(data.results) ? data.results : [];
    } catch (error) {
      if (attempt === 2) return { error: String(error.message || error), results: [] };
      await sleep(1500 * (attempt + 1));
    }
  }
  return [];
}

// Score 0-100:
//  titleGap  (0-55): how few apps put the phrase in their name
//  weakness  (0-35): how few ratings the strongest name-matched app has
//  demand    (0-10): strongest adjacent (name-mismatch) result as demand signal
function titleGap(matched) {
  if (matched === 0) return 55;
  if (matched === 1) return 42;
  if (matched === 2) return 34;
  if (matched === 3) return 28;
  if (matched <= 5) return 20;
  if (matched <= 8) return 12;
  if (matched <= 12) return 6;
  return 0;
}
function weakness(maxNamed) {
  if (maxNamed <= 0) return 35;
  if (maxNamed <= 10) return 31;
  if (maxNamed <= 50) return 26;
  if (maxNamed <= 100) return 21;
  if (maxNamed <= 250) return 14;
  if (maxNamed <= 500) return 8;
  if (maxNamed <= 1000) return 3;
  return 0;
}
function demand(topAny) {
  if (topAny <= 0) return 2; // empty result page but not proven demand
  if (topAny <= 200) return 3;
  if (topAny <= 1000) return 5;
  if (topAny <= 10000) return 8;
  return 10;
}

function evaluate(phrase, results) {
  const tk = tokens(phrase);
  const named = results.filter((app) => {
    const n = norm(app.trackName);
    return tk.every((t) => n.includes(t));
  });
  named.sort((a, b) => (b.userRatingCount || 0) - (a.userRatingCount || 0));
  const matched = named.length;
  const maxNamed = matched ? named[0].userRatingCount || 0 : 0;
  const second = matched > 1 ? named[1].userRatingCount || 0 : null;
  const others = results.filter((a) => !named.includes(a));
  others.sort((a, b) => (b.userRatingCount || 0) - (a.userRatingCount || 0));
  const topAny = others.length ? others[0].userRatingCount || 0 : 0;
  const score = Math.min(100, titleGap(matched) + weakness(maxNamed) + demand(topAny));
  const verdict = score >= 70 ? "hot" : score >= 55 ? "worth probing" : score >= 40 ? "thin" : "crowded";
  return {
    phrase,
    score,
    verdict,
    matched,
    maxNamed,
    second,
    topNamed: named.slice(0, 3).map((a) => ({ name: a.trackName, ratings: a.userRatingCount || 0, price: a.price, seller: a.sellerName, id: a.trackId })),
    topAny: others.slice(0, 2).map((a) => ({ name: a.trackName, ratings: a.userRatingCount || 0, price: a.price, seller: a.sellerName, id: a.trackId })),
    results: results.length,
  };
}

async function main() {
  const terms = readTerms();
  const rows = [];
  const started = Date.now();
  for (const phrase of terms) {
    const results = await search(phrase);
    if (!Array.isArray(results)) {
      console.log(`${String(rows.length + 1).padStart(2)}/${terms.length} ${phrase} -> ERROR ${results.error}`);
      await sleep(1500);
      continue;
    }
    const row = evaluate(phrase, results);
    row.results = results.length;
    rows.push(row);
    console.log(`${String(rows.length).padStart(2)}/${terms.length} ${phrase} -> score ${row.score} (${row.verdict}) matched=${row.matched} max=${row.maxNamed} adjacentTop=${row.topAny[0]?.ratings ?? 0}`);
    await sleep(1000);
  }
  rows.sort((a, b) => b.score - a.score || a.maxNamed - b.maxNamed);
  console.log("\\n=== ranked ===");
  for (const r of rows.slice(0, TOP)) {
    if (r.score < MIN_SCORE) break;
    console.log(`${String(r.score).padStart(3)} ${r.verdict.padEnd(13)} ${r.phrase.padEnd(16)} matched=${r.matched} max=${r.maxNamed}${r.second !== null ? ` 2nd=${r.second}` : ""} | top: ${r.topNamed.map((x) => `${x.name}(${x.ratings})`).join(" ; ") || "none"}`);
  }
  const payload = { generatedAt: new Date().toISOString(), country: COUNTRY, terms: terms.length, seconds: Math.round((Date.now() - started) / 1000), rows };
  if (OUT) {
    const outPath = path.resolve(OUT);
    fs.mkdirSync(path.dirname(outPath), { recursive: true });
    fs.writeFileSync(outPath, JSON.stringify(payload, null, 1));
    console.log("\\nwrote", outPath);
  }
  if (flag("json")) console.log(JSON.stringify(payload, null, 1));
  const hot = rows.filter((r) => r.verdict === "hot" || r.verdict === "worth probing").slice(0, 8);
  console.log("\\n=== short list ===");
  for (const r of hot) console.log(`- ${r.phrase} (${r.score})`);
}
main().catch((error) => { console.error(error.stack || error.message); process.exit(1); });
