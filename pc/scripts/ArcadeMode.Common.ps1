<#
    Shared helpers for Enable-ArcadeMode.ps1 and Disable-ArcadeMode.ps1.
    Dot-sourced by those two scripts; not meant to be run on its own.
#>

$script:ArcadeLogDir   = 'C:\Arcade\Logs'
$script:ArcadeStateDir = 'C:\Arcade\Scripts\state'
$script:ArcadeState    = Join-Path $script:ArcadeStateDir 'arcade-mode-state.json'

$script:WinlogonKey    = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$script:RunKey         = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
$script:RunName        = 'ArcadeSession'
$script:WuUxKey        = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
$script:OobePolicyKey  = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE'
$script:SystemPolicy   = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'

$script:HighPerformance = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
$script:SubVideo        = '7516b95f-f776-4464-8c53-06167f40cc99'
$script:DisplayOffAfter = '3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e'

function Initialize-ArcadeLog {
    param([string]$Name)
    if (-not (Test-Path $script:ArcadeLogDir)) { New-Item -ItemType Directory -Path $script:ArcadeLogDir | Out-Null }
    $script:ArcadeLog = Join-Path $script:ArcadeLogDir ("{0}-{1}.log" -f $Name, (Get-Date -Format 'yyyyMMdd-HHmmss'))
}

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message
    Add-Content -Path $script:ArcadeLog -Value $line -Encoding UTF8
    Write-Host $line
}

function Assert-Elevated {
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'This script must run elevated (Run as administrator).'
    }
}

# Reads a registry value; returns $null when the key or value is missing.
function Get-RegValue {
    param([string]$Path, [string]$Name)
    if (-not (Test-Path $Path)) { return $null }
    $item = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $item) { return $null }
    return $item.$Name
}

# Writes a registry value, or removes it when $Value is $null.
function Set-RegValue {
    param([string]$Path, [string]$Name, $Value, [string]$Type = 'String')
    if ($null -eq $Value) {
        if (Test-Path $Path) { Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue }
        return
    }
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type $Type
}

# Current "turn off the display after" value (seconds, on AC) of a power plan.
function Get-DisplayTimeout {
    param([string]$Scheme)
    $out = & powercfg /query $Scheme $script:SubVideo $script:DisplayOffAfter
    foreach ($line in $out) {
        if ($line -match 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)') { return [Convert]::ToInt32($Matches[1], 16) }
    }
    return 900
}

function Set-DisplayTimeout {
    param([string]$Scheme, [int]$Seconds)
    & powercfg /setacvalueindex $Scheme $script:SubVideo $script:DisplayOffAfter $Seconds | Out-Null
    & powercfg /setactive $Scheme | Out-Null
}

# Reads one "Key=value" setting from RetroBat's retrobat.ini ($null if absent).
function Get-RetroBatIniValue {
    param([string]$RetroBatRoot, [string]$Key)
    $ini = Join-Path $RetroBatRoot 'retrobat.ini'
    if (-not (Test-Path $ini)) { return $null }
    foreach ($line in [IO.File]::ReadAllLines($ini, [Text.Encoding]::Default)) {
        if ($line -match ('^\s*' + [regex]::Escape($Key) + '\s*=(.*)$')) { return $Matches[1].Trim() }
    }
    return $null
}

# Changes one "Key=value" setting in retrobat.ini, leaving the rest of the file
# (comments, line endings, encoding) exactly as it was.
function Set-RetroBatIniValue {
    param([string]$RetroBatRoot, [string]$Key, [string]$Value)
    $ini = Join-Path $RetroBatRoot 'retrobat.ini'
    if (-not (Test-Path $ini)) {
        Write-Log "retrobat.ini not found (start RetroBat once to create it); $Key unchanged."
        return
    }
    $bytes  = [IO.File]::ReadAllBytes($ini)
    $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $enc    = [Text.Encoding]::Default
    if ($hasBom) { $enc = New-Object System.Text.UTF8Encoding($true) }
    $text    = [IO.File]::ReadAllText($ini, $enc)
    $pattern = '(?m)^(\s*' + [regex]::Escape($Key) + '\s*=)[^\r\n]*'
    if ($text -notmatch $pattern) {
        Write-Log "Setting $Key not found in retrobat.ini; unchanged."
        return
    }
    $updated = [regex]::Replace($text, $pattern, ('${1}' + $Value))
    [IO.File]::WriteAllText($ini, $updated, $enc)
    Write-Log "retrobat.ini: $Key=$Value"
}

