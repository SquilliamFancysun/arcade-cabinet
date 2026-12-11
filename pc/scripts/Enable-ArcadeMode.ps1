<#
.SYNOPSIS
    Turns the PC into an arcade appliance: it signs in by itself and boots
    straight into RetroBat. Must run elevated. Undo with Disable-ArcadeMode.ps1.

.DESCRIPTION
      - Creates (or re-enables) a local, non-administrator account, by default
        "Arcade", with a random password nobody needs to know, and tells
        Windows to sign in to it automatically. The password is kept in the
        Windows LSA store, not in the registry.
      - Registers Start-ArcadeSession.ps1 to run at sign-in; for the arcade
        account it starts Steam in the background and then RetroBat.
      - Display never turns off; Windows Update will not restart the PC
        between 08:00 and 02:00.
      - Skips the first-sign-in animation and privacy questions for the new
        account.
      - Makes C:\Arcade\Scripts read-only for non-administrators.
      - Switches the RetroBat menu to Kiosk mode (settings hidden; use
        -NoKiosk to leave the full menu) and tells RetroBat to hide Windows
        notifications and the taskbar while it runs.

    Your own Windows account is untouched and stays the administrator. To get
    to it while arcade mode is on: quit RetroBat, then Start > Sign out.

    Everything changed here is recorded in C:\Arcade\Scripts\state so that
    Disable-ArcadeMode.ps1 can put it back exactly.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Enable-ArcadeMode.ps1'
#>
[CmdletBinding()]
param(
    [string]$Account      = 'Arcade',
    [string]$RetroBatRoot = 'C:\Arcade\RetroBat',
    [switch]$NoKiosk
)

$ErrorActionPreference = 'Stop'
$scripts = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $scripts 'ArcadeMode.Common.ps1')
Initialize-ArcadeLog 'arcade-mode-enable'

function New-RandomPassword {
    $chars = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!#%+-_=?'.ToCharArray()
    $bytes = New-Object byte[] 28
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $body = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
    # Guarantee every character class regardless of what was drawn.
    return "$body" + 'aA7!'
}

