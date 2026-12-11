<#
.SYNOPSIS
    Launches one game the same way the RetroBat menu does, lets it run for a
    few seconds, reports what happened, optionally takes a screenshot, and
    closes it again. No elevation needed.

.DESCRIPTION
    Uses RetroBat's own emulatorLauncher.exe, so the emulator, core and all
    per-system settings are resolved exactly as they are from the menu.

    The screenshot is only taken when the window in front belongs to the
    emulator that was started, so it never captures an unrelated window.

.EXAMPLE
    .\Test-GameLaunch.ps1 -System mame -Emulator mame64 -Rom C:\Arcade\RetroBat\roms\mame\robby.zip
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$System,
    [Parameter(Mandatory = $true)][string]$Emulator,
    [string]$Core = '',
    [Parameter(Mandatory = $true)][string]$Rom,
    [int]$Seconds = 20,
    [string]$Screenshot = '',
    [string]$RetroBatRoot = 'C:\Arcade\RetroBat'
)

$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;

namespace ArcadeTest
{
    public static class Win
    {
        [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);
        [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);

        [StructLayout(LayoutKind.Sequential)]
        public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }

        public static string Title(IntPtr hWnd)
        {
            StringBuilder sb = new StringBuilder(512);
            GetWindowText(hWnd, sb, sb.Capacity);
            return sb.ToString();
        }
    }
}
'@
[void][ArcadeTest.Win]::SetProcessDPIAware()

$launcher = Join-Path $RetroBatRoot 'emulationstation\emulatorLauncher.exe'
$log      = Join-Path $RetroBatRoot 'emulationstation\emulatorLauncher.log'
if (-not (Test-Path $launcher)) { throw "emulatorLauncher.exe not found under $RetroBatRoot" }
if (-not (Test-Path -LiteralPath $Rom)) { throw "Game file not found: $Rom" }

$logStart = 0
if (Test-Path $log) { $logStart = (Get-Item $log).Length }

$arguments = '-system {0} -emulator {1}' -f $System, $Emulator
if ($Core) { $arguments += ' -core {0}' -f $Core }
$arguments += ' -rom "{0}"' -f $Rom

Write-Host "LAUNCH  emulatorLauncher.exe $arguments"
$proc = Start-Process -FilePath $launcher -ArgumentList $arguments -WorkingDirectory (Split-Path $launcher) -PassThru

# Follow every process the launcher starts (the emulator itself).
$family = @{}
$family[[int]$proc.Id] = 'emulatorLauncher'
$launcherExitedAt = $null
for ($i = 1; $i -le $Seconds; $i++) {
    Start-Sleep -Seconds 1
    foreach ($p in Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId, Name) {
        if ($family.ContainsKey([int]$p.ParentProcessId) -and -not $family.ContainsKey([int]$p.ProcessId)) {
            $family[[int]$p.ProcessId] = $p.Name
        }
    }
    if ($proc.HasExited -and $null -eq $launcherExitedAt) { $launcherExitedAt = $i }
    $alive = @($family.Keys | Where-Object { $_ -ne $proc.Id -and (Get-Process -Id $_ -ErrorAction SilentlyContinue) })
    if ($proc.HasExited -and $alive.Count -eq 0) { break }
}

$children = @($family.Keys | Where-Object { $_ -ne $proc.Id })
$running  = @()
foreach ($id in $children) {
    $p = Get-Process -Id $id -ErrorAction SilentlyContinue
    if ($p -and $p.ProcessName -ne 'conhost') { $running += $p }
}

if ($null -ne $launcherExitedAt) { Write-Host "LAUNCHER exited after about $launcherExitedAt s (exit code $($proc.ExitCode))" }
else { Write-Host "LAUNCHER still running after $Seconds s (normal while a game is open)" }

foreach ($p in $running) {
    Write-Host ("RUNNING {0} (pid {1}), window title: '{2}', memory {3:N0} MB" -f $p.ProcessName, $p.Id, $p.MainWindowTitle, ($p.WorkingSet64 / 1MB))
}
if ($running.Count -eq 0) { Write-Host 'RUNNING nothing: no emulator process is alive.' }

$fg = [ArcadeTest.Win]::GetForegroundWindow()
$fgPid = 0
[void][ArcadeTest.Win]::GetWindowThreadProcessId($fg, [ref]$fgPid)
$fgIsOurs = $family.ContainsKey([int]$fgPid)
$rect = New-Object ArcadeTest.Win+RECT
[void][ArcadeTest.Win]::GetWindowRect($fg, [ref]$rect)
Write-Host ("FRONT   window '{0}' (pid {1}, {2}x{3}); belongs to the launched game: {4}" -f [ArcadeTest.Win]::Title($fg), $fgPid, ($rect.Right - $rect.Left), ($rect.Bottom - $rect.Top), $fgIsOurs)

if ($Screenshot) {
    if ($fgIsOurs) {
        Add-Type -AssemblyName System.Drawing
        Add-Type -AssemblyName System.Windows.Forms
        $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        $full = New-Object System.Drawing.Bitmap($bounds.Width, $bounds.Height)
        $g = [System.Drawing.Graphics]::FromImage($full)
        $g.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
        $g.Dispose()
        $width  = [Math]::Min(1280, $bounds.Width)
        $height = [int]($bounds.Height * $width / $bounds.Width)
        $small  = New-Object System.Drawing.Bitmap($full, $width, $height)
        $small.Save($Screenshot, [System.Drawing.Imaging.ImageFormat]::Png)
        $small.Dispose(); $full.Dispose()
        Write-Host "SHOT    saved $Screenshot (screen is $($bounds.Width)x$($bounds.Height))"
    }
    else {
        Write-Host 'SHOT    skipped: the window in front is not the launched game.'
    }
}

# Close the game the polite way first, then make sure nothing is left behind.
foreach ($p in $running) { try { [void]$p.CloseMainWindow() } catch { } }
$deadline = (Get-Date).AddSeconds(10)
while ((Get-Date) -lt $deadline) {
    $left = @($running | Where-Object { -not $_.HasExited })
    if ($left.Count -eq 0) { break }
    Start-Sleep -Milliseconds 500
}
foreach ($p in $running) {
    if (-not $p.HasExited) { Write-Host "CLOSE   $($p.ProcessName) did not close by itself; ending it."; try { $p.Kill() } catch { } }
}
if (-not $proc.WaitForExit(20000)) { Write-Host 'CLOSE   launcher still running; ending it.'; try { $proc.Kill() } catch { } }
else { Write-Host "CLOSE   launcher finished (exit code $($proc.ExitCode))" }

if (Test-Path $log) {
    $stream = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite')
    try {
        if ($stream.Length -lt $logStart) { $logStart = 0 }
        [void]$stream.Seek($logStart, 'Begin')
        $reader = New-Object IO.StreamReader($stream)
        $text = $reader.ReadToEnd()
    }
    finally { $stream.Dispose() }
    Write-Host '--- launcher log for this run'
    Write-Host $text
}
