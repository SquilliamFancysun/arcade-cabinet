<#
.SYNOPSIS
    Installs Git for Windows and the GitHub CLI for all users, using winget.
    Must run elevated. Safe to run again; already-installed packages are left
    alone.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Install-GitTools.ps1'
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$logDir = 'C:\Arcade\Logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("git-tools-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

function Install-Package {
    param([string]$Id, [string]$CheckPath)
    if (Test-Path $CheckPath) { Write-Log "$Id already installed ($CheckPath)"; return }
    $common = @('install', '--id', $Id, '--exact', '--source', 'winget', '--silent', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')
    Write-Log "Installing $Id (all users)"
    $out = & winget @common --scope machine
    $code = $LASTEXITCODE
    if ($code -ne 0 -and -not (Test-Path $CheckPath)) {
        Write-Log "winget exit code $code with machine scope; retrying without a scope"
        $out = & winget @common
        $code = $LASTEXITCODE
    }
    foreach ($l in ($out | Where-Object { $_ -and $_.Trim().Length -gt 3 -and $_ -notmatch '^[\s\-\\|/]+$' } | Select-Object -Last 6)) { Write-Log "   $($l.Trim())" }
    if (-not (Test-Path $CheckPath)) { throw "$Id did not install (winget exit code $code)" }
    Write-Log "$Id installed"
}

try {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'This script must run elevated (Run as administrator).' }

    Install-Package -Id 'Git.Git'    -CheckPath 'C:\Program Files\Git\cmd\git.exe'
    Install-Package -Id 'GitHub.cli' -CheckPath 'C:\Program Files\GitHub CLI\gh.exe'

    Write-Log ("git: {0}" -f (& 'C:\Program Files\Git\cmd\git.exe' --version))
    Write-Log ("gh:  {0}" -f ((& 'C:\Program Files\GitHub CLI\gh.exe' --version) | Select-Object -First 1))
    Write-Log 'RESULT: OK'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    exit 1
}
