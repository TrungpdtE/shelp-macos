$ErrorActionPreference = "Stop"

$AppName = "shelp"
$InstallDir = if ($env:SHELP_HOME) { $env:SHELP_HOME } else { Join-Path $env:LOCALAPPDATA $AppName }
$BinDir = Join-Path $InstallDir "bin"
$CheatsheetDir = Join-Path $InstallDir "cheatsheets"
$RunnerPath = Join-Path $BinDir "shelp.ps1"

function Fail {
  param([string]$Message)
  Write-Error "shelp-config: $Message"
}

function Pause-Config {
  Write-Host ""
  [void](Read-Host "Press Enter to continue")
}

function Get-CommandForTopic {
  param([string]$Topic)

  switch ($Topic) {
    "kubernetes" { "sk8s"; break }
    default { "s$Topic" }
  }
}

function Test-TopicName {
  param([string]$Topic)
  return $Topic -match "^[a-z0-9_-]+$"
}

function New-CommandShim {
  param([string]$Topic)

  $CommandName = Get-CommandForTopic -Topic $Topic
  $CommandPath = Join-Path $BinDir "$CommandName.cmd"
  $Content = @"
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%LOCALAPPDATA%\shelp\bin\shelp.ps1" -TopicCommand "%~n0" %*
"@

  New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
  Set-Content -Path $CommandPath -Value $Content -Encoding ASCII
}

function Assert-Installed {
  if (-not (Test-Path $CheatsheetDir)) {
    Fail "installed cheatsheet directory not found: $CheatsheetDir"
  }

  if (-not (Test-Path $RunnerPath)) {
    Fail "shelp is not installed in $BinDir. Run windows\install.ps1 first."
  }
}

function Show-Header {
  Clear-Host
  Write-Host "shelp-config"
  Write-Host "============"
  Write-Host "Cheatsheets: $CheatsheetDir"
  Write-Host ""
}

function Read-Topic {
  $Topic = (Read-Host "Topic name (example: git, docker, aws)").Trim().ToLowerInvariant()

  if (-not (Test-TopicName -Topic $Topic)) {
    Write-Host "Invalid topic. Use lowercase letters, numbers, underscore, or hyphen."
    return $null
  }

  return $Topic
}

function Read-ExistingTopic {
  $Topic = Read-Topic
  if (-not $Topic) {
    return $null
  }

  $File = Join-Path $CheatsheetDir "$Topic.txt"
  if (-not (Test-Path $File)) {
    Write-Host "Topic not found: $Topic"
    return $null
  }

  return $Topic
}

function Show-TopicLines {
  param([string]$Topic)

  $File = Join-Path $CheatsheetDir "$Topic.txt"
  Write-Host ""
  Write-Host "$Topic ($(Get-CommandForTopic -Topic $Topic))"
  Write-Host ""

  if ((Test-Path $File) -and ((Get-Item $File).Length -gt 0)) {
    $Index = 1
    Get-Content -Path $File -Encoding UTF8 | ForEach-Object {
      "{0,5}  {1}" -f $Index, $_
      $Index++
    }
  } else {
    Write-Host "(empty)"
  }
}

function Show-Topics {
  Show-Header
  Write-Host "Topics"
  Write-Host ""

  Get-ChildItem -Path $CheatsheetDir -Filter "*.txt" |
    Sort-Object Name |
    ForEach-Object {
      "{0,-16} {1}" -f (Get-CommandForTopic -Topic $_.BaseName), $_.Name
    }

  Pause-Config
}

function New-Topic {
  Show-Header
  Write-Host "Create Topic"
  Write-Host ""

  $Topic = Read-Topic
  if (-not $Topic) {
    Pause-Config
    return
  }

  $File = Join-Path $CheatsheetDir "$Topic.txt"
  if (Test-Path $File) {
    Write-Host "Topic already exists: $Topic"
  } else {
    New-Item -ItemType File -Path $File | Out-Null
    New-CommandShim -Topic $Topic
    Write-Host "Created $File and command $(Get-CommandForTopic -Topic $Topic)."
  }

  Pause-Config
}

