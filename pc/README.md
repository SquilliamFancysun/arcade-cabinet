# Cabinet PC setup

How the cabinet's PC is set up, what state it is in, and the scripts that did it. The PC is the bench build from the main README (i5-7600K, GTX 1080, MSI Z270-A PRO, Windows 11 Home on a 250 GB NVMe SSD).

The PC serves the cabinet's goals, in order: retro game emulation, Cuphead on the arcade controls, World of Warcraft: Forever PvP battlegrounds on the arcade controls (stretch goal), and Super Smash Bros. Melee.

Everything lives under `C:\Arcade` on the PC. The scripts in [`scripts/`](scripts/) are a copy of `C:\Arcade\Scripts`, which is the live location: the shortcuts and the arcade-mode sign-in entry point there by full path. After changing a script on the PC, refresh the copy:

```powershell
Copy-Item C:\Arcade\Scripts\*.ps1 C:\Arcade\arcade-cabinet\pc\scripts\ -Force
```

## Current state (as of December 11, 2026)

| Area | State |
|---|---|
| Windows baseline | Done. High performance plan, no sleep, hibernation and Fast Startup off, USB selective suspend off. Sticky/Filter/Toggle Keys shortcuts off, Game Bar off the controller guide button, OneDrive, Edge and Logitech auto-start disabled |
| GPU driver | Done. NVIDIA 582.78, driver-only install with HDMI/DisplayPort audio and PhysX |
| Windows Update | Partly done. Cumulative updates installed; a restart is pending again |
| Chipset drivers | **Not done.** Four Intel devices have no driver (SM Bus Controller, PCI Memory Controller, PCI Data Acquisition and Signal Processing Controller, Base System Device). `Install-WindowsUpdates.ps1` now includes driver updates and needs one elevated run |
| Front-end | RetroBat 8.4.0 installed at `C:\Arcade\RetroBat` and configured. Confirmed as the cabinet's front-end on Dec 11 |
| Steam | Installed. Nobody has signed in yet and no games are installed |
| Emulators | RetroArch (bundled), MAME 0.289, DuckStation, PCSX2 2.8.2 and Dolphin installed |
| Game tests | MAME, SNES, Genesis, GameCube and Dreamcast each ran a test game through RetroBat's launcher. PS1 starts and stops at once, which fits the missing BIOS. PCSX2, FBNeo, Wii and Naomi not launched yet. Sound and controllers not checked |
| Display | 2560x1440 at 59 Hz over HDMI on a bench monitor. High refresh and G-Sync wait for the DisplayPort monitor (`p05`, `p09`) |
| Second drive | Not fitted yet (`p15`) |
| Accounts | Local administrator `ArcadeAdmin` created. The move off the builder's Microsoft account is in progress, see [Account move](#account-move) |
| Arcade mode | Scripts written and syntax-checked, **never run** |
| Backup | One settings backup in `C:\Arcade\Backups` (taken Dec 2, before the standalone emulators were added) |
| Git | Git for Windows and the GitHub CLI installed for all users; this repo is cloned at `C:\Arcade\arcade-cabinet` |

## Decisions made on the PC

