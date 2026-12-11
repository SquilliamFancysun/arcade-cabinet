<#
.SYNOPSIS
    Creates a local administrator account for maintaining the cabinet PC.
    Must run elevated, in its own console window, because it asks you to type
    the new account's password.

.DESCRIPTION
    The password is typed twice at a hidden prompt, used once to create the
    account, and never written to disk, the log or the screen.

    The account is added to the Administrators and Users groups and its
    password is set never to expire. No other account is changed.

    Safe to run again: an existing account with this name is left as it is,
    apart from making sure it is an administrator if this script created it.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\New-LocalAdmin.ps1 -Name ArcadeAdmin'
#>
[CmdletBinding()]
param(
    [string]$Name        = 'ArcadeAdmin',
    [string]$FullName    = 'Arcade Admin',
    [int]$MinimumLength  = 8
)

$ErrorActionPreference = 'Stop'
$description = 'Arcade cabinet local administrator'
$logDir = 'C:\Arcade\Logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("local-admin-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

function ConvertTo-PlainText {
    param([Security.SecureString]$Secure)
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}

$exitCode = 1
try {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'This script must run elevated (Run as administrator).' }

    $existing = Get-LocalUser -Name $Name -ErrorAction SilentlyContinue
    if ($existing) {
        if ($existing.Description -ne $description) { throw "An account named '$Name' already exists and was not created by this script. Nothing was changed." }
        Write-Log "Account '$Name' already exists; leaving its password alone."
    }
    else {
        Write-Host ''
        Write-Host "Creating the local administrator account '$Name'." -ForegroundColor Cyan
        Write-Host "Choose a password of at least $MinimumLength characters. Nothing shows while you type."
        Write-Host 'Keep it somewhere safe: a local account has no online password reset.'
        Write-Host ''

        $password = $null
        for ($attempt = 1; $attempt -le 5 -and $null -eq $password; $attempt++) {
            $first  = Read-Host -AsSecureString "Password for $Name"
            $second = Read-Host -AsSecureString 'Type it again'
            $a = ConvertTo-PlainText $first
            $b = ConvertTo-PlainText $second
            if ($a.Length -lt $MinimumLength) { Write-Host "That is shorter than $MinimumLength characters. Try again." -ForegroundColor Yellow }
            elseif ($a -cne $b)               { Write-Host 'The two entries do not match. Try again.' -ForegroundColor Yellow }
            else                              { $password = $first }
            $a = $null; $b = $null
        }
        if ($null -eq $password) { throw 'No password was set after 5 attempts. No account was created.' }

        New-LocalUser -Name $Name -Password $password -FullName $FullName -Description $description -PasswordNeverExpires -AccountNeverExpires | Out-Null
        Write-Log "Created local account '$Name'"
    }

    foreach ($sid in 'S-1-5-32-544', 'S-1-5-32-545') {
        $members = @(Get-LocalGroupMember -SID $sid -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        if ($members -notcontains "$env:COMPUTERNAME\$Name") { Add-LocalGroupMember -SID $sid -Member $Name }
    }
    Write-Log "'$Name' is a member of Administrators and Users"

    $check = Get-LocalUser -Name $Name
    Write-Log ("Enabled: {0}; password expires: {1}" -f $check.Enabled, $(if ($check.PasswordExpires) { $check.PasswordExpires } else { 'never' }))
    Write-Log 'RESULT: OK'
    $exitCode = 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
}

Write-Host ''
[void](Read-Host 'Press Enter to close this window')
exit $exitCode
