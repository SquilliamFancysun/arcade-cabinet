# Countertop Arcade Cabinet

A 2-player countertop arcade cabinet for a friend's gaming den. The control panel is clear colored acrylic, after the translucent N64 controllers. Inside is a PC rebuilt from an old GTX 1080 gaming rig. The front has ports for four GameCube controllers and four USB pads, so the one cab covers Super Smash Bros. Melee, Cuphead and couch co-op Steam games. The friend is a big Neo Geo fan, so the cab borrows Neo Geo touches: an MVS-style profile and balltop sticks. Modeled in Onshape and built at the UCSD Makerspace.

- **Build tracker (GitHub Pages):** https://squilliamfancysun.github.io/arcade-cabinet/ (live once Pages is turned on, see [Tracker](#tracker))
- **Tracker snapshot in the repo:** [TRACKER.md](TRACKER.md)
- **Tracker data:** [`docs/data/tracker.json`](docs/data/tracker.json)

## Goals

The cabinet is built for four things, in this order:

1. **Retro game emulation:** arcade and classic console games from one menu.
2. **Cuphead:** played on the cabinet's arcade controls.
3. **World of Warcraft: Forever PvP battlegrounds** (stretch goal): played on the arcade controls through the game's own controller interface, instead of a keyboard and mouse.
4. **Super Smash Bros. Melee:** through Slippi, on GameCube controllers at the front ports.

Lighter Steam couch co-op games come after those.

## At a glance

| | |
|---|---|
| Form factor | Countertop, 2 players. Built to a standard 36" counter, about 25" deep. Base or wall mount gets decided with the friend once the den is rebuilt |
| Cabinet | Plywood (12.7 mm modeled as a variable) cut on the Makerspace ShopBot PRSalpha, screw-and-block joinery, MVS-style profile |
| Control panel | One 1/4" sheet of transparent colored cast acrylic, laser cut on the Makerspace Epilog Fusion Pro 48. Graphics engraved mirrored on the underside, ambient backlight underneath |
| Controls | 2x Sanwa JLF-TP-8YT with translucent Kori balltops. 22x clear Seimitsu PS-14-KN 30 mm buttons (yellow top row, red bottom row, smoke system buttons). RP2040 / GP2040-CE encoder boards. Removable center plate for a trackball added later |
| Front I/O | One oversized, removable plate: P1-P4 modules (GameCube socket over USB-A) plus spare bays |
| Computer | i5-7600K, GTX 1080, SSD boot drive + 2 TB HDD, Windows 11. Proposed: MSI Z270-A PRO board, EVGA SuperNOVA 650 G2 PSU |
| Display | LG 27GS75Q-B: 27" 1440p IPS, 180 Hz, G-Sync Compatible over DisplayPort, VESA 100 |
| Audio | 2x Dayton DMA105-4 4" full-range drivers in sealed boxes beside the screen, ZK-TB21 2.1 amp board on the PSU's 12 V. Room kept for a sub |
| Games | In order: retro game emulation, Cuphead on the arcade controls, World of Warcraft: Forever battlegrounds on the arcade controls (stretch goal), Melee (Slippi). Also lighter modern Steam couch co-op games |

## Current state (as of December 11, 2026)

16 of 83 tracked tasks are done (19%) and 4 are in progress. Parts still to buy come to about $1,339 before shipping and tax, with $153 already ordered.

| Track | Done | In progress | Waiting on other tasks | Ready to start |
|---|---:|---:|---:|---:|
| Cabinet | 6 / 35 | 2 | 21 | 6 |
| Computer | 6 / 16 | 1 | 6 | 3 |
| Controllers | 4 / 32 | 1 | 18 | 9 |

**Done so far**

