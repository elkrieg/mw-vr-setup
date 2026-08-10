#Requires -Version 5.1
# Shared helpers for mw-vr-setup scripts. Dot-source from other scripts:
#   . (Join-Path $PSScriptRoot "_common.ps1")

Set-StrictMode -Version Latest

function Get-RepoRoot {
  param([string]$ScriptsDir = $PSScriptRoot)
  return (Resolve-Path (Join-Path $ScriptsDir "..")).Path
}

function Get-MorrowindPathFile {
  param([string]$RepoRoot = (Get-RepoRoot))
  return (Join-Path $RepoRoot "local\morrowind-path.txt")
}

function Resolve-MorrowindPath {
  <#
  .SYNOPSIS
    Resolve Morrowind install path from -MorrowindPath or local/morrowind-path.txt.
    Detection/asking the user is the agent's job — scripts only consume a known path.
  #>
  param(
    [string]$RepoRoot = (Get-RepoRoot),
    [string]$MorrowindPath
  )
  $path = $null
  if ($MorrowindPath -and $MorrowindPath.Trim()) {
    $path = $MorrowindPath.Trim().Trim('"')
  } else {
    $file = Get-MorrowindPathFile -RepoRoot $RepoRoot
    if (Test-Path $file) {
      $path = (Get-Content $file -Raw).Trim().Trim('"')
    }
  }
  if (-not $path) {
    throw @"
Morrowind path unknown. Agent must resolve it (Steam libraries / existing cfgs) or ask the user,
then pass -MorrowindPath or write one line to $(Get-MorrowindPathFile -RepoRoot $RepoRoot)
"@
  }
  if (-not (Test-Path $path)) {
    throw "Morrowind path does not exist: $path"
  }
  $esm = Join-Path $path "Data Files\Morrowind.esm"
  if (-not (Test-Path $esm)) {
    throw "Morrowind.esm not found under: $path (expected Data Files\Morrowind.esm)"
  }
  return (Resolve-Path $path).Path
}

function Save-MorrowindPath {
  param(
    [Parameter(Mandatory)][string]$MorrowindPath,
    [string]$RepoRoot = (Get-RepoRoot)
  )
  $resolved = Resolve-MorrowindPath -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath
  $file = Get-MorrowindPathFile -RepoRoot $RepoRoot
  Ensure-Directory (Split-Path $file -Parent)
  Set-Content -Path $file -Value $resolved -Encoding UTF8
  return $resolved
}

function Get-SetupPaths {
  param(
    [string]$RepoRoot = (Get-RepoRoot),
    [string]$MorrowindPath
  )
  $mw = Resolve-MorrowindPath -RepoRoot $RepoRoot -MorrowindPath $MorrowindPath
  [pscustomobject]@{
    RepoRoot       = $RepoRoot
    Downloads      = Join-Path $RepoRoot "local\downloads"
    Staging        = Join-Path $RepoRoot "local\staging"
    OpenMWVR       = Join-Path $RepoRoot "local\OpenMW-VR"
    MO2            = Join-Path $RepoRoot "local\MO2"
    MO2Mods        = Join-Path $RepoRoot "local\MO2\mods"
    MO2Plugins     = Join-Path $RepoRoot "local\MO2\plugins"
    MO2Overwrite   = Join-Path $RepoRoot "local\MO2\overwrite"
    ConfigRef      = Join-Path $RepoRoot "config-reference"
    Morrowind      = $mw
    MorrowindData  = Join-Path $mw "Data Files"
    MorrowindFile  = Get-MorrowindPathFile -RepoRoot $RepoRoot
    OpenMWUser     = Join-Path $env:USERPROFILE "Documents\My Games\OpenMW"
    SevenZip       = (Get-7ZipPath)
  }
}

function Get-7ZipPath {
  foreach ($c in @(
      "C:\Program Files\7-Zip\7z.exe",
      "C:\Program Files (x86)\7-Zip\7z.exe"
    )) {
    if (Test-Path $c) { return $c }
  }
  $cmd = Get-Command 7z.exe -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "7-Zip not found. Install 7-Zip or add 7z.exe to PATH."
}

function Ensure-Directory {
  param([Parameter(Mandatory)][string]$Path)
  New-Item -ItemType Directory -Force -Path $Path | Out-Null
}

function ConvertTo-FwdSlash {
  param([Parameter(Mandatory)][string]$Path)
  return ($Path -replace '\\', '/')
}

function ConvertTo-IniEscaped {
  param([Parameter(Mandatory)][string]$Path)
  return $Path.Replace('\', '\\')
}

function Find-Download {
  param(
    [Parameter(Mandatory)][object]$Paths,
    [Parameter(Mandatory)][string]$Filter
  )
  $hit = Get-ChildItem -Path $Paths.Downloads -File -Filter $Filter -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
  if (-not $hit) {
    throw "Missing download matching '$Filter' in $($Paths.Downloads)"
  }
  return $hit
}

function Invoke-7zExtract {
  param(
    [Parameter(Mandatory)][string]$Archive,
    [Parameter(Mandatory)][string]$Destination,
    [string]$SevenZip = (Get-7ZipPath)
  )
  Ensure-Directory $Destination
  & $SevenZip x $Archive "-o$Destination" -y | Out-Null
  if ($LASTEXITCODE -ne 0) {
    throw "7-Zip extract failed ($LASTEXITCODE): $Archive"
  }
}

function Get-EnabledModNamesFromModlist {
  param([Parameter(Mandatory)][string]$ModlistPath)
  Get-Content $ModlistPath |
    Where-Object { $_ -match '^\+(.+)$' } |
    ForEach-Object { $Matches[1].Trim() }
}

function Write-BackupIfExists {
  param(
    [Parameter(Mandatory)][string]$Path,
    [string]$Tag = "before-setup"
  )
  if (-not (Test-Path $Path)) { return $null }
  $dir = Split-Path $Path -Parent
  $name = Split-Path $Path -Leaf
  $bak = Join-Path $dir ("{0}.bak-{1}-{2}" -f $name, $Tag, (Get-Date -Format "yyyyMMdd-HHmmss"))
  Copy-Item $Path $bak -Force
  return $bak
}
