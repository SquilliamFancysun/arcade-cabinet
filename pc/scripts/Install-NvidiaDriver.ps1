<#
.SYNOPSIS
    Clean, driver-only install of an NVIDIA driver package. Must run elevated.

.DESCRIPTION
    Takes the newest package in C:\Arcade\Installers\nvidia (or -Package), checks
    that it is signed by NVIDIA, unpacks only the parts a cabinet needs (display
    driver, HDMI/DisplayPort audio, PhysX) and installs them silently with the
    "clean install" option. The NVIDIA App, overlay and telemetry are left out.

    Needs 7-Zip to unpack the package; installs it with winget if it is missing.
    The screen goes black for a few seconds during the install. That is normal.

.EXAMPLE
    Start-Process powershell -Verb RunAs -ArgumentList '-ExecutionPolicy Bypass -File C:\Arcade\Scripts\Install-NvidiaDriver.ps1'
#>
[CmdletBinding()]
param(
    [string]$Package,
    [string]$SevenZip = 'C:\Program Files\7-Zip\7z.exe'
)

$ErrorActionPreference = 'Stop'

$logDir = 'C:\Arcade\Logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }
$log = Join-Path $logDir ("nvidia-driver-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

function Get-DisplayDriverVersion {
    (Get-CimInstance Win32_VideoController | Where-Object Name -like '*NVIDIA*' | Select-Object -First 1).DriverVersion
}

try {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'This script must run elevated (Run as administrator).'
    }

    if (-not $Package) {
        $newest = Get-ChildItem 'C:\Arcade\Installers\nvidia\*.exe' | Sort-Object Name | Select-Object -Last 1
        if (-not $newest) { throw 'No driver package found in C:\Arcade\Installers\nvidia.' }
        $Package = $newest.FullName
    }
    Write-Log "Package: $Package"
    Write-Log ("Driver before: {0}" -f (Get-DisplayDriverVersion))

    $sig = Get-AuthenticodeSignature -FilePath $Package
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'O=NVIDIA Corporation') {
        throw "Package signature check failed (status: $($sig.Status))."
    }
    Write-Log 'Signature: valid, signed by NVIDIA Corporation'

    if (-not (Test-Path $SevenZip)) {
        Write-Log '7-Zip not found; installing it with winget'
        $winget = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'
        if (-not (Test-Path $winget)) { throw 'winget is not available to install 7-Zip.' }
        $out = & $winget install --id 7zip.7zip --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
        foreach ($o in $out) { if ("$o".Trim().Length -gt 3) { Write-Log ("    {0}" -f $o) } }
        if (-not (Test-Path $SevenZip)) { throw "7-Zip install did not produce $SevenZip (winget exit $LASTEXITCODE)." }
    }

    $name    = [IO.Path]::GetFileNameWithoutExtension($Package)
    $extract = Join-Path (Split-Path $Package -Parent) "extracted-$name"
    if (Test-Path $extract) { Remove-Item -Path $extract -Recurse -Force }

    Write-Log "Unpacking the driver-only components to $extract"
    $keep = 'Display.Driver', 'HDAudio', 'NVI2', 'PhysX', 'EULA.txt', 'ListDevices.txt', 'setup.cfg', 'setup.exe'
    $out = & $SevenZip x $Package "-o$extract" $keep -y -bso0 -bsp0
    if ($LASTEXITCODE -ne 0) { throw "7-Zip exited with code $LASTEXITCODE" }
    foreach ($required in 'setup.exe', 'setup.cfg', 'Display.Driver', 'NVI2') {
        if (-not (Test-Path (Join-Path $extract $required))) { throw "Expected '$required' in the package but it was not unpacked." }
    }

    # The installer refuses to start if setup.cfg lists files that were not unpacked.
    $cfg = Join-Path $extract 'setup.cfg'
    (Get-Content $cfg) |
        Where-Object { $_ -notmatch 'name="\$\{\{(EulaHtmlFile|FunctionalConsentFile|PrivacyPolicyFile)\}\}' } |
        Set-Content -Path $cfg -Encoding UTF8 -Force

    Write-Log 'Installing (silent, clean install, no reboot). The screen may go black briefly.'
    $setup = Start-Process -FilePath (Join-Path $extract 'setup.exe') -ArgumentList '-passive -noreboot -noeula -nofinish -s -clean' -Wait -PassThru
    Write-Log "Installer exit code: $($setup.ExitCode)"
    if ($setup.ExitCode -notin 0, 1) { throw "NVIDIA installer failed with exit code $($setup.ExitCode)." }
    if ($setup.ExitCode -eq 1) { Write-Log 'The installer asks for a reboot to finish.' }

    Start-Sleep -Seconds 5
    Write-Log ("Driver after: {0}" -f (Get-DisplayDriverVersion))

    Remove-Item -Path $extract -Recurse -Force -ErrorAction SilentlyContinue
    Write-Log 'RESULT: OK'
    exit 0
}
catch {
    Write-Log ("RESULT: FAILED - {0}" -f $_.Exception.Message)
    exit 1
}
