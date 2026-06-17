param(
  [string]$TopicCommand = ""
)

$ErrorActionPreference = "Stop"

$AppName = "shelp"
$InstallDir = if ($env:SHELP_HOME) { $env:SHELP_HOME } else { Join-Path $env:LOCALAPPDATA $AppName }
$CheatsheetDir = Join-Path $InstallDir "cheatsheets"

function Get-TopicFromCommand {
  param([string]$CommandName)

  switch ($CommandName) {
    "sk8s" { "kubernetes"; break }
    default {
      if ($CommandName.StartsWith("s")) {
        $CommandName.Substring(1)
      } else {
        $CommandName
      }
    }
  }
}

function Get-CommandForTopic {
  param([string]$Topic)

  switch ($Topic) {
    "kubernetes" { "sk8s"; break }
    default { "s$Topic" }
  }
}

function Show-Help {
  Write-Output "Developer Cheat Sheet"
  Write-Output ""
  Write-Output "Available commands"
  Write-Output ""

  if (Test-Path $CheatsheetDir) {
    Get-ChildItem -Path $CheatsheetDir -Filter "*.txt" |
      Sort-Object Name |
      ForEach-Object {
        Get-CommandForTopic -Topic $_.BaseName
      }
  }

  Write-Output "shelp-config"
  Write-Output "supdate"
  Write-Output ""
  Write-Output "Example"
  Write-Output ""
  Write-Output "sgit"
  Write-Output "sdocker"
}

function Show-Cheatsheet {
  param([string]$CommandName)

  $Topic = Get-TopicFromCommand -CommandName $CommandName
  $File = Join-Path $CheatsheetDir "$Topic.txt"

  if (-not (Test-Path $File)) {
    Write-Error "Cheatsheet not found: $File"
  }

  Get-Content -Path $File -Encoding UTF8
}

if ([string]::IsNullOrWhiteSpace($TopicCommand)) {
  Show-Help
} elseif ($TopicCommand -eq "shelp") {
  Show-Help
} else {
  Show-Cheatsheet -CommandName $TopicCommand
}
