# Copies position videos for Firebase upload, removes APK bloat (raw + position assets)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root "assets\videos"
$upload = Join-Path $root "tools\training_videos_for_upload"
$raw = Join-Path $root "android\app\src\main\res\raw"

New-Item -ItemType Directory -Force -Path $upload | Out-Null

Get-ChildItem "$assets\*.mp4" | Where-Object { $_.Name -match '^(c|d|m|h)\d+\.mp4$' } | ForEach-Object {
    Copy-Item $_.FullName (Join-Path $upload $_.Name) -Force
    Remove-Item $_.FullName -Force
    Write-Host "Removed from APK assets (kept copy for upload): $($_.Name)"
}

if (Test-Path $raw) {
    Get-ChildItem "$raw\*.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
    Write-Host "Removed duplicate res/raw/*.mp4"
}

Write-Host ""
Write-Host "Next: firebase deploy --only storage"
Write-Host "Then:  .\tools\upload_training_videos.ps1"
