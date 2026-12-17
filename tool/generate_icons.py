"""Generate Android/iOS launcher icons from assets/icon/app_icon.png.

Universal legacy icons for all Android devices (Samsung, Xiaomi, Pixel, Huawei,
Oppo, etc.): full square bitmap, background preserved, no adaptive-icon crop/zoom.
"""
from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "icon" / "app_icon.png"
ANDROID_RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ICONSET = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
ADAPTIVE_DIR = ANDROID_RES / "mipmap-anydpi-v26"

ANDROID_LAUNCHER = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

IOS_ICONS = {
    "Icon-App-20x20@1x.png": 20,
    "Icon-App-20x20@2x.png": 40,
    "Icon-App-20x20@3x.png": 60,
    "Icon-App-29x29@1x.png": 29,
    "Icon-App-29x29@2x.png": 58,
    "Icon-App-29x29@3x.png": 87,
    "Icon-App-40x40@1x.png": 40,
    "Icon-App-40x40@2x.png": 80,
    "Icon-App-40x40@3x.png": 120,
    "Icon-App-60x60@2x.png": 120,
    "Icon-App-60x60@3x.png": 180,
    "Icon-App-76x76@1x.png": 76,
    "Icon-App-76x76@2x.png": 152,
    "Icon-App-83.5x83.5@2x.png": 167,
    "Icon-App-1024x1024@1x.png": 1024,
}

LEGACY_LAUNCHER_NAMES = ("ic_launcher.png", "ic_launcher_round.png")
ADAPTIVE_ARTIFACTS = (
    "ic_launcher_background.png",
    "ic_launcher_foreground.png",
)


def resize_icon(source: Image.Image, size: int) -> Image.Image:
    return source.resize((size, size), Image.Resampling.LANCZOS)


def save_png(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.convert("RGBA").save(path, format="PNG", optimize=True)


def remove_adaptive_support() -> None:
    if ADAPTIVE_DIR.exists():
        shutil.rmtree(ADAPTIVE_DIR)

    for folder in ANDROID_LAUNCHER:
        for name in ADAPTIVE_ARTIFACTS:
            path = ANDROID_RES / folder / name
            if path.exists():
                path.unlink()


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(f"Missing source icon: {SOURCE}")

    source = Image.open(SOURCE).convert("RGBA")
    remove_adaptive_support()

    for folder, size in ANDROID_LAUNCHER.items():
        icon = resize_icon(source, size)
        for name in LEGACY_LAUNCHER_NAMES:
            save_png(icon, ANDROID_RES / folder / name)

    for filename, size in IOS_ICONS.items():
        save_png(resize_icon(source, size), IOS_ICONSET / filename)

    print("Generated universal legacy launcher icons for all devices.")


if __name__ == "__main__":
    main()