try {
    Assert-Elevated
    if (-not (Test-Path (Join-Path $RetroBatRoot 'RetroBat.exe'))) { throw "RetroBat not found at $RetroBatRoot" }
    if ($Account -eq $env:USERNAME) { throw 'Use a dedicated account for arcade mode, not the one you are signed in with.' }

    Write-Log "Enabling arcade mode for account '$Account'"

    # 1. Record the current state once, so Disable can restore it.
    if (-not (Test-Path $script:ArcadeStateDir)) { New-Item -ItemType Directory -Path $script:ArcadeStateDir | Out-Null }
    if (-not (Test-Path $script:ArcadeState)) {
        $state = [ordered]@{
            SavedAt                   = (Get-Date -Format 's')
            AutoAdminLogon            = Get-RegValue $script:WinlogonKey 'AutoAdminLogon'
            DefaultUserName           = Get-RegValue $script:WinlogonKey 'DefaultUserName'
            DefaultDomainName         = Get-RegValue $script:WinlogonKey 'DefaultDomainName'
            DisplayTimeoutSeconds     = Get-DisplayTimeout $script:HighPerformance
            ActiveHoursStart          = Get-RegValue $script:WuUxKey 'ActiveHoursStart'
            ActiveHoursEnd            = Get-RegValue $script:WuUxKey 'ActiveHoursEnd'
            SmartActiveHoursState     = Get-RegValue $script:WuUxKey 'SmartActiveHoursState'
            DisablePrivacyExperience  = Get-RegValue $script:OobePolicyKey 'DisablePrivacyExperience'
            EnableFirstLogonAnimation = Get-RegValue $script:SystemPolicy 'EnableFirstLogonAnimation'
            InterfaceMode             = Get-RetroBatIniValue $RetroBatRoot 'InterfaceMode'
            DisableWindowsInterface   = Get-RetroBatIniValue $RetroBatRoot 'DisableWindowsInterface'
        }
    }
    else {
        Write-Log 'Arcade mode state file already exists; keeping the originally saved values.'
        $loaded = Get-Content $script:ArcadeState -Raw | ConvertFrom-Json
        $state = [ordered]@{}
        foreach ($p in $loaded.PSObject.Properties) { $state[$p.Name] = $p.Value }
    }

    # 2. The account.
    $password = New-RandomPassword
    $secure   = ConvertTo-SecureString $password -AsPlainText -Force
    $user = Get-LocalUser -Name $Account -ErrorAction SilentlyContinue
    if (-not $user) {
        New-LocalUser -Name $Account -Password $secure -FullName 'Arcade' -Description 'Arcade cabinet auto sign-in account' -PasswordNeverExpires -UserMayNotChangePassword -AccountNeverExpires | Out-Null
        Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $Account
        Write-Log "Created local standard account '$Account'"
    }
    else {
        $admins = @(Get-LocalGroupMember -SID 'S-1-5-32-544' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        if ($admins -contains "$env:COMPUTERNAME\$Account") { throw "Account '$Account' is an administrator; refusing to set up auto sign-in for it." }
        if ($user.PrincipalSource -ne 'Local') { throw "Account '$Account' is not a local account." }
        Set-LocalUser -Name $Account -Password $secure
        Enable-LocalUser -Name $Account
        Write-Log "Re-enabled existing account '$Account' with a fresh password"
    }

    # 3. Automatic sign-in.
    [Arcade.LsaSecret]::Set('DefaultPassword', $password)
    Set-RegValue $script:WinlogonKey 'DefaultPassword' $null
    Set-RegValue $script:WinlogonKey 'AutoLogonCount'  $null
    Set-RegValue $script:WinlogonKey 'DefaultUserName'   $Account
    Set-RegValue $script:WinlogonKey 'DefaultDomainName' $env:COMPUTERNAME
    Set-RegValue $script:WinlogonKey 'AutoAdminLogon'    '1'
    Write-Log 'Automatic sign-in configured'

    # 4. No first-sign-in animation or privacy questions for the new account.
    Set-RegValue $script:OobePolicyKey 'DisablePrivacyExperience'  1 'DWord'
    Set-RegValue $script:SystemPolicy  'EnableFirstLogonAnimation' 0 'DWord'

    # 5. Start the frontend at sign-in (only acts for the arcade account).
    $command = 'powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}" -Account "{1}" -RetroBatRoot "{2}"' -f (Join-Path $scripts 'Start-ArcadeSession.ps1'), $Account, $RetroBatRoot
    Set-RegValue $script:RunKey $script:RunName $command
    Write-Log 'Sign-in launcher registered'

    # 6. Display stays on.
    Set-DisplayTimeout $script:HighPerformance 0
    Write-Log 'Display timeout: never'

    # 7. Windows Update may only restart the PC between 02:00 and 08:00.
    Set-RegValue $script:WuUxKey 'ActiveHoursStart'      8 'DWord'
    Set-RegValue $script:WuUxKey 'ActiveHoursEnd'        2 'DWord'
    Set-RegValue $script:WuUxKey 'SmartActiveHoursState' 2 'DWord'
    Write-Log 'Windows Update active hours: 08:00 to 02:00'

    # 8. Only administrators may change the scripts.
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $out = & icacls $scripts /inheritance:r /grant:r '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-545:(OI)(CI)RX' "*${me}:(OI)(CI)F"
    if ($LASTEXITCODE -ne 0) { throw "icacls failed: $($out -join ' ')" }
    Write-Log 'Scripts folder locked to administrators'

    # 9. RetroBat's own cabinet settings (retrobat.ini).
    #    InterfaceMode 1 = kiosk menu. DisableWindowsInterface 2 = while RetroBat
    #    runs, hide notifications, the taskbar and crash dialogs; RetroBat puts
    #    them back when it exits.
    if (-not $NoKiosk) { Set-RetroBatIniValue $RetroBatRoot 'InterfaceMode' '1' }
    Set-RetroBatIniValue $RetroBatRoot 'DisableWindowsInterface' '2'

    ([pscustomobject]$state) | ConvertTo-Json | Set-Content -Path $script:ArcadeState -Encoding UTF8

    Write-Log 'RESULT: OK - arcade mode is ON. Restart the PC to see it.'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    Write-Log 'Run Disable-ArcadeMode.ps1 to undo anything that was applied before the failure.'
    exit 1
}
