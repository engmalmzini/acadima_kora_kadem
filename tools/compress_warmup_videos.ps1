# Shrinks warmup videos bundled in APK (requires ffmpeg in PATH)
$ErrorActionPreference = "Stop"
$dir = Join-Path (Split-Path -Parent $PSScriptRoot) "assets\videos"
Get-ChildItem "$dir\v*.mp4" | ForEach-Object {
    $tmp = "$($_.FullName).tmp.mp4"
    Write-Host "Compressing $($_.Name) ..."
    ffmpeg -y -i $_.FullName -c:v libx264 -profile:v baseline -level 3.1 -pix_fmt yuv420p `
        -vf "scale='min(1280,iw)':-2" -crf 28 -preset medium -movflags +faststart `
        -c:a aac -b:a 96k -ac 1 $tmp
    Move-Item -Force $tmp $_.FullName
}
Write-Host "Warmup videos compressed."
