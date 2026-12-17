/**
 * Upload rating-test videos to Hostinger.
 * Usage: node tools/upload_rating_videos.mjs
 */
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const sourceDir = path.join(__dirname, 'rating_videos_upload');

const UPLOAD_URL = 'https://tixorat.shop/acadima/api/upload.php';
const API_KEY = '852243e73aebb436727bbc23d079cdd54c9f8480ea94a6f7';

async function uploadOne(filePath, folder, fileId) {
  const form = new FormData();
  form.append('api_key', API_KEY);
  form.append('folder', folder);
  form.append('file_id', fileId);
  const blob = new Blob([fs.readFileSync(filePath)], { type: 'video/mp4' });
  form.append('file', blob, `${fileId}.mp4`);

  const res = await fetch(UPLOAD_URL, {
    method: 'POST',
    headers: { 'X-Academia-Api-Key': API_KEY },
    body: form,
  });
  const text = await res.text();
  let json;
  try {
    json = JSON.parse(text);
  } catch {
    throw new Error(`${path.basename(filePath)}: ${res.status} ${text.slice(0, 200)}`);
  }
  if (!res.ok || !json.success) {
    throw new Error(`${path.basename(filePath)}: ${json.message || text}`);
  }
  return json.url;
}

async function main() {
  if (!fs.existsSync(sourceDir)) {
    console.error('Missing', sourceDir);
    process.exit(1);
  }
  const files = fs
    .readdirSync(sourceDir)
    .filter((f) => f.endsWith('.mp4'))
    .sort();
  if (!files.length) {
    console.error('No mp4 files');
    process.exit(1);
  }

  let ok = 0;
  let fail = 0;
  for (const f of files) {
    const code = f.replace(/\.mp4$/i, '');
    const filePath = path.join(sourceDir, f);
    console.log('Uploading', f, `(${fs.statSync(filePath).size} bytes)`);
    try {
      const postsUrl = await uploadOne(filePath, 'posts', `tv_${code}`);
      console.log('OK posts', f, '->', postsUrl);
      ok++;
    } catch (e) {
      console.error('FAIL posts', f, e.message);
      fail++;
      continue;
    }
    try {
      const trainingUrl = await uploadOne(filePath, 'training', code);
      console.log('OK training', f, '->', trainingUrl);
    } catch (e) {
      console.warn('WARN training', f, e.message);
    }
  }
  console.log(`Done. ok=${ok} fail=${fail}`);
  process.exit(fail ? 1 : 0);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