- **Front-end:** RetroBat, as one fullscreen menu for arcade games, consoles and Steam.
- **Systems:** arcade (MAME standalone and FinalBurn Neo), 8/16-bit consoles on RetroArch cores, PS1 (DuckStation), PS2 (PCSX2), GameCube/Wii (Dolphin), Dreamcast/Naomi/Atomiswave (Flycast core), and PC games through Steam. PS3, Wii U and Switch are out of scope.
- **Picture:** 5x internal resolution for PS1, 3x for PS2 and GameCube/Wii, 1920x1440 for Dreamcast/Naomi. A light CRT shader (`zfast`) on 13 2D systems, with RetroBat's default bezels.
- **Boot:** normal desktop for now. Arcade mode is a reversible switch that stays off until the cabinet is ready.
- **Accounts:** `ArcadeAdmin` (local administrator) for maintenance. Arcade mode adds a standard local account, `Arcade`, that signs in by itself. No Microsoft account stays on the PC.
- **Storage:** software, settings and saves on the SSD. The game library moves to the hard drive (`G:\Arcade\roms`, linked from RetroBat's `roms` folder), along with a Steam library folder and a second copy of the backups.
- **Game and BIOS files** come from the owner's own games and consoles. None are in this repo. The only content on the PC so far is freely distributable test material: three of MAME's official free ROMs and the open-source 240p Test Suite.

## Folder layout on the PC

```
C:\Arcade\
  RetroBat\         the front-end: emulators, roms, bios, saves, settings
  Scripts\          live copies of the scripts in this folder
  Backups\          dated zips of settings and saves
  Logs\             one log per script run
  Installers\       kept installers (NVIDIA driver, test content)
  arcade-cabinet\   this repository
  Arcade Mode ON.cmd / Arcade Mode OFF.cmd / First sign-in setup.cmd
```

## Scripts

| Script | Elevated | What it does | Status |
|---|:---:|---|---|
| `Set-MachineBaseline.ps1` | yes | Restore point, power plan, hibernation off, USB suspend off, startup clean-up. `-Undo` reverses it | Applied |
| `Set-UserBaseline.ps1` | no | Per-account settings: accessibility shortcuts, Game Bar, auto-start entries. `-Undo` reverses it | Applied for the first account |
| `Install-NvidiaDriver.ps1` | yes | Checks the installer's signature, then does a clean driver-only install | Run |
| `Install-WindowsUpdates.ps1` | yes | Installs every pending Windows and driver update and reports whether a restart is needed | Run once; the driver fix has not been run |
| `Run-ElevatedSetup.ps1` | yes | Runs the three above behind one administrator prompt | Run |
| `Install-GitTools.ps1` | yes | Git for Windows and the GitHub CLI through winget | Run |
| `New-LocalAdmin.ps1` | yes | Creates a local administrator; the password is typed at a hidden prompt and never stored | Run for `ArcadeAdmin` |
| `Initialize-AdminProfile.ps1` | no | First sign-in setup for a new admin account: baseline, VS Code with Claude Code, GitHub sign-in | Tested on the first account |
| `Backup-ArcadeConfig.ps1` | no | Zips RetroBat settings, saves, BIOS folder and game lists; keeps the last 10 | Run |
| `Test-GameLaunch.ps1` | no | Launches one game exactly as the menu does, screenshots it and closes it | Used for the game tests |
| `Enable-ArcadeMode.ps1` / `Disable-ArcadeMode.ps1` | yes | Turn arcade mode on and off. On: auto sign-in to `Arcade`, RetroBat at sign-in in kiosk mode, display always on, update restarts kept to 02:00-08:00. Off restores the recorded values | Never run |
| `Start-ArcadeSession.ps1` | no | Sign-in launcher used by arcade mode: starts Steam quietly, then RetroBat | Never run |
| `ArcadeMode.Common.ps1` | - | Shared helpers for the arcade-mode scripts | - |

The three `.cmd` files are double-click wrappers: `Arcade Mode ON.cmd` and `Arcade Mode OFF.cmd` ask for administrator rights and run the matching script, and `First sign-in setup.cmd` runs `Initialize-AdminProfile.ps1`.

## Account move

The PC was first set up signed in with the builder's personal Microsoft account. It is going to live in a friend's den, so it moves to local accounts only.

1. **Done:** create the local administrator `ArcadeAdmin`.
2. Sign out, sign in as `ArcadeAdmin`, and run `C:\Arcade\First sign-in setup.cmd`.
3. Check from `ArcadeAdmin`: an administrator prompt accepts it, RetroBat starts, Steam is signed in, this repo pulls and pushes.
4. Only then remove the Microsoft account and its profile from the PC (Settings > Accounts > Other users), and remove the PC from that Microsoft account's device list online. Nothing made on this PC lives only in that profile: its Desktop, Documents and Pictures folders are OneDrive placeholders.
5. Later, with the cabinet built: turn on arcade mode, which adds the `Arcade` auto sign-in account.

A local account has no online password reset. Until step 4, the Microsoft account can still reset the `ArcadeAdmin` password; after it, the password is the only way in.

## Open items

- Restart, then run `Install-WindowsUpdates.ps1` elevated for the chipset drivers; confirm no device is left in error.
- Fit the hard drive (`p15`): look at what is on it first, then format, give it a fixed letter, link `roms`, add a Steam library folder.
- DisplayPort monitor (`p05`): set the refresh rate and G-Sync (`p09`).
- Cuphead (`p08`): sign in to Steam, install it, and check that it shows up in the RetroBat menu, starts and returns to the menu. Playing it on the sticks waits for the control panel (`k32`).
- PS1 and PS2 BIOS files, then test DuckStation and PCSX2. Still to launch: FBNeo, Wii, Naomi.
- Check sound by ear and the menu with a controller.
- Melee through Slippi uses Slippi's own Dolphin build, which RetroBat does not bundle. It is not installed yet, and it needs its own menu entry.
- World of Warcraft: Forever (stretch goal, `p16`) is not installed yet. It comes through Battle.net, which RetroBat does not scan, so it needs its own menu entry too. It needs 128 GB free on an SSD; the boot SSD has about 170 GB free. The controls will use the game's own controller interface; how the sticks, buttons and trackball map onto it is still to design (`k33`).
- Arcade mode dry run: on, restart, lands in the menu, off, restart.
- Motherboard BIOS: Restore on AC Power Loss to Power On; XMP if the RAM choice allows it.
- Take a fresh backup after the next round of changes.
