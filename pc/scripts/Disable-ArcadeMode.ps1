<#
.SYNOPSIS
    Turns arcade mode off and puts back what Enable-ArcadeMode.ps1 changed.
    Must run elevated.

.DESCRIPTION
    Automatic sign-in off, sign-in launcher removed, display timeout, Windows
    Update active hours and first-sign-in policies restored to the values
    recorded when arcade mode was enabled, scripts folder permissions reset,
    RetroBat's kiosk and hide-Windows settings back to what they were.

    The arcade account is disabled (hidden from the sign-in screen) but kept,
    so its Steam sign-in and settings survive the next enable. Use
    -RemoveAccount to delete it; its profile folder under C:\Users is left
    for you to delete by hand.

    Safe to run when arcade mode is already off.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Disable-ArcadeMode.ps1'
#>
[CmdletBinding()]
param(
    [string]$Account      = 'Arcade',
    [string]$RetroBatRoot = 'C:\Arcade\RetroBat',
    [switch]$RemoveAccount
)

$ErrorActionPreference = 'Stop'
$scripts = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $scripts 'ArcadeMode.Common.ps1')
Initialize-ArcadeLog 'arcade-mode-disable'

try {
    Assert-Elevated
    Write-Log "Disabling arcade mode (account '$Account')"

    $state = $null
    if (Test-Path $script:ArcadeState) {
        $state = Get-Content $script:ArcadeState -Raw | ConvertFrom-Json
        Write-Log "Restoring values saved at $($state.SavedAt)"
    }
    else {
        Write-Log 'No saved state found; using Windows defaults.'
        $state = [pscustomobject]@{
            AutoAdminLogon = '0'; DefaultUserName = $null; DefaultDomainName = $null
            DisplayTimeoutSeconds = 900
            ActiveHoursStart = $null; ActiveHoursEnd = $null; SmartActiveHoursState = $null
            DisablePrivacyExperience = $null; EnableFirstLogonAnimation = $null
            InterfaceMode = '0'; DisableWindowsInterface = '0'
        }
    }

    # Automatic sign-in off; forget the stored password.
    $autoLogon = $state.AutoAdminLogon
    if ($null -eq $autoLogon -or $autoLogon -eq '1') { $autoLogon = '0' }
    Set-RegValue $script:WinlogonKey 'AutoAdminLogon'    $autoLogon
    Set-RegValue $script:WinlogonKey 'DefaultUserName'   $state.DefaultUserName
    Set-RegValue $script:WinlogonKey 'DefaultDomainName' $state.DefaultDomainName
    Set-RegValue $script:WinlogonKey 'DefaultPassword'   $null
    [Arcade.LsaSecret]::Set('DefaultPassword', $null)
    Write-Log 'Automatic sign-in off'

    # Sign-in launcher.
    Set-RegValue $script:RunKey $script:RunName $null
    Write-Log 'Sign-in launcher removed'

    # First-sign-in policies.
    Set-RegValue $script:OobePolicyKey 'DisablePrivacyExperience'  $state.DisablePrivacyExperience  'DWord'
    Set-RegValue $script:SystemPolicy  'EnableFirstLogonAnimation' $state.EnableFirstLogonAnimation 'DWord'

    # Display timeout.
    $timeout = 900
    if ($null -ne $state.DisplayTimeoutSeconds) { $timeout = [int]$state.DisplayTimeoutSeconds }
    Set-DisplayTimeout $script:HighPerformance $timeout
    Write-Log "Display timeout: $timeout seconds"

    # Windows Update active hours.
    Set-RegValue $script:WuUxKey 'ActiveHoursStart'      $state.ActiveHoursStart      'DWord'
    Set-RegValue $script:WuUxKey 'ActiveHoursEnd'        $state.ActiveHoursEnd        'DWord'
    Set-RegValue $script:WuUxKey 'SmartActiveHoursState' $state.SmartActiveHoursState 'DWord'
    Write-Log 'Windows Update active hours restored'

    # Scripts folder back to inherited permissions.
    $out = & icacls $scripts /reset /T /Q
    if ($LASTEXITCODE -ne 0) { Write-Log "icacls reset reported: $($out -join ' ')" }
    else { Write-Log 'Scripts folder permissions reset' }

    # RetroBat's own cabinet settings (retrobat.ini).
    $interfaceMode = '0'
    if ($state.InterfaceMode) { $interfaceMode = [string]$state.InterfaceMode }
    $windowsInterface = '0'
    if ($state.DisableWindowsInterface) { $windowsInterface = [string]$state.DisableWindowsInterface }
    Set-RetroBatIniValue $RetroBatRoot 'InterfaceMode' $interfaceMode
    Set-RetroBatIniValue $RetroBatRoot 'DisableWindowsInterface' $windowsInterface

    # The account.
    $user = Get-LocalUser -Name $Account -ErrorAction SilentlyContinue
    if ($user) {
        if ($RemoveAccount) {
            if ($user.Description -ne 'Arcade cabinet auto sign-in account') {
                Write-Log "Account '$Account' was not created by Enable-ArcadeMode; disabling it instead of removing it."
                Disable-LocalUser -Name $Account
            }
            else {
                Remove-LocalUser -Name $Account
                Write-Log "Removed account '$Account' (its folder under C:\Users is left in place)"
            }
        }
        else {
            Disable-LocalUser -Name $Account
            Write-Log "Account '$Account' disabled (kept for next time)"
        }
    }

    if (Test-Path $script:ArcadeState) { Remove-Item $script:ArcadeState -Force }

    Write-Log 'RESULT: OK - arcade mode is OFF.'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    exit 1
}
