<#
.SYNOPSIS
    Runs every admin-level setup step in order, behind a single UAC prompt.

.DESCRIPTION
      1. Set-MachineBaseline.ps1   restore point, power plan, hibernation off
      2. Install-NvidiaDriver.ps1  clean driver-only GPU driver install
      3. Install-WindowsUpdates.ps1  all pending updates incl. chipset drivers

    If step 1 fails (no restore point), the later steps do not run.
    Each step writes its own log; this script writes
    C:\Arcade\Logs\elevated-setup-summary.txt when everything has finished.
    Nothing here reboots the PC.

.PARAMETER Skip
    Step names to leave out: Baseline, Nvidia, WindowsUpdate.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Run-ElevatedSetup.ps1'
#>
[CmdletBinding()]
param([string[]]$Skip = @())

$ErrorActionPreference = 'Stop'
$scripts = Split-Path -Parent $MyInvocation.MyCommand.Path
$summary = 'C:\Arcade\Logs\elevated-setup-summary.txt'
if (-not (Test-Path 'C:\Arcade\Logs')) { New-Item -ItemType Directory -Path 'C:\Arcade\Logs' | Out-Null }
if (Test-Path $summary) { Remove-Item $summary -Force }

$steps = @(
    @{ Name = 'Baseline';      File = 'Set-MachineBaseline.ps1';    Required = $true  }
    @{ Name = 'Nvidia';        File = 'Install-NvidiaDriver.ps1';   Required = $false }
    @{ Name = 'WindowsUpdate'; File = 'Install-WindowsUpdates.ps1'; Required = $false }
)

$lines = @("Started  {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
$stop  = $false

foreach ($step in $steps) {
    if ($Skip -contains $step.Name) { $lines += "{0,-14} skipped (by request)" -f $step.Name; continue }
    if ($stop)                      { $lines += "{0,-14} not run (an earlier required step failed)" -f $step.Name; continue }

    Write-Host ''
    Write-Host ("===== {0} =====" -f $step.Name) -ForegroundColor Cyan
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $scripts $step.File)
    $code = $LASTEXITCODE

    if ($code -eq 0) { $lines += "{0,-14} OK" -f $step.Name }
    else {
        $lines += "{0,-14} FAILED (exit {1})" -f $step.Name, $code
        if ($step.Required) { $stop = $true }
    }
}

$lines += "Finished {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
Set-Content -Path $summary -Value $lines -Encoding UTF8

Write-Host ''
Write-Host '===== Summary =====' -ForegroundColor Cyan
$lines | ForEach-Object { Write-Host $_ }
Write-Host ''
Write-Host 'This window closes in 60 seconds.'
Start-Sleep -Seconds 60