function Add-Line {
  Show-Header
  Write-Host "Add Command Line"
  Write-Host ""

  $Topic = Read-ExistingTopic
  if (-not $Topic) {
    Pause-Config
    return
  }

  $CommandText = Read-Host "Command to show"
  if ([string]::IsNullOrWhiteSpace($CommandText)) {
    Write-Host "Nothing added."
    Pause-Config
    return
  }

  $Description = Read-Host "Description"
  $Line = "{0,-28} {1}" -f $CommandText, $Description
  Add-Content -Path (Join-Path $CheatsheetDir "$Topic.txt") -Value $Line -Encoding UTF8
  Write-Host "Added to $Topic.txt."
  Pause-Config
}

function Edit-Line {
  Show-Header
  Write-Host "Edit Command Line"
  Write-Host ""

  $Topic = Read-ExistingTopic
  if (-not $Topic) {
    Pause-Config
    return
  }

  $File = Join-Path $CheatsheetDir "$Topic.txt"
  $Lines = @(Get-Content -Path $File -Encoding UTF8)
  Show-TopicLines -Topic $Topic

  $LineNumber = Read-Host "Line number to edit"
  if (-not ($LineNumber -match "^[0-9]+$") -or [int]$LineNumber -lt 1 -or [int]$LineNumber -gt $Lines.Count) {
    Write-Host "Invalid line number."
    Pause-Config
    return
  }

  $Index = [int]$LineNumber - 1
  Write-Host ""
  Write-Host "Current: $($Lines[$Index])"
  $NewLine = Read-Host "New full line"
  if ([string]::IsNullOrWhiteSpace($NewLine)) {
    Write-Host "Nothing changed."
    Pause-Config
    return
  }

  $Lines[$Index] = $NewLine
  Set-Content -Path $File -Value $Lines -Encoding UTF8
  Write-Host "Updated line $LineNumber in $Topic.txt."
  Pause-Config
}

function Remove-Line {
  Show-Header
  Write-Host "Delete Command Line"
  Write-Host ""

  $Topic = Read-ExistingTopic
  if (-not $Topic) {
    Pause-Config
    return
  }

  $File = Join-Path $CheatsheetDir "$Topic.txt"
  $Lines = @(Get-Content -Path $File -Encoding UTF8)
  Show-TopicLines -Topic $Topic

  $LineNumber = Read-Host "Line number to delete"
  if (-not ($LineNumber -match "^[0-9]+$") -or [int]$LineNumber -lt 1 -or [int]$LineNumber -gt $Lines.Count) {
    Write-Host "Invalid line number."
    Pause-Config
    return
  }

  $Index = [int]$LineNumber - 1
  Write-Host ""
  Write-Host "Delete: $($Lines[$Index])"
  $Confirm = Read-Host "Type yes to confirm"
  if ($Confirm -ne "yes") {
    Write-Host "Nothing deleted."
    Pause-Config
    return
  }

  $Remaining = @()
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    if ($i -ne $Index) {
      $Remaining += $Lines[$i]
    }
  }

  Set-Content -Path $File -Value $Remaining -Encoding UTF8
  Write-Host "Deleted line $LineNumber from $Topic.txt."
  Pause-Config
}

function View-Topic {
  Show-Header
  Write-Host "View Topic"
  Write-Host ""

  $Topic = Read-ExistingTopic
  if ($Topic) {
    Show-TopicLines -Topic $Topic
  }

  Pause-Config
}

Assert-Installed

while ($true) {
  Show-Header
  Write-Host "1. List topics"
  Write-Host "2. View topic"
  Write-Host "3. Add command line"
  Write-Host "4. Edit command line"
  Write-Host "5. Delete command line"
  Write-Host "6. Create new topic"
  Write-Host "7. Quit"
  Write-Host ""

  $Choice = Read-Host "Choose an option"

  switch ($Choice) {
    "1" { Show-Topics }
    "2" { View-Topic }
    "3" { Add-Line }
    "4" { Edit-Line }
    "5" { Remove-Line }
    "6" { New-Topic }
    { $_ -in @("7", "q", "quit", "exit") } { exit 0 }
    default {
      Write-Host "Unknown option."
      Pause-Config
    }
  }
}
