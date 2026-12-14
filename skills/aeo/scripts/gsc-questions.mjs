#!/usr/bin/env node
// Apply the two AEO question filters to a Google Search Console query export.
// Usage: node gsc-questions.mjs queries.csv [--json]
// The file is a CSV exported from Search Console > Performance > Queries.
// No dependencies. Reads only; prints to stdout.

import { readFileSync } from 'node:fs';

const file = process.argv[2];
const asJson = process.argv.includes('--json');
if (!file) {
  console.error('usage: node gsc-questions.mjs <queries.csv> [--json]');
  process.exit(1);
}

// Minimal CSV parser: quoted fields, escaped quotes, CRLF, BOM.
function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  const src = text.replace(/^\uFEFF/, '');
  for (let i = 0; i < src.length; i += 1) {
    const c = src[i];
    if (quoted) {
      if (c === '"' && src[i + 1] === '"') { field += '"'; i += 1; }
      else if (c === '"') quoted = false;
      else field += c;
      continue;
    }
    if (c === '"') quoted = true;
    else if (c === ',') { row.push(field); field = ''; }
    else if (c === '\n' || c === '\r') {
      if (c === '\r' && src[i + 1] === '\n') i += 1;
      row.push(field); field = '';
      if (row.some((v) => v !== '')) rows.push(row);
      row = [];
    } else field += c;
  }
  row.push(field);
  if (row.some((v) => v !== '')) rows.push(row);
  return rows;
}

const rows = parseCsv(readFileSync(file, 'utf8'));
if (rows.length === 0) {
  console.error('empty file');
  process.exit(1);
}

// A header row has a non-numeric second cell. Otherwise the first column is the query.
const numeric = (v) => {
  const cleaned = String(v ?? '').replace(/[^\d.-]/g, '');
  return cleaned !== '' && Number.isFinite(Number(cleaned));
};
const hasHeader = rows[0].length > 1 && !numeric(rows[0][1]);
let queryIdx = 0;
let clicksIdx = 1;
let imprIdx = 2;
let start = 0;
if (hasHeader) {
  const header = rows[0].map((h) => h.trim().toLowerCase());
  const qi = header.findIndex((h) => /quer(y|ies)/.test(h));
  const ci = header.findIndex((h) => /^clicks?$/.test(h));
  const ii = header.findIndex((h) => /^impressions?$/.test(h));
  if (qi !== -1) queryIdx = qi;
  if (ci !== -1) clicksIdx = ci;
  if (ii !== -1) imprIdx = ii;
  start = 1;
}

const num = (v) => {
  const n = Number(String(v ?? '').replace(/[^\d.-]/g, ''));
  return Number.isFinite(n) ? n : 0;
};

const queries = rows.slice(start).map((r) => ({
  q: (r[queryIdx] ?? '').trim(),
  clicks: clicksIdx === -1 ? 0 : num(r[clicksIdx]),
  impressions: imprIdx === -1 ? 0 : num(r[imprIdx]),
})).filter((r) => r.q);

const words = (s) => s.split(/\s+/).filter(Boolean).length;
const QUESTION = /^(who|what|when|where|why|how|which|can|should|does|is|are)\b/i;

const question = queries.filter((r) => QUESTION.test(r.q));
const conversational = queries.filter((r) => words(r.q) >= 7);
const sum = (a, k) => a.reduce((n, r) => n + r[k], 0);
const byImpressions = (a, b) => b.impressions - a.impressions || b.clicks - a.clicks;

const report = {
  file,
  queries: queries.length,
  clicks: sum(queries, 'clicks'),
  impressions: sum(queries, 'impressions'),
  question: {
    count: question.length,
    clicks: sum(question, 'clicks'),
    impressions: sum(question, 'impressions'),
    rows: question.sort(byImpressions),
  },
  conversational: {
    count: conversational.length,
    clicks: sum(conversational, 'clicks'),
    impressions: sum(conversational, 'impressions'),
    rows: conversational.sort(byImpressions),
  },
};

if (asJson) {
  console.log(JSON.stringify(report, null, 2));
  process.exit(0);
}

const line = (r) => `${String(r.impressions).padStart(7)}  ${String(r.clicks).padStart(5)}  ${r.q}`;
console.log(`file: ${file}`);
console.log(`queries ${report.queries}, impressions ${report.impressions}, clicks ${report.clicks}`);
console.log('');
console.log(`Question-shaped (${report.question.count} queries, ${report.question.impressions} impressions)`);
console.log('   impr   clicks  query');
if (report.question.count === 0) console.log('   (none)');
for (const r of report.question.rows) console.log(line(r));
console.log('');
console.log(`Conversational, 7+ words (${report.conversational.count} queries, ${report.conversational.impressions} impressions)`);
console.log('   impr   clicks  query');
if (report.conversational.count === 0) console.log('   (none)');
for (const r of report.conversational.rows) console.log(line(r));
console.log('');
console.log('A set this thin is a signal, not a question pool. If both lists are under');
console.log('about 200 impressions, take the rest from support mail, reviews and the');
console.log('Bing AI Performance grounding queries, and say where each question came from.');
