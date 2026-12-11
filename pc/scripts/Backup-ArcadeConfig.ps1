<#
.SYNOPSIS
    Zips everything in RetroBat that cannot be downloaded again: settings,
    saves, BIOS files, your customizations and each system's game list.

.DESCRIPTION
    Writes C:\Arcade\Backups\arcade-config-<date>-<time>.zip and keeps the
    newest few. Games, emulators, themes and scraped artwork are left out
    because they are large and can be re-copied or re-downloaded.

    If a second folder is given (or G:\Arcade\Backups exists), the zip is also
    copied there so the backup survives a failure of the main drive.

    Close RetroBat first; files it has open are skipped and listed.
    No elevation needed.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File C:\Arcade\Scripts\Backup-ArcadeConfig.ps1
#>
[CmdletBinding()]
param(
    [string]$RetroBatRoot  = 'C:\Arcade\RetroBat',
    [string]$BackupDir     = 'C:\Arcade\Backups',
    [string]$SecondCopyDir = 'G:\Arcade\Backups',
    [int]$Keep = 10
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (-not (Test-Path (Join-Path $RetroBatRoot 'RetroBat.exe'))) { throw "RetroBat not found at $RetroBatRoot" }
if (-not (Test-Path $BackupDir)) { New-Item -ItemType Directory -Path $BackupDir | Out-Null }

$root = (Resolve-Path $RetroBatRoot).Path.TrimEnd('\')

# Collect the files to keep.
$files = New-Object System.Collections.Generic.List[System.IO.FileInfo]

foreach ($name in 'retrobat.ini') {
    $p = Join-Path $root $name
    if (Test-Path $p) { $files.Add((Get-Item $p)) }
}

# Whole folders.
foreach ($folder in 'user', 'saves', 'bios', 'decorations', 'cheats') {
    $p = Join-Path $root $folder
    if (Test-Path $p) { Get-ChildItem -Path $p -Recurse -File -Force | ForEach-Object { $files.Add($_) } }
}

# Frontend settings, without the downloadable themes, music and videos.
$es = Join-Path $root 'emulationstation'
Get-ChildItem -Path $es -File -Force -Include '*.cfg' -Recurse -Depth 0 -ErrorAction SilentlyContinue | ForEach-Object { $files.Add($_) }
$esHome = Join-Path $es '.emulationstation'
if (Test-Path $esHome) {
    Get-ChildItem -Path $esHome -File -Force | Where-Object { $_.Extension -in '.cfg', '.xml', '.json' } | ForEach-Object { $files.Add($_) }
    foreach ($sub in 'themesettings', 'scripts', 'collections') {
        $p = Join-Path $esHome $sub
        if (Test-Path $p) { Get-ChildItem -Path $p -Recurse -File -Force | ForEach-Object { $files.Add($_) } }
    }
}

# Game lists hold favorites, play counts and scraped descriptions.
$roms = Join-Path $root 'roms'
if (Test-Path $roms) {
    Get-ChildItem -Path $roms -Directory | ForEach-Object {
        $g = Join-Path $_.FullName 'gamelist.xml'
        if (Test-Path $g) { $files.Add((Get-Item $g)) }
    }
}

$stamp   = Get-Date -Format 'yyyyMMdd-HHmmss'
$zipPath = Join-Path $BackupDir "arcade-config-$stamp.zip"
$skipped = @()
$added   = 0
$bytes   = 0

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($f in $files) {
        $entryName = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
        try {
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $entryName, [System.IO.Compression.CompressionLevel]::Optimal)
            $added++
            $bytes += $f.Length
        }
        catch {
            $skipped += $f.FullName
        }
    }
}
finally {
    $zip.Dispose()
}

"Backed up {0} files ({1:N1} MB) to {2} ({3:N1} MB zipped)" -f $added, ($bytes / 1MB), $zipPath, ((Get-Item $zipPath).Length / 1MB)
if ($skipped.Count -gt 0) {
    "Skipped {0} files that were in use (close RetroBat and run again to include them):" -f $skipped.Count
    $skipped | Select-Object -First 20 | ForEach-Object { "  $_" }
}

# Keep only the newest backups.
Get-ChildItem -Path $BackupDir -Filter 'arcade-config-*.zip' | Sort-Object Name -Descending | Select-Object -Skip $Keep | ForEach-Object {
    Remove-Item $_.FullName -Force
    "Removed old backup {0}" -f $_.Name
}

# Second copy on another drive, if that drive is there.
if ($SecondCopyDir) {
    $drive = Split-Path -Qualifier $SecondCopyDir
    if (Test-Path "$drive\") {
        if (-not (Test-Path $SecondCopyDir)) { New-Item -ItemType Directory -Path $SecondCopyDir -Force | Out-Null }
        Copy-Item -Path $zipPath -Destination $SecondCopyDir -Force
        "Second copy written to {0}" -f $SecondCopyDir
        Get-ChildItem -Path $SecondCopyDir -Filter 'arcade-config-*.zip' | Sort-Object Name -Descending | Select-Object -Skip $Keep | ForEach-Object { Remove-Item $_.FullName -Force }
    }
    else {
        "No second copy: drive {0} is not present." -f $drive
    }
}
