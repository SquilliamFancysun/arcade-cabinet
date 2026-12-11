<#
.SYNOPSIS
    Runs at every sign-in while arcade mode is on. Does nothing unless the
    account signing in is the arcade account; for that account it starts Steam
    in the background and then RetroBat.

.DESCRIPTION
    Registered by Enable-ArcadeMode.ps1 and removed by Disable-ArcadeMode.ps1.
    The first time the arcade account signs in, it also applies the per-user
    settings (Set-UserBaseline.ps1, notifications off, no screensaver).
    Not meant to be run by hand.
#>
[CmdletBinding()]
param(
    [string]$Account      = 'Arcade',
    [string]$RetroBatRoot = 'C:\Arcade\RetroBat'
)

if ($env:USERNAME -ne $Account) { exit 0 }

$ErrorActionPreference = 'Continue'
$scripts = Split-Path -Parent $MyInvocation.MyCommand.Path
$log     = Join-Path $env:LOCALAPPDATA 'arcade-session.log'
function Write-Log { param([string]$m) Add-Content -Path $log -Value ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -Encoding UTF8 }

Write-Log 'Sign-in'

# One-time per-user setup for this account.
$marker = 'HKCU:\Software\ArcadeCabinet'
if (-not (Test-Path $marker)) { New-Item -Path $marker -Force | Out-Null }
if ((Get-ItemProperty -Path $marker -Name UserSetupDone -ErrorAction SilentlyContinue).UserSetupDone -ne 1) {
    try {
        & (Join-Path $scripts 'Set-UserBaseline.ps1') | ForEach-Object { Write-Log "  $_" }

        # No toast notifications over the games.
        $push = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications'
        if (-not (Test-Path $push)) { New-Item -Path $push -Force | Out-Null }
        Set-ItemProperty -Path $push -Name ToastEnabled -Value 0 -Type DWord

        # No screensaver (RetroBat has its own attract mode).
        Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name ScreenSaveActive -Value '0' -Type String

        # Start sign-in programs without the default delay.
        $serialize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'
        if (-not (Test-Path $serialize)) { New-Item -Path $serialize -Force | Out-Null }
        Set-ItemProperty -Path $serialize -Name StartupDelayInMSec -Value 0 -Type DWord

        Set-ItemProperty -Path $marker -Name UserSetupDone -Value 1 -Type DWord
        Write-Log 'First-time user setup done'
    }
    catch {
        Write-Log "First-time user setup failed: $($_.Exception.Message)"
    }
}

# Steam in the background, so PC games start quickly from the menu.
$steam = Join-Path ${env:ProgramFiles(x86)} 'Steam\steam.exe'
if ((Test-Path $steam) -and -not (Get-Process -Name steam -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath $steam -ArgumentList '-silent'
    Write-Log 'Started Steam (silent)'
}

# The frontend.
$frontend = Join-Path $RetroBatRoot 'RetroBat.exe'
if (Test-Path $frontend) {
    Start-Process -FilePath $frontend -WorkingDirectory $RetroBatRoot
    Write-Log 'Started RetroBat'
}
else {
    Write-Log "RetroBat not found at $frontend"
}
