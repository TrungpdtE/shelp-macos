param(
  [switch]$OverwriteCheatsheets
)

$ErrorActionPreference = "Stop"

$AppName = "shelp"
$InstallDir = Join-Path $env:LOCALAPPDATA $AppName
$BinDir = Join-Path $InstallDir "bin"
$CheatsheetDir = Join-Path $InstallDir "cheatsheets"
$ScriptsDir = Join-Path $InstallDir "scripts"
$SourceDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceFile = Join-Path $InstallDir "source_dir.txt"

function Get-CommandForTopic {
  param([string]$Topic)

  switch ($Topic) {
    "kubernetes" { "sk8s"; break }
    default { "s$Topic" }
  }
}

function New-Shim {
  param(
    [string]$CommandName,
    [string]$PowerShellFile,
    [string]$ForwardedCommand = ""
  )

  $ShimPath = Join-Path $BinDir "$CommandName.cmd"

  if ($ForwardedCommand) {
    $Content = @"
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%LOCALAPPDATA%\shelp\bin\$PowerShellFile" -TopicCommand "$ForwardedCommand" %*
"@
  } else {
    $Content = @"
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%LOCALAPPDATA%\shelp\bin\$PowerShellFile" %*
"@
  }

  Set-Content -Path $ShimPath -Value $Content -Encoding ASCII
}

function Add-ToUserPath {
  param([string]$PathToAdd)

  $CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
  $Parts = @()
  if (-not [string]::IsNullOrWhiteSpace($CurrentPath)) {
    $Parts = $CurrentPath -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
  }

  if ($Parts -notcontains $PathToAdd) {
    $NewPath = (($Parts + $PathToAdd) -join ";")
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    Write-Host "Added $PathToAdd to user PATH."
  }

  if (($env:Path -split ";") -notcontains $PathToAdd) {
    $env:Path = "$env:Path;$PathToAdd"
  }
}

New-Item -ItemType Directory -Force -Path $BinDir, $CheatsheetDir, $ScriptsDir | Out-Null

Copy-Item -Path (Join-Path $SourceDir "shelp.ps1") -Destination (Join-Path $BinDir "shelp.ps1") -Force
Copy-Item -Path (Join-Path $SourceDir "shelp-config.ps1") -Destination (Join-Path $BinDir "shelp-config.ps1") -Force
Copy-Item -Path (Join-Path $SourceDir "scripts\update.ps1") -Destination (Join-Path $ScriptsDir "update.ps1") -Force

Get-ChildItem -Path (Join-Path $SourceDir "cheatsheets") -Filter "*.txt" | ForEach-Object {
  $Destination = Join-Path $CheatsheetDir $_.Name
  if ($OverwriteCheatsheets -or -not (Test-Path $Destination)) {
    Copy-Item -Path $_.FullName -Destination $Destination -Force
  }
}

Set-Content -Path $SourceFile -Value $SourceDir -Encoding UTF8

New-Shim -CommandName "shelp" -PowerShellFile "shelp.ps1" -ForwardedCommand "shelp"
New-Shim -CommandName "shelp-config" -PowerShellFile "shelp-config.ps1"
New-Shim -CommandName "supdate" -PowerShellFile "..\scripts\update.ps1"

Get-ChildItem -Path $CheatsheetDir -Filter "*.txt" | ForEach-Object {
  $CommandName = Get-CommandForTopic -Topic $_.BaseName
  New-Shim -CommandName $CommandName -PowerShellFile "shelp.ps1" -ForwardedCommand $CommandName
}

Add-ToUserPath -PathToAdd $BinDir

Write-Host ""
Write-Host "Installed shelp for Windows successfully."
Write-Host "Open a new Windows Terminal tab, then run: shelp"
