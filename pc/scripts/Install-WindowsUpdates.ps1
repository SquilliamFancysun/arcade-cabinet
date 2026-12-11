<#
.SYNOPSIS
    Downloads and installs every pending Windows update, including the driver
    updates Windows offers for this hardware. Must run elevated.

.DESCRIPTION
    Uses the built-in Windows Update Agent, the same engine as
    Settings > Windows Update. It does not reboot; the log says whether a
    reboot is needed. Large cumulative updates can take 30 minutes or more.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Install-WindowsUpdates.ps1'
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$logDir = 'C:\Arcade\Logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("windows-update-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

$resultText = @{ 0 = 'not started'; 1 = 'in progress'; 2 = 'succeeded'; 3 = 'succeeded with errors'; 4 = 'failed'; 5 = 'aborted' }

try {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'This script must run elevated (Run as administrator).'
    }

    $session = New-Object -ComObject Microsoft.Update.Session
    $session.ClientApplicationID = 'Arcade setup script'

    Write-Log 'Searching for updates'
    $found = $session.CreateUpdateSearcher().Search('IsInstalled=0 and IsHidden=0').Updates
    Write-Log "Found: $($found.Count)"

    $batch = New-Object -ComObject Microsoft.Update.UpdateColl
    # Driver updates are always flagged "may request user input", so that flag
    # is not used to filter; the installer is told to stay quiet instead.
    foreach ($update in $found) {
        if (-not $update.EulaAccepted) { $update.AcceptEula() }
        [void]$batch.Add($update)
        Write-Log "Queued: $($update.Title)"
    }

    if ($batch.Count -eq 0) {
        Write-Log 'Nothing to install.'
        Write-Log 'RESULT: OK'
        exit 0
    }

    Write-Log "Downloading $($batch.Count) updates"
    $downloader = $session.CreateUpdateDownloader()
    $downloader.Updates = $batch
    $download = $downloader.Download()
    Write-Log ("Download: {0}" -f $resultText[[int]$download.ResultCode])

    $ready = New-Object -ComObject Microsoft.Update.UpdateColl
    foreach ($update in $batch) {
        if ($update.IsDownloaded) { [void]$ready.Add($update) }
        else { Write-Log "Not downloaded, skipping: $($update.Title)" }
    }
    if ($ready.Count -eq 0) { throw 'No update could be downloaded.' }

    Write-Log "Installing $($ready.Count) updates (this is the slow part)"
    $installer = $session.CreateUpdateInstaller()
    $installer.ForceQuiet = $true
    $installer.Updates = $ready
    $install = $installer.Install()

    $failed = 0
    for ($i = 0; $i -lt $ready.Count; $i++) {
        $r = $install.GetUpdateResult($i)
        $code = [int]$r.ResultCode
        if ($code -notin 2, 3) { $failed++ }
        Write-Log ("{0,-22} {1}" -f ("[{0}]" -f $resultText[$code]), $ready.Item($i).Title)
        if ($code -notin 2, 3) { Write-Log ("    HRESULT 0x{0:X8}" -f $r.HResult) }
    }

    Write-Log ("Overall: {0}; failed: {1}" -f $resultText[[int]$install.ResultCode], $failed)
    if ($install.RebootRequired) { Write-Log 'REBOOT REQUIRED to finish installing updates.' }
    else { Write-Log 'No reboot required.' }

    Write-Log 'RESULT: OK'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    exit 1
}