- **Cabinet:** imported the We Build Stuff full-size plan into Onshape as a reference, set the build basis (standard 36" counter), measured the main players' elbow and eye heights, pinned down the side-profile and front critical dimensions, and set the body width so the control panel fits between the side walls.
- **Controls:** chose clear acrylic for the panel. Bought the stage 1 fitment parts (both JLF sticks plus Sanwa and Seimitsu button samples) and picked clear Seimitsu buttons after feeling both. Modeled placeholder bodies for the panel parts in Onshape. Cut acrylic hole-fit coupons at the Makerspace on Dec 2, and all the fits were good.
- **Computer:** took inventory (CPU, RAM, PSUs, coolers, USB headers, Windows key). The bench build posts, and Windows 11 now runs from a spare SSD (Dec 2). RetroBat is the front-end (Dec 11); see [pc/README.md](pc/README.md) for the PC's setup state.

**In progress**

- Master sketch with variables in Onshape (`c03`)
- Converting the Part Studio to an Assembly and checking fit (`c05`)
- Ordering the 22 clear buttons (`k09`); the two Kori balltops are already in hand
- Installing the games (`p08`): Steam is on; Cuphead and Slippi are still to go

**Ready to start next.** The first two unblock the most work:

- Size the speaker bays beside the screen (`c33`). 28 tasks wait on this, through the cardboard mockup.
- Design the removable trackball plate and its blank cover (`k31`). 30 tasks wait on this, through the panel layout.
- Design the front I/O plate and player port modules (`k06`)
- Order the monitor and measure the real unit (`p05`)
- Reconnect the Barracuda HDD as a second drive (`p15`)
- Order the stage 2 lighting and aesthetic samples (`k29`)
- Also ready: internal bay layout, monitor mount and bezel, service access, ShopBot training, underside engraving, encoder board order

**Critical path to the first cuts**

```
speaker bays (c33) ─┐
side + front dims ──┼─> cardboard mockup (c25) ─> play-test (c26) ─> carcass CAD (c04) ─┐
                    │                                                                   ├─> CAD freeze (c28) ─> DXFs + nest ─> toolpaths ─> ShopBot cut
trackball plate (k31) ─> panel layout (k02) ─> plywood test panel (k30) ─> laser cut ───┘
```

## Key dimensions

From the Onshape variable table (Nov 23). All mm unless noted.

| Variable | Value | Meaning |
|---|---:|---|
| `cH` | 915 | Counter height |
| `cD` | 635 | Counter depth |
| `controlW` | 865 | Control panel width = cabinet **inside** width (890.4 outside with 12.7 walls) |
| `controlD` | 380 | Control panel depth (likely to be trimmed, see open decisions) |
| `controlT` | 6 | Control panel thickness |
| `thetaC` | 5° | Control plate angle |
| `thetaM` | 15° | Screen tilt from vertical |
| `monitorW` x `monitorH` | 598 x 336 | Picture area |
| `faceH` | 435 | Cabinet face height |
| `headerFaceH` | 200 | Header face height (header face sits 45 mm proud of the face) |
| `speakerH` / `speakerW` | 50 / 598 | Sizing allowance used to set the face height (to be renamed) |
| `baseH` | 300 | Base height |
| `cabD` / `cabH` | 600 / 300 | Cabinet depth / height |
| `hP` | 1600.2 | Eye line |
| `plyT` | 12.7 | Plywood thickness (measure the real sheets before toolpaths) |
| `acrylicT` | 6 | Acrylic thickness (cast 1/4" runs about 5.7-7.0) |
| `m4` | 4.2 | M4 clearance hole |

To add: `monitorBodyW` 613.5, `monitorBodyH` 371.6 and `monitorBodyD` 51.3 (LG spec, to be checked against the real unit); `spkGap = (#controlW - #monitorBodyW) / 2` (about 125); `spkX = (#monitorBodyW + #controlW) / 4` (driver center from the centerline, about 370); and the DMA105-4 driver: `drvCut` 98.4, `drvFrame` 104.1 square, `drvDepth` 47.2.

## Design

### Cabinet

- **Workflow:** critical dimensions → full-size cardboard mockup → final CAD → CAD freeze → CNC files → Makerspace cut → assemble → finish. Changes after the freeze go into a new revision.
- **Fabrication:** plywood on the UCSD Makerspace ShopBot PRSalpha (4x8 bed) instead of an outside cutting service, with screw-and-block joinery instead of tab-and-slot. Glue blocks screw from inside so the outer faces stay clean, threaded inserts hold the removable panels, and T-molding slots are an optional router job afterward.
- **Size:** the body is 865 mm inside, so the control panel sits between the side walls. That leaves about 125 mm on each side of the monitor body, which is where the speakers go.
- **Reference:** the We Build Stuff full-size countertop plan, used for proportions and the MVS-style profile, not as the final design.
- **Service access:** if the cab backs against a wall, a rear door won't be reachable, so plan a hinged control panel or lift-off top and a way to get the PC out.
- **Marquee and bezel:** acrylic over printed art, with an LED-backlit marquee. The marquee stays full width.

### Control panel

- **Material:** one 1/4" (6.35 mm) sheet of transparent colored cast acrylic, chosen over steel for the clear N64-controller look. No overlay or printed art: graphics are engraved mirrored on the underside and read through the sheet. The panel is a laser-only job (outline, holes, trackball plate opening, mounting holes, engraving). Candidate sheet: eplastics 1020 Transparent Light Purple, 24 x 48 in. The sheet color isn't chosen yet.
- **Layout:** two Vewlix-style 8-button clusters, one per player, with the stick at each cluster's origin. P2 is a copy of P1, not a mirror, since both players have the stick on the left. The standard is 36-36.5 mm between 30 mm button centers (Slagcoin). Start/Coin for each player, plus Menu and Exit somewhere hard to hit mid-game.
- **Buttons:** every button is a 30 mm clear Seimitsu PS-14-KN screw-in, picked over the Sanwa OBSN-30 for feel and look after testing samples. One hole size, one part, with color showing the role: yellow top row (8), red bottom row (8), smoke Start/Coin/Menu/Exit (6). Two smoke trackball click buttons come later with the trackball.
- **Sticks:** Sanwa JLF-TP-8YT with translucent KDiT Kori 35 mm balltops (both pairs in hand).
- **Trackball:** a later add-on. It gets its own removable plate in the center of the panel, with a blank cover until then. The opening is sized for the likely candidates: Ultimarc U-Trak (82 mm cutout, 3.2" bolt pattern, about 2" deep) or a Happ-style 3" on a plate (about 139 x 139 mm, about 84 mm deep).
- **Lighting:** ambient backlight under the clear panel, with no per-button LEDs. Under-lit vs edge-lit is still open (edge-lit needs a channel in the cabinet frame, so it has to be settled before the cabinet's final CAD). The planned strip is a 5 V addressable (WS2812-type) strip powered from the PC PSU.
- **Hardware:** button-head screws with washers and oversize holes. No countersinks, since they crack acrylic. Everything under the panel is visible, so wire runs need to be tidy.
- **Encoders (proposed):** one RP2040 Advanced Breakout Board v5.6E running GP2040-CE in XInput mode per player, with a Paradise 20-pin harness.
- **Design staging:** *Stage 1 (fitment)* covers the parts needed in hand to draw the panel for the laser (sticks, button samples, stand-in balltop, acrylic coupons). The samples are in hand and the coupons passed; the encoder board and U-Trak are modeled from published data. *Stage 2 (look)* covers the backlight strip and a tinted acrylic sample, to settle backlight placement and sheet color.

### Front I/O

- One routed opening in the front strip holds an oversized, removable plate. Ports change by swapping modules or recutting the plate, not the cabinet.
- Every bay is the same size, sized for the largest likely future module (for example HDMI + USB-C keystone couplers for a handheld dock). P1-P4 modules each hold a GameCube socket over a USB-A port. Spare bays get blank fillers. Modules print on the Bambu A1 Mini.
- **GameCube (proposed):** four extension cables run to a Mayflash W012 in Wii U mode inside the cab. Module P1 goes to adapter port 1, and so on, so the labels match Slippi. Both adapter leads go to the USB hub (the second one powers rumble). Windows needs the WinUSB driver through Zadig.
- **USB (proposed):** four panel-mount USB-A ports run to the motherboard's internal headers (2x USB 3.0 + 2x USB 2.0 on the Z270-A PRO).
- **XInput limit:** Windows allows four XInput controllers, and the two stick boards take two of the slots. Four-pad modern games need the sticks to step aside (open decision). Melee on GameCube pads doesn't use XInput.

### Computer

- **Platform:** the old gaming PC rebuilt around its GTX 1080. The bench build runs an i5-7600K with Windows on a spare SSD; the 2 TB Barracuda becomes the second drive. Proposed picks from the spare parts: MSI Z270-A PRO over the Z170A Gaming M5, and the EVGA SuperNOVA 650 G2 over the NEX750B. Keep one Hyper 212-class cooler (plan about 170 mm clearance above the board).
- **Target load:** emulators for arcade and classic console games, Cuphead, World of Warcraft: Forever battlegrounds and Melee on Slippi, with lighter modern Steam couch co-op games after those. World of Warcraft: Forever needs 128 GB free on an SSD. The i5-7600K's 4 threads are the limit for heavier games; a used i7-7700K is the drop-in upgrade.
- **OS:** Windows 11 for now (installed through Rufus because of the unsupported CPU). SteamOS is tabled until it supports NVIDIA, which likely won't include Pascal cards.
- **Boot experience (planned):** auto-login to a local account and straight into a game front-end instead of the desktop, with the BIOS set to power on when AC returns so the cab starts from its own switch. The front-end is RetroBat, which is installed on the bench PC. Cuphead comes into its menu through Steam; Slippi and World of Warcraft: Forever each need their own menu entry.
- **Monitor:** a 27" 1440p IPS (LG 27GS75Q-B) instead of the original 24" 1080p. It fills the body, works better for 4-player split-screen, and still shows 4:3 games at about 22". It runs G-Sync Compatible over DisplayPort. The cab is drawn around LG's no-stand body spec (613.5 x 371.6 x 51.3 mm), so measure the real unit before setting the bezel opening. Drop-in alternates in the same body: 27GS75QX-B and the older 27GR75Q-B. It runs off an external 19 V brick that needs a spot in the bay.

### Audio

- Two 4" full-range drivers (proposed: Dayton DMA105-4), one in the face on each side of the screen. Each sits in its own sealed box of about 2.8 L, screwed to the back of the face and kept off the monitor mount.
- A ZK-TB21 2.1 amp board runs on the PSU's 12 V, so it switches with the PC. Its sub output stays unused until a sub goes in. A 220 x 220 x 200 mm envelope is reserved low in the bay for a 5.25" sub.
- Placement gets confirmed with a listening test on the cardboard mockup. The header front is the fallback.

## Open decisions

| Topic | Where it stands |
|---|---|
| Player spacing | About 17-19" stick to stick in comparable builds; settle with two players at the mockup |
| Panel depth | `controlD` is 380 mm; probably trim to roughly 250-330 mm, then re-check eye-to-screen distance and screen tilt |
| Panel mounting | How the acrylic attaches and opens for wiring; settle before CAD freeze |
| Backlight placement | Under-lit vs edge-lit; settle before the cabinet's final CAD |
| Panel sheet color | Pick after the tinted sample |
| XInput slots | How the sticks free their slots for 4-pad games: GP2040-CE mode switch, USB power switch, or Steam Input |
| RAM | Corsair 2x8 GB at XMP, or all four sticks (32 GB) at DDR4-2400 |
| WoW: Forever button mapping | The game's own controller interface is the target; how one stick and 8 buttons per player (and later the trackball) cover it isn't designed yet (`k33`) |
| Base or wall mount | Decide with the friend once the den has a layout |
| Proposed, waiting for an OK | Motherboard (Z270-A PRO), PSU (650 G2), USB layout, encoder board, GameCube adapter, front USB, speaker placement, drivers + amp |

## Later add-ons

- Trackball (U-Trak or Happ-style) on the removable plate, with two click buttons
- Subwoofer on the amp's sub output
- Handheld split-screen: two Steam Decks or other handhelds sharing the screen through an HDMI multiviewer, while the PC stays on DisplayPort
- HayBox firmware for analog-style Melee on the sticks
- Xbox Wireless Adapter for wireless modern pads
- i7-7700K CPU upgrade; revisiting SteamOS

## Planning history

| Date (2026) | What changed |
|---|---|
| Nov 17 | Tracker set up with cabinet, computer and controller tracks. Switched to cutting at the UCSD Makerspace with screw-and-block joinery. Added the cardboard-mockup step. Chose clear acrylic over steel for the panel, with ambient backlighting. Moved GameCube + USB front ports into the build. Monitor went from 24" 1080p to 27" 1440p. |
| Nov 22 | Oversized, removable front I/O plate and spare interior room for later add-ons. Couch co-op Steam games added to the target load. Computer platform proposed. |
| Nov 23 | Onshape variable table in place; body width set to match the panel. Stage 1 samples arrived, and clear Seimitsu buttons won over Sanwa. Every button became a 30 mm PS-14-KN with color-coded roles. Audio set at two 4" drivers with room for a sub. Windows 11 chosen for now. |
| Dec 1-2 | Bench build posts; Windows 11 moved onto an SSD. The trackball became a later add-on on its own removable plate. Acrylic hole-fit coupons cut, all good. Plywood test panel added before the final cut. |
| Dec 11 | GitHub repo started; tracker exported to GitHub Pages. Goals written down in order: retro game emulation, Cuphead on the arcade controls, World of Warcraft: Forever battlegrounds on the arcade controls (stretch goal), Melee. RetroBat chosen as the front-end. |

## Repository layout

```
README.md                    this file
TRACKER.md                   generated Markdown snapshot of the tracker
docs/index.html              tracker site, served by GitHub Pages
docs/data/tracker.json       tracker data: tasks, BOM, decisions, design staging
docs/.nojekyll               serve docs/ as plain files
tools/build_tracker_md.py    regenerates TRACKER.md from tracker.json
pc/README.md                 cabinet PC setup: state, decisions, account move, open items
pc/scripts/                  PowerShell scripts that set up the PC (copy of C:\Arcade\Scripts)
pc/*.cmd                     double-click wrappers for arcade mode and first sign-in setup
```

Suggested homes for the rest of the work as it lands: `cad/` (Onshape exports, STEP), `panel/` (laser DXF/SVG and engraving art), `cnc/` (DXFs, nests, toolpaths), `prints/` (port modules and other printed parts), `firmware/` (GP2040-CE configs), `photos/`. BIOS notes go in `pc/`.

## Tracker

The tracker is one static page (`docs/index.html`) that reads `docs/data/tracker.json`. It has six tabs: Overview, Cabinet, Computer, Controllers, Parts & BOM, and Design.

**Turn on GitHub Pages:** in the repo, go to Settings → Pages → Build and deployment, choose *Deploy from a branch*, then pick `main` and `/docs`. The site shows up at `https://<user>.github.io/<repo>/`. On a free account, Pages only works for public repos. A private repo needs GitHub Pro, which verified students get free through GitHub Education. A Pages site built from a private repo is still public to anyone with the link.

**Updating it:**

1. *Edit on GitHub:* open `docs/data/tracker.json` in the GitHub web editor, change a `status`, `stage` or `state`, and commit. Pages redeploys, usually within a minute or two.
2. *Edit mode on the site:* click **Edit** to cycle task status, add or remove tasks, and change BOM quantities, prices, status and stage, decision states and design-staging stages. Changes are kept in that browser only until you click **Download tracker.json** and replace `docs/data/tracker.json` in the repo. The page links to GitHub's upload page for that folder. **Discard** throws the local changes away.

After either one, run `python tools/build_tracker_md.py` to refresh `TRACKER.md` (standard library only).

**Preview locally:** browsers block the data file when the page is opened straight from disk, so serve the folder instead: run `cd docs && python -m http.server`, then open http://localhost:8000.

**Data format** (`docs/data/tracker.json`):

| Collection | Fields |
|---|---|
| `tasks` | `id` (c = cabinet, p = computer, k = controls), `track`, `phase`, `order`, `title`, `kind` (`task` / `decision`), `status` (`todo` / `doing` / `done`), `needs` (ids this waits on), `detail`, `updated` |
| `bom` | `id`, `track`, `group`, `order`, `item`, `spec`, `qty`, `unit`, `basis` (`Quoted` / `Est.` / `On hand` / `Edited`), `status` (`Buy` / `Have` / `Check` / `Optional` / `Future`), `stage` (`none` / `ordered` / `onhand` / `installed`), `source`, `notes`, `dims` |
| `decisions` | `id`, `track`, `order`, `topic`, `state` (`decided` / `proposed` / `open` / `future`), `choice`, `note` |
| `staging` | `id`, `phase` (`fit` / `look`), `part`, `role`, `why`, `qty`, `unit`, `vendor`, `url`, `bom` (linked BOM id), `counts`, `cad`, `cadUrl`, `cadNote`, `stage` (`plan` / `ordered` / `inhand` / `modeled`) |

`meta` holds the title, summary and `asOf` date, plus optional `repo` (`owner/name`) and `branch` if the site can't work them out from its URL. "Waiting" is never stored: a task shows as waiting when anything in its `needs` isn't done.

The data was exported from the original Claude artifact tracker on Dec 11, 2026.

## References

- Vewlix and other button layouts: [Slagcoin layout page (arcadecontrols mirror)](https://mirrors.arcadecontrols.com/joystick/layout.html)
- JLF fight-stick CAD: [Printables 190710, open-source 8-button fight stick](https://www.printables.com/model/190710-open-source-8-button-fight-stick-for-sanwa-parts)
- OBSN-30 housing model: [MakerWorld 1530382](https://makerworld.com/models/1530382)
- Encoder board hardware: [OpenStickCommunity RP2040 Advanced Breakout Board](https://www.github.com/OpenStickCommunity/Hardware/blob/main/Boards/GP2040-CE%20Official%20Boards/RP2040%20Advanced%20Breakout%20Board/RP2040%20Advanced%20Breakout%20Board%20-%20Passthrough/README.md)
- Trackball drawing: [Ultimarc U-Trak](https://www.ultimarc.com/trackballs-and-spinners/trackballs/u-trak/)
- Cabinet reference: We Build Stuff full-size countertop plan
