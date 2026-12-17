# Upload position videos to Firebase Storage (run after prepare_video_migration.ps1)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root "tools\training_videos_for_upload"
$bucket = "gs://acadimakorakadem.firebasestorage.app/training_videos"

if (-not (Test-Path $source)) {
    Write-Error "Missing $source — run .\tools\prepare_video_migration.ps1 first"
}

if (-not (Get-Command gsutil -ErrorAction SilentlyContinue)) {
    Write-Host "Install Google Cloud SDK (gsutil) or upload manually via Firebase Console > Storage > training_videos/"
    Write-Host "Files to upload are in: $source"
    exit 1
}

Get-ChildItem "$source\*.mp4" | ForEach-Object {
    Write-Host "Uploading $($_.Name) ..."
    gsutil cp $_.FullName "$bucket/$($_.Name)"
}
Write-Host "Upload complete."