# Stores or deletes a secret in the Windows LSA store, which only SYSTEM and
# administrators can read. This is where Windows itself keeps an auto sign-in
# password, so it never sits in the registry as plain text.
Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

namespace Arcade
{
    public static class LsaSecret
    {
        [StructLayout(LayoutKind.Sequential)]
        private struct LSA_UNICODE_STRING { public ushort Length; public ushort MaximumLength; public IntPtr Buffer; }

        [StructLayout(LayoutKind.Sequential)]
        private struct LSA_OBJECT_ATTRIBUTES
        {
            public int Length; public IntPtr RootDirectory; public IntPtr ObjectName;
            public uint Attributes; public IntPtr SecurityDescriptor; public IntPtr SecurityQualityOfService;
        }

        [DllImport("advapi32.dll")]
        private static extern uint LsaOpenPolicy(IntPtr systemName, ref LSA_OBJECT_ATTRIBUTES attributes, uint access, out IntPtr handle);

        [DllImport("advapi32.dll")]
        private static extern uint LsaStorePrivateData(IntPtr handle, ref LSA_UNICODE_STRING keyName, IntPtr privateData);

        [DllImport("advapi32.dll")]
        private static extern uint LsaClose(IntPtr handle);

        [DllImport("advapi32.dll")]
        private static extern int LsaNtStatusToWinError(uint status);

        private const uint POLICY_CREATE_SECRET = 0x00000020;

        private static LSA_UNICODE_STRING ToLsaString(string s)
        {
            LSA_UNICODE_STRING u = new LSA_UNICODE_STRING();
            u.Buffer = Marshal.StringToHGlobalUni(s);
            u.Length = (ushort)(s.Length * 2);
            u.MaximumLength = (ushort)((s.Length + 1) * 2);
            return u;
        }

        // value == null deletes the secret.
        public static void Set(string key, string value)
        {
            LSA_OBJECT_ATTRIBUTES attributes = new LSA_OBJECT_ATTRIBUTES();
            attributes.Length = Marshal.SizeOf(typeof(LSA_OBJECT_ATTRIBUTES));
            IntPtr handle;
            uint status = LsaOpenPolicy(IntPtr.Zero, ref attributes, POLICY_CREATE_SECRET, out handle);
            if (status != 0) throw new Win32Exception(LsaNtStatusToWinError(status));

            LSA_UNICODE_STRING keyName = ToLsaString(key);
            IntPtr data = IntPtr.Zero;
            LSA_UNICODE_STRING dataString = new LSA_UNICODE_STRING();
            try
            {
                if (value != null)
                {
                    dataString = ToLsaString(value);
                    data = Marshal.AllocHGlobal(Marshal.SizeOf(typeof(LSA_UNICODE_STRING)));
                    Marshal.StructureToPtr(dataString, data, false);
                }
                status = LsaStorePrivateData(handle, ref keyName, data);
                if (status != 0)
                {
                    int error = LsaNtStatusToWinError(status);
                    // Deleting a secret that does not exist is not an error.
                    if (!(value == null && error == 2)) throw new Win32Exception(error);
                }
            }
            finally
            {
                if (data != IntPtr.Zero) Marshal.FreeHGlobal(data);
                if (dataString.Buffer != IntPtr.Zero) Marshal.FreeHGlobal(dataString.Buffer);
                Marshal.FreeHGlobal(keyName.Buffer);
                LsaClose(handle);
            }
        }
    }
}
'@
