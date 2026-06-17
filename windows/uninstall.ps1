$ErrorActionPreference = "Stop"

$AppName = "shelp"
$InstallDir = Join-Path $env:LOCALAPPDATA $AppName
$BinDir = Join-Path $InstallDir "bin"

function Remove-FromUserPath {
  param([string]$PathToRemove)

  $CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if ([string]::IsNullOrWhiteSpace($CurrentPath)) {
    return
  }

  $Parts = $CurrentPath -split ";" |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) -and $_ -ne $PathToRemove }

  [Environment]::SetEnvironmentVariable("Path", ($Parts -join ";"), "User")
}

Remove-FromUserPath -PathToRemove $BinDir

if (Test-Path $InstallDir) {
  Remove-Item -Path $InstallDir -Recurse -Force
}

Write-Host "Uninstalled shelp for Windows."
