"""Upload rating-test videos to Hostinger (posts/tv_<code>.mp4, then training/)."""
from __future__ import annotations

import json
import sys
import urllib.error
import urllib.request
from pathlib import Path

UPLOAD_URL = "https://tixorat.shop/acadima/api/upload.php"
API_KEY = "852243e73aebb436727bbc23d079cdd54c9f8480ea94a6f7"
SOURCE = Path(__file__).resolve().parent / "rating_videos_upload"


def _multipart(fields: dict[str, str], file_path: Path, file_id: str) -> tuple[bytes, str]:
    boundary = "----AcadimaRatingUpload7f3a"
    lines: list[bytes] = []
    for key, value in fields.items():
        lines.append(f"--{boundary}".encode())
        lines.append(f'Content-Disposition: form-data; name="{key}"'.encode())
        lines.append(b"")
        lines.append(value.encode())
    lines.append(f"--{boundary}".encode())
    lines.append(
        f'Content-Disposition: form-data; name="file"; filename="{file_id}.mp4"'.encode()
    )
    lines.append(b"Content-Type: video/mp4")
    lines.append(b"")
    body_head = b"\r\n".join(lines) + b"\r\n"
    body_tail = f"\r\n--{boundary}--\r\n".encode()
    return body_head + file_path.read_bytes() + body_tail, boundary


def upload_one(file_path: Path, folder: str, file_id: str) -> str:
    body, boundary = _multipart(
        {"api_key": API_KEY, "folder": folder, "file_id": file_id},
        file_path,
        file_id,
    )
    req = urllib.request.Request(
        UPLOAD_URL,
        data=body,
        method="POST",
        headers={
            "Content-Type": f"multipart/form-data; boundary={boundary}",
            "X-Academia-Api-Key": API_KEY,
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=180) as res:
            raw = res.read().decode("utf-8", "replace")
            status = res.status
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        raise RuntimeError(f"{file_id} HTTP {e.code}: {raw[:300]}") from e
    try:
        payload = json.loads(raw)
    except json.JSONDecodeError as e:
        raise RuntimeError(f"{file_id} status={status} {raw[:300]}") from e
    if not payload.get("success"):
        raise RuntimeError(f"{file_id}: {payload.get('message') or raw}")
    return str(payload.get("url") or "")


def main() -> int:
    files = sorted(SOURCE.glob("*.mp4"))
    if not files:
        print("No files in", SOURCE)
        return 1
    ok = 0
    fail = 0
    for path in files:
        code = path.stem
        try:
            url = upload_one(path, "posts", f"tv_{code}")
            print("OK posts", path.name, "->", url)
            ok += 1
        except Exception as e:
            print("FAIL posts", path.name, e)
            fail += 1
            continue
        try:
            url = upload_one(path, "training", code)
            print("OK training", path.name, "->", url)
        except Exception as e:
            print("WARN training", path.name, e)
    print(f"Done. ok={ok} fail={fail}")
    return 1 if fail else 0


if __name__ == "__main__":
    sys.exit(main())
