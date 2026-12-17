/**
 * Upload training videos to Hostinger via the same upload.php used for posts.
 * Usage: node tools/upload_training_videos_hostinger.mjs
 */
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..');
const sourceDir = path.join(root, 'tools', 'training_videos_for_upload');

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

async function resolveFolder() {
  // Prefer dedicated training/ folder once config.php is deployed.
  try {
    const probe = path.join(sourceDir, 'c1.mp4');
    if (fs.existsSync(probe)) {
      await uploadOne(probe, 'training', 'c1');
      return { folder: 'training', prefix: '', alreadyUploaded: 'c1' };
    }
  } catch (e) {
    console.warn('training folder not ready:', e.message);
  }
  // Fallback: posts/tv_<code>.mp4 (works with current live config)
  return { folder: 'posts', prefix: 'tv_', alreadyUploaded: null };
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

  const { folder, prefix, alreadyUploaded } = await resolveFolder();
  console.log(`Uploading ${files.length} videos → folder=${folder} prefix=${prefix}`);

  let ok = 0;
  let fail = 0;
  for (const f of files) {
    const code = f.replace(/\.mp4$/i, '');
    if (alreadyUploaded === code && folder === 'training') {
      console.log('OK', f, '(probe)');
      ok++;
      continue;
    }
    try {
      const url = await uploadOne(path.join(sourceDir, f), folder, prefix + code);
      console.log('OK', f, '->', url);
      ok++;
    } catch (e) {
      console.error('FAIL', f, e.message);
      fail++;
    }
  }
  console.log(`Done. ok=${ok} fail=${fail}`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
