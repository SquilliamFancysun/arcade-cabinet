<#
.SYNOPSIS
    Per-user Windows settings for the arcade cabinet. No elevation needed.

.DESCRIPTION
    Run once, signed in as each Windows account that will run the cabinet.
      - Turns off the Sticky Keys, Filter Keys and Toggle Keys keyboard shortcuts.
        Arcade button boards often send Shift/Ctrl/Alt, and five presses of Shift
        would otherwise open a Windows dialog in the middle of a game.
      - Stops the Xbox Game Bar from opening on a controller's guide button.
      - Disables OneDrive and Edge auto-launch at sign-in (the same switch as
        Task Manager > Startup apps; nothing is uninstalled).

.PARAMETER Undo
    Put every setting this script changes back to the Windows default.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File C:\Arcade\Scripts\Set-UserBaseline.ps1
    powershell -ExecutionPolicy Bypass -File C:\Arcade\Scripts\Set-UserBaseline.ps1 -Undo
#>
[CmdletBinding()]
param([switch]$Undo)

$ErrorActionPreference = 'Stop'
$apply = -not $Undo

# --- Accessibility keyboard shortcuts -------------------------------------

Add-Type -Namespace Arcade -Name Accessibility -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)]
public struct STICKYKEYS { public uint cbSize; public uint dwFlags; }

[StructLayout(LayoutKind.Sequential)]
public struct TOGGLEKEYS { public uint cbSize; public uint dwFlags; }

[StructLayout(LayoutKind.Sequential)]
public struct FILTERKEYS {
    public uint cbSize; public uint dwFlags;
    public uint iWaitMSec; public uint iDelayMSec; public uint iRepeatMSec; public uint iBounceMSec;
}

[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool SpiSticky(uint uiAction, uint uiParam, ref STICKYKEYS pvParam, uint fWinIni);

[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool SpiToggle(uint uiAction, uint uiParam, ref TOGGLEKEYS pvParam, uint fWinIni);

[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool SpiFilter(uint uiAction, uint uiParam, ref FILTERKEYS pvParam, uint fWinIni);
'@

# In all three structures, bit 0x4 is "the keyboard shortcut is active".
function Get-FlagsWithHotkey {
    param([uint32]$Flags, [bool]$HotkeyOn)
    if ($HotkeyOn) { return [uint32]([int64]$Flags -bor 4) }
    return [uint32]([int64]$Flags -band (-bnot [int64]4))
}

$hotkeyOn = -not $apply
$saveAndBroadcast = [uint32]3   # SPIF_UPDATEINIFILE | SPIF_SENDCHANGE

$sticky = New-Object 'Arcade.Accessibility+STICKYKEYS'
$sticky.cbSize = [uint32][Runtime.InteropServices.Marshal]::SizeOf($sticky)
if ([Arcade.Accessibility]::SpiSticky(0x3A, $sticky.cbSize, [ref]$sticky, 0)) {
    $sticky.dwFlags = Get-FlagsWithHotkey -Flags $sticky.dwFlags -HotkeyOn $hotkeyOn
    [void][Arcade.Accessibility]::SpiSticky(0x3B, $sticky.cbSize, [ref]$sticky, $saveAndBroadcast)
}

$filter = New-Object 'Arcade.Accessibility+FILTERKEYS'
$filter.cbSize = [uint32][Runtime.InteropServices.Marshal]::SizeOf($filter)
if ([Arcade.Accessibility]::SpiFilter(0x32, $filter.cbSize, [ref]$filter, 0)) {
    $filter.dwFlags = Get-FlagsWithHotkey -Flags $filter.dwFlags -HotkeyOn $hotkeyOn
    [void][Arcade.Accessibility]::SpiFilter(0x33, $filter.cbSize, [ref]$filter, $saveAndBroadcast)
}

$toggle = New-Object 'Arcade.Accessibility+TOGGLEKEYS'
$toggle.cbSize = [uint32][Runtime.InteropServices.Marshal]::SizeOf($toggle)
if ([Arcade.Accessibility]::SpiToggle(0x34, $toggle.cbSize, [ref]$toggle, 0)) {
    $toggle.dwFlags = Get-FlagsWithHotkey -Flags $toggle.dwFlags -HotkeyOn $hotkeyOn
    [void][Arcade.Accessibility]::SpiToggle(0x35, $toggle.cbSize, [ref]$toggle, $saveAndBroadcast)
}

# The registry is what Windows reads at the next sign-in, so make sure it agrees.
$accessKeys = [ordered]@{
    'HKCU:\Control Panel\Accessibility\StickyKeys'        = 'Sticky Keys'
    'HKCU:\Control Panel\Accessibility\Keyboard Response' = 'Filter Keys'
    'HKCU:\Control Panel\Accessibility\ToggleKeys'        = 'Toggle Keys'
}
foreach ($key in $accessKeys.Keys) {
    $current = [uint32](Get-ItemProperty -Path $key).Flags
    $wanted  = Get-FlagsWithHotkey -Flags $current -HotkeyOn $hotkeyOn
    Set-ItemProperty -Path $key -Name Flags -Value ([string]$wanted) -Type String
    $state = 'off'; if ($hotkeyOn) { $state = 'on' }
    "{0} shortcut: {1} (Flags {2} -> {3})" -f $accessKeys[$key], $state, $current, $wanted
}

# --- Xbox Game Bar on the controller guide button --------------------------

$gameBar = 'HKCU:\Software\Microsoft\GameBar'
if (-not (Test-Path $gameBar)) { New-Item -Path $gameBar -Force | Out-Null }
$nexus = 0; if ($Undo) { $nexus = 1 }
Set-ItemProperty -Path $gameBar -Name UseNexusForGameBarEnabled -Value $nexus -Type DWord
"Game Bar opens on controller guide button: {0}" -f [bool]$nexus

# --- Auto-launch at sign-in --------------------------------------------------

$runKey      = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$approvedKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
if (-not (Test-Path $approvedKey)) { New-Item -Path $approvedKey -Force | Out-Null }

$runNames = @()
if (Test-Path $runKey) { $runNames = @((Get-Item $runKey).Property) }

foreach ($pattern in 'OneDrive', 'MicrosoftEdgeAutoLaunch_*') {
    foreach ($name in ($runNames | Where-Object { $_ -like $pattern })) {
        # 12 bytes: state (2 = enabled, 3 = disabled) then the time it was disabled.
        $bytes = New-Object byte[] 12
        if ($apply) {
            $bytes[0] = 3
            [BitConverter]::GetBytes([DateTime]::UtcNow.ToFileTimeUtc()).CopyTo($bytes, 4)
        } else {
            $bytes[0] = 2
        }
        Set-ItemProperty -Path $approvedKey -Name $name -Value $bytes -Type Binary
        $state = 'disabled'; if ($Undo) { $state = 'enabled' }
        "Startup entry {0}: {1}" -f $name, $state
    }
}

"Done for user {0}." -f $env:USERNAME
