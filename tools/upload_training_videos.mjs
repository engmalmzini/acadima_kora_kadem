/**
 * Upload position training videos to Firebase Storage.
 * Usage: node tools/upload_training_videos.mjs
 * Requires: firebase login (uses refresh token from firebase-tools)
 */
import { execSync } from 'child_process';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..');
const sourceDir = path.join(root, 'tools', 'training_videos_for_upload');
const bucket = 'acadimakorakadem.firebasestorage.app';
const folder = 'training_videos';

function getAccessToken() {
  // firebase-tools stores credentials; use gcloud if present, else firebase login token via REST
  try {
    return execSync('gcloud auth print-access-token', { encoding: 'utf8' }).trim();
  } catch (_) {}

  const home = process.env.USERPROFILE || process.env.HOME;
  const configPath = path.join(home, '.config', 'configstore', 'firebase-tools.json');
  if (!fs.existsSync(configPath)) {
    throw new Error('Not logged in. Run: firebase login');
  }
  const cfg = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const tokens = cfg.tokens || cfg.user?.tokens;
  const refresh = tokens?.refresh_token;
  if (!refresh) throw new Error('No Firebase refresh token. Run: firebase login');

  const body = new URLSearchParams({
    grant_type: 'refresh_token',
    refresh_token: refresh,
    client_id: '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com',
    client_secret: 'j9iVZmc2NHkAmtBddQAZigqI',
  });
  // Firebase CLI public OAuth client (same as firebase-tools)
  const res = execSync(
    `curl -s -X POST "https://oauth2.googleapis.com/token" -d "${body.toString()}"`,
    { encoding: 'utf8' },
  );
  const json = JSON.parse(res);
  if (!json.access_token) throw new Error('Token refresh failed: ' + res);
  return json.access_token;
}

async function uploadFile(token, filePath) {
  const name = path.basename(filePath);
  const objectName = encodeURIComponent(`${folder}/${name}`);
  const url =
    `https://storage.googleapis.com/upload/storage/v1/b/${bucket}/o` +
    `?uploadType=media&name=${objectName}`;
  const data = fs.readFileSync(filePath);
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'video/mp4',
    },
    body: data,
  });
  if (!res.ok) {
    const text = await res.text();
    throw new Error(`${name}: ${res.status} ${text}`);
  }
  console.log('OK', name);
}

async function main() {
  if (!fs.existsSync(sourceDir)) {
    console.error('Missing', sourceDir);
    process.exit(1);
  }
  const files = fs.readdirSync(sourceDir).filter((f) => f.endsWith('.mp4'));
  if (!files.length) {
    console.error('No mp4 files in', sourceDir);
    process.exit(1);
  }
  console.log(`Uploading ${files.length} files to gs://${bucket}/${folder}/`);
  const token = getAccessToken();
  for (const f of files) {
    await uploadFile(token, path.join(sourceDir, f));
  }
  console.log('Done.');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
