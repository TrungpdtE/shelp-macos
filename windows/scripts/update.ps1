$ErrorActionPreference = "Stop"

$InstallDir = Join-Path $env:LOCALAPPDATA "shelp"
$SourceFile = Join-Path $InstallDir "source_dir.txt"

if (-not (Test-Path $SourceFile)) {
  Write-Error "supdate: source checkout not found. Reinstall from a git checkout first."
}

$SourceDir = (Get-Content -Path $SourceFile -Encoding UTF8 | Select-Object -First 1).Trim()
$GitRoot = $SourceDir
$ParentDir = Split-Path -Parent $SourceDir

if (-not (Test-Path (Join-Path $GitRoot ".git")) -and (Test-Path (Join-Path $ParentDir ".git"))) {
  $GitRoot = $ParentDir
}

if (-not (Test-Path (Join-Path $GitRoot ".git"))) {
  Write-Error "supdate: source checkout is not a git repository: $SourceDir"
}

git -C $GitRoot pull --ff-only
& (Join-Path $SourceDir "install.ps1") -OverwriteCheatsheets
