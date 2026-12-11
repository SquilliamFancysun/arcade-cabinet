<#
.SYNOPSIS
    One-time setup for a new administrator account on the cabinet PC. Run it
    signed in as that account, after its first sign-in. No elevation needed.

.DESCRIPTION
    Windows keeps these things per account, so a new account starts without
    them:
      - The per-user cabinet baseline (Set-UserBaseline.ps1).
      - Visual Studio Code and its Claude Code extension.
      - Git's link to the GitHub CLI, and the GitHub sign-in itself.

    Safe to run again: steps that are already done are skipped.

.PARAMETER SkipVSCode
    Do not install Visual Studio Code or the Claude Code extension.

.PARAMETER SkipGitHub
    Do not set up Git or start the GitHub sign-in.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File C:\Arcade\Scripts\Initialize-AdminProfile.ps1
#>
[CmdletBinding()]
param(
    [switch]$SkipVSCode,
    [switch]$SkipGitHub
)

$ErrorActionPreference = 'Stop'
$scripts = Split-Path -Parent $MyInvocation.MyCommand.Path
$todo = New-Object System.Collections.Generic.List[string]

function Write-Step { param([string]$Text) Write-Host ''; Write-Host "== $Text" -ForegroundColor Cyan }

# Runs a program without showing its output and returns what it printed.
# Check $LASTEXITCODE afterwards. (Windows PowerShell turns a program's error
# text into a script error unless errors are relaxed around the call.)
function Invoke-Quiet {
    param([scriptblock]$Command)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    try { return @(& $Command 2>$null) }
    finally { $ErrorActionPreference = $previous }
}

Write-Host "Setting up the account '$env:USERNAME' on $env:COMPUTERNAME."

$admins = @(Get-LocalGroupMember -SID 'S-1-5-32-544' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
if ($admins -notcontains "$env:COMPUTERNAME\$env:USERNAME") {
    Write-Host 'Note: this account is not an administrator. This script is meant for the maintenance account, not the arcade sign-in account.' -ForegroundColor Yellow
}

# --- 1. Per-user baseline ----------------------------------------------------

Write-Step 'Cabinet baseline for this account'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $scripts 'Set-UserBaseline.ps1')
if ($LASTEXITCODE -ne 0) { $todo.Add('The baseline script reported a problem; run Set-UserBaseline.ps1 again and read its output.') }

# --- 2. Visual Studio Code and Claude Code ----------------------------------

if (-not $SkipVSCode) {
    Write-Step 'Visual Studio Code and the Claude Code extension'
    $codeCandidates = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd'),
        'C:\Program Files\Microsoft VS Code\bin\code.cmd'
    )
    $code = $codeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $code) {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if (-not $winget) {
            Write-Host 'winget is not ready in this account yet. Windows sets it up a few minutes after the first sign-in.' -ForegroundColor Yellow
            $todo.Add('Run this setup again in a few minutes so Visual Studio Code can be installed.')
        }
        else {
            Write-Host 'Installing Visual Studio Code for this account...'
            & winget install --id Microsoft.VisualStudioCode --exact --source winget --scope user --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Null
            $code = $codeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
            if (-not $code) { $todo.Add('Visual Studio Code did not install; install it from https://code.visualstudio.com and run this setup again.') }
        }
    }
    if ($code) {
        Write-Host "Visual Studio Code: $code"
        $installed = Invoke-Quiet { & $code --list-extensions }
        if ($installed -contains 'anthropic.claude-code') { Write-Host 'Claude Code extension: already installed' }
        else {
            [void](Invoke-Quiet { & $code --install-extension anthropic.claude-code })
            if ($LASTEXITCODE -eq 0) { Write-Host 'Claude Code extension: installed' }
            else { $todo.Add('Install the Claude Code extension from the Extensions view in Visual Studio Code.') }
        }
        $todo.Add('Open Visual Studio Code and sign in to Claude Code.')
    }
}

# --- 3. Git and GitHub ----------------------------------------------------------

if (-not $SkipGitHub) {
    Write-Step 'Git and GitHub'
    $git = 'C:\Program Files\Git\cmd\git.exe'
    $gh  = 'C:\Program Files\GitHub CLI\gh.exe'
    if (-not ((Test-Path $git) -and (Test-Path $gh))) {
        Write-Host 'Git or the GitHub CLI is not installed. Run Install-GitTools.ps1 as administrator first.' -ForegroundColor Yellow
        $todo.Add('Install Git and the GitHub CLI (Install-GitTools.ps1), then run this setup again.')
    }
    else {
        # The GitHub CLI finds Git through PATH, which a session opened before
        # Git was installed does not have yet.
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) { $env:PATH = "$env:PATH;C:\Program Files\Git\cmd" }

        [void](Invoke-Quiet { & $gh auth status })
        if ($LASTEXITCODE -ne 0) {
            Write-Host 'Signing in to GitHub. A one-time code appears below and is copied to your clipboard;'
            Write-Host 'paste it into the GitHub page that opens. It does not come from an authenticator app.'
            $ErrorActionPreference = 'Continue'
            & $gh auth login --hostname github.com --git-protocol https --web --clipboard
            $ErrorActionPreference = 'Stop'
        }
        [void](Invoke-Quiet { & $gh auth status })
        if ($LASTEXITCODE -eq 0) {
            [void](Invoke-Quiet { & $gh auth setup-git })
            if ($LASTEXITCODE -eq 0) { Write-Host 'Git uses the GitHub CLI sign-in.' }
            else { $todo.Add('Git could not be linked to the GitHub sign-in; run "gh auth setup-git" in a new terminal.') }
            # Commit identity: the GitHub name and GitHub's no-reply address, so a
            # personal email address never lands in a public commit.
            $haveName = Invoke-Quiet { & $git config --global user.name }
            if (-not $haveName) {
                $login = (Invoke-Quiet { & $gh api user --jq .login }) -join ''
                $id    = (Invoke-Quiet { & $gh api user --jq .id }) -join ''
                if ($login -and $id) {
                    & $git config --global user.name $login
                    & $git config --global user.email ("{0}+{1}@users.noreply.github.com" -f $id, $login)
                    Write-Host "Git commit identity set to $login (GitHub no-reply address)."
                }
            }
        }
        else { $todo.Add('GitHub sign-in did not finish; run this setup again to retry.') }
    }
}

# --- Summary -------------------------------------------------------------------

Write-Step 'What is left for you'
$todo.Add('In Visual Studio Code, open the folder C:\Arcade\arcade-cabinet and ask Claude to read pc\README.md and carry on.')
$n = 1
foreach ($item in $todo) { Write-Host ("{0}. {1}" -f $n, $item); $n++ }
