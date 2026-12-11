<#
.SYNOPSIS
    Machine-wide Windows settings for the arcade cabinet. Must run elevated.

.DESCRIPTION
    Run once per Windows install.
      - Turns on System Protection for the system drive and creates a restore
        point before changing anything.
      - High performance power plan; the PC never sleeps on its own.
      - USB selective suspend off, so controllers and the control panel never
        drop out.
      - Hibernation off. This also disables Fast Startup, so every boot is a
        clean one, and removes the multi-gigabyte hibernation file.
      - Disables the Logitech Download Assistant startup entry (the same switch
        as Task Manager > Startup apps; nothing is uninstalled).

    Everything is written to a log in C:\Arcade\Logs.

.PARAMETER Undo
    Back to the Windows defaults: Balanced plan, hibernation on, USB selective
    suspend on, startup entry enabled. The restore point is kept.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Set-MachineBaseline.ps1'
#>
[CmdletBinding()]
param([switch]$Undo)

$ErrorActionPreference = 'Stop'

$logDir = 'C:\Arcade\Logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$mode = 'apply'; if ($Undo) { $mode = 'undo' }
$log  = Join-Path $logDir ("machine-baseline-{0}-{1}.log" -f $mode, (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

# Runs a native command, logs what it printed, and stops the script if it failed.
function Invoke-Logged {
    param([string]$Exe, [string[]]$Arguments)
    Write-Log ("> {0} {1}" -f $Exe, ($Arguments -join ' '))
    $output = & $Exe @Arguments
    foreach ($o in $output) { if ("$o".Trim()) { Write-Log ("    {0}" -f $o) } }
    if ($LASTEXITCODE -ne 0) { throw "$Exe exited with code $LASTEXITCODE" }
}

$highPerformance = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
$balanced        = '381b4222-f694-41f0-9685-ff5bb260df2e'
$subUsb          = '2a737441-1930-4402-8d77-b2bebba308a3'
$usbSuspend      = '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'
$subSleep        = '238c9fa8-0aad-41ed-83f4-97be242c8f20'
$sleepAfter      = '29f6c1db-86da-48c5-9fdb-f2b67b1f44da'
$hibernateAfter  = '9d7815a6-7ee4-497e-8888-515a05f02364'

$runKey      = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
$approvedKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
$startupName = 'Logitech Download Assistant'

function Set-MachineStartupEntry {
    param([string]$Name, [bool]$Enabled)
    if (-not (Get-ItemProperty -Path $runKey -Name $Name -ErrorAction SilentlyContinue)) {
        Write-Log "Startup entry '$Name' is not present; nothing to do."
        return
    }
    if (-not (Test-Path $approvedKey)) { New-Item -Path $approvedKey -Force | Out-Null }
    # 12 bytes: state (2 = enabled, 3 = disabled) then the time it was disabled.
    $bytes = New-Object byte[] 12
    if ($Enabled) {
        $bytes[0] = 2
    } else {
        $bytes[0] = 3
        [BitConverter]::GetBytes([DateTime]::UtcNow.ToFileTimeUtc()).CopyTo($bytes, 4)
    }
    Set-ItemProperty -Path $approvedKey -Name $Name -Value $bytes -Type Binary
    $state = 'disabled'; if ($Enabled) { $state = 'enabled' }
    Write-Log "Startup entry '$Name': $state"
}

try {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'This script must run elevated (Run as administrator).'
    }

    Write-Log "Machine baseline: $mode"
    Write-Log ("Active plan before: {0}" -f ((& powercfg /getactivescheme) -join ' '))

    if ($Undo) {
        Invoke-Logged powercfg @('/setacvalueindex', $highPerformance, $subUsb, $usbSuspend, '1')
        Invoke-Logged powercfg @('/setactive', $balanced)
        Invoke-Logged powercfg @('/hibernate', 'on')
        Set-MachineStartupEntry -Name $startupName -Enabled $true
    }
    else {
        # 1. Safety net first. If this fails, nothing else is changed.
        $drive = "$env:SystemDrive\"
        Write-Log "Enabling System Protection on $drive"
        Enable-ComputerRestore -Drive $drive
        Invoke-Logged vssadmin @('Resize', 'ShadowStorage', "/For=$env:SystemDrive", "/On=$env:SystemDrive", '/MaxSize=10GB')

        $existing = @(Get-ComputerRestorePoint -ErrorAction SilentlyContinue)
        $lastSeqBefore = 0
        foreach ($p in $existing) {
            Write-Log ("Existing restore point #{0}: {1}" -f $p.SequenceNumber, $p.Description)
            if ($p.SequenceNumber -gt $lastSeqBefore) { $lastSeqBefore = $p.SequenceNumber }
        }

        # Windows makes at most one restore point per 24 hours unless this value
        # says otherwise. Lift the limit for this one call, then put it back.
        $srKey    = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
        $freqName = 'SystemRestorePointCreationFrequency'
        $oldFreq  = (Get-ItemProperty -Path $srKey -Name $freqName -ErrorAction SilentlyContinue).$freqName
        Set-ItemProperty -Path $srKey -Name $freqName -Value 0 -Type DWord
        try {
            Write-Log 'Creating restore point'
            $warnings = @()
            Checkpoint-Computer -Description 'Arcade setup - before baseline' -RestorePointType MODIFY_SETTINGS -WarningAction SilentlyContinue -WarningVariable warnings
            foreach ($w in $warnings) { Write-Log ("    warning: {0}" -f $w) }
        }
        finally {
            if ($null -eq $oldFreq) { Remove-ItemProperty -Path $srKey -Name $freqName -ErrorAction SilentlyContinue }
            else { Set-ItemProperty -Path $srKey -Name $freqName -Value $oldFreq -Type DWord }
        }

        $newest = @(Get-ComputerRestorePoint -ErrorAction SilentlyContinue) | Sort-Object SequenceNumber | Select-Object -Last 1
        if (-not $newest -or $newest.SequenceNumber -le $lastSeqBefore) {
            throw 'No new restore point was created. Stopping before changing any setting.'
        }
        Write-Log ("New restore point #{0}: {1}" -f $newest.SequenceNumber, $newest.Description)

        # 2. Power.
        Invoke-Logged powercfg @('/setacvalueindex', $highPerformance, $subSleep, $sleepAfter, '0')
        Invoke-Logged powercfg @('/setacvalueindex', $highPerformance, $subSleep, $hibernateAfter, '0')
        Invoke-Logged powercfg @('/setacvalueindex', $highPerformance, $subUsb, $usbSuspend, '0')
        Invoke-Logged powercfg @('/setactive', $highPerformance)
        Invoke-Logged powercfg @('/hibernate', 'off')

        # 3. Startup clutter.
        Set-MachineStartupEntry -Name $startupName -Enabled $false
    }

    Write-Log ("Active plan after: {0}" -f ((& powercfg /getactivescheme) -join ' '))
    Write-Log 'RESULT: OK'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    exit 1
}
