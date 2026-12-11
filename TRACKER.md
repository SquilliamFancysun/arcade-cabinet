# Countertop Arcade Build: tracker snapshot

Generated from `docs/data/tracker.json` (data as of 2026-12-11). Don't edit this file by hand: change the JSON (or use Edit mode on the Pages site and commit the downloaded file), then run `python tools/build_tracker_md.py`.

## Summary

| Track | Done | In progress | Waiting | Ready | Total | % done | To buy | Ordered |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Cabinet | 6 | 2 | 21 | 6 | 35 | 17% | $500 | $0 |
| Computer | 6 | 1 | 6 | 3 | 16 | 38% | $367 | $0 |
| Controllers | 4 | 1 | 18 | 9 | 32 | 12% | $472 | $153 |
| **All** | 16 | 4 | 45 | 18 | 83 | 19% | $1,339 | $153 |

Parts budget: $1,339.14 to buy ($152.90 ordered so far), $179.95 optional, $228.40 for later add-ons. Before shipping and tax; rows marked Est. are placeholders.

## Needs attention

**Decisions open or awaiting an OK**

- Proposed: **Speaker placement** (Cabinet): Two 4" drivers in the face, one in the ~125 mm bay on each side of the screen
- Proposed: **Motherboard** (Computer): MSI Z270-A PRO (ATX) over the MSI Z170A Gaming M5
- Proposed: **Power supply** (Computer): EVGA SuperNOVA 650 G2
- Open: **RAM** (Computer): Corsair 2x8 GB DDR4-3000 alone with XMP, or all four sticks (32 GB) set manually to DDR4-2400 15-17-17-35 at 1.35 V
- Proposed: **USB layout** (Computer): Picos, trackball, GC adapter, marquee LED on a 10-port powered hub; front USB direct to the motherboard
- Open: **Player spacing** (Controllers): P1-P2 stick spacing, about 17-19 in in comparable builds
- Open: **Panel depth** (Controllers): controlD is 380 mm now; trim to rest area + cluster + back row + margins (roughly 250-330 mm)
- Open: **Panel mounting** (Controllers): How the acrylic panel attaches and opens for wiring access
- Proposed: **Encoder board** (Controllers): RP2040 Advanced Breakout Board (GP2040-CE) + Paradise 20-pin harness, one per player
- Proposed: **GameCube ports** (Controllers): Four front ports on extension cables into a Mayflash W012 (Wii U mode)
- Proposed: **Modern pads** (Controllers): Four front USB-A ports, one per player module
- Open: **Wireless pads** (Controllers): Xbox Wireless Adapter, optional
- Open: **XInput slots** (Controllers): Sticks hold 2 of 4 XInput slots; pick how to free them for 4-pad games

**Parts to confirm before ordering**

- `b25` GameCube controllers: Find out how many the den already has.
- `b72` Bench supplies: Skip whatever is on hand. Paste is needed because the coolers have been off.
- `b60` Glue + wood screws: Skip if on hand.

**Blocking the most work** (unfinished tasks waiting on each)

- 30: `k31` Design the removable trackball plate and blank cover (Controllers · Design)
- 28: `c33` Size the speaker bays beside the screen (Cabinet · Critical dims)
- 28: `k02` Lay out the control panel (Controllers · Design)
- 26: `c25` Build a full-size cardboard mockup (Cabinet · Mockup)
- 23: `c26` Play-test the mockup and adjust the dimensions (Cabinet · Mockup)
- 23: `k06` Design the front I/O plate and player port modules (Controllers · Front I/O)

## Cabinet

6 of 35 done · 2 in progress · 21 waiting · 6 ready to start

### Critical dims (6/8)

- [x] `c01` **Import a reference cabinet drawing into Onshape**
  Full-size plan from We Build Stuff. Use it for proportions and the MVS-style profile, not as the final design.
- [x] `c21` **Set the build basis: standard 36" counter, about 25" deep** · _decision_
  The den's counter doesn't exist yet. A base or wall mount gets decided later.
- [x] `c22` **Measure elbow and eye heights for the main players**
  Panel top is about standing elbow height minus 2-4". Eye height sets the screen height and tilt.
- [x] `c02` **Decide how the 30-34" control panel fits the body** · _decision_
  Decided Nov 17: body about 30" wide (scaled MVS profile) so the panel fits without overhang.
- [x] `c23` **Pin down the side-profile dimensions**
  Panel height, depth and slope; panel-to-screen gap; screen tilt and height; eye distance; marquee lean; overall height and depth.
- [ ] `c33` **Size the speaker bays beside the screen** · _ready_
  Two 4" drivers (d38), proposed Dayton DMA105-4. From the variables: 865 mm inside, 613.5 mm monitor body (LG spec), so about 125 mm clear on each side behind the face (133.5 mm of face showing beside the picture). Suggested variables: monitorBodyW = 613.5 mm, monitorBodyH = 371.6 mm, monitorBodyD = 51.3 mm (LG spec; measure the real unit); spkGap = (#controlW - #monitorBodyW) / 2; spkX = (#monitorBodyW + #controlW) / 4 (driver center from the centerline, about 370 mm); DMA105-4: drvCut = 98.4 mm, drvFrame = 104.1 mm square, drvDepth = 47.2 mm. Keep the VESA frame clear of the boxes.
- [x] `c24` **Pin down the front dimensions**
  Panel width, interior width from the monitor body, bezel opening for the full 16:9 screen, height of the front port strip (it must clear the oversized front I/O plate).
- [ ] `c03` **Put the critical dimensions into a master sketch with variables** · _in progress_
  Variable table in Onshape as of Nov 23: cH 915, cD 635, controlW 865 (= body inside width; 890.4 outside with 12.7 walls), controlD 380, controlT 6, thetaC 5°, thetaM 15°, monitorW x monitorH 598 x 336 (picture area), plyT 12.7, acrylicT 6, hP 1600 (eye line), faceH 435, headerFaceH 200, cabD 600, cabH 300, baseH 300 (mm). speakerH/speakerW (50 x 598) are a sizing allowance in the face height; Will plans to rename them. To add: monitorBodyW 613.5, monitorBodyH 371.6, monitorBodyD 51.3 mm (LG spec, separate from the picture) and the speaker bay variables (c33).

### Mockup (0/3)

- [ ] `c25` **Build a full-size cardboard mockup** · _waiting_ · waiting on `c33`
  On a 36" surface, with the real monitor propped in place and the panel layout printed 1:1.
- [ ] `c26` **Play-test the mockup and adjust the dimensions** · _waiting_ · waiting on `c25`
  Two players side by side: reach, panel height, screen angle, glare, sight line over the panel.
- [ ] `c34` **Listen-test speaker placement on the mockup** · _waiting_ · waiting on `c25`
  Use the real 4" drivers if they've arrived (any small pair otherwise). Try them in the face beside the screen, then the header front. Play Melee and Cuphead standing and on a stool. Check the aim, and note whether the low end makes a sub worth adding later.

### Final CAD (0/8)

- [ ] `c04` **Model the carcass panels** · _waiting_ · waiting on `c26`
  The final article, built from the master sketch after the mockup.
- [ ] `c27` **Design the glue blocks and screw layout** · _waiting_ · waiting on `c04`
  Screws from inside through the blocks so the outer faces stay clean. Keep blocks back from edges for the T-molding slot. Threaded inserts for removable panels.
- [ ] `c06` **Lay out the internal bay** · _ready_
  Motherboard tray (ATX), PSU, USB hub, 2.1 amp, airflow path (intake low-front, exhaust high-back). Reserve a sub envelope low in the bay, clear of the PC: a placeholder block of about 220 x 220 x 200 mm (a 5.25" sub in a 5-8 L sealed box) in the Assembly. Leave expansion room near the front I/O for future boxes (an HDMI multiviewer, handheld docks), spare outlets on the power strip, and a clear cable path from the front plate to the bay.
- [ ] `c07` **Add one oversized front I/O opening to the front strip** · _waiting_ · waiting on `k06`
  One rectangular opening for a removable plate that holds the P1-P4 modules plus spare bays. Size it for future ports, with threaded inserts for the plate screws. Cut with the carcass.
- [ ] `c08` **Design monitor mount, bezel and marquee** · _ready_
  VESA 100 pattern in an internal frame. Size the bezel opening for the full 16:9 screen, with a speaker grille in the face on each side of it (c33). Keep the monitor frame clear of the speaker pods. The marquee stays full width.
- [ ] `c35` **Design the speaker mounting boxes** · _waiting_ · waiting on `c34`, `p14`
  One sealed box per DMA105-4, about 2.8 L inside (for example about 105 x 260 x 105 mm), fitting the ~125 mm bay beside the monitor body. Inside width has to clear the ~98.4 mm basket, so walls up to about 12 mm (6-9 mm is comfortable; MDF, thin ply or printed). Driver mounts to the face through a 98.4 mm hole with a foam gasket under the flange; grille pattern cut in the face; box screws to the back of the face and stays off the monitor mount so the screen doesn't buzz. Light polyfill inside. Sub: no box design yet, just keep its reserved envelope (c06) clear in the Assembly.
- [ ] `c09` **Design service access** · _ready_
  If the cab backs against a wall, a rear door won't be reachable: plan a hinged control panel or lift-off top, and a way to get the PC out.
- [ ] `c05` **Convert the Part Studio to an Assembly and check fit** · _in progress_
  Regular insert with a Group for fixed panels; mates for the panel hinge and rear door.

### CAD freeze (0/1)

- [ ] `c28` **Design review, then freeze the CAD** · _waiting_ · waiting on `c04`, `c27`, `c06`, `c07`, `c08`, `c09`, `k02`, `c35`
  Check interferences in the Assembly, the panel layout fit, the cut list and sheet count. Changes after this go into a new revision.

### CNC files (0/4)

- [ ] `c10` **Export DXFs and nest the parts on 4x8 sheets** · _waiting_ · waiting on `c28`
  One DXF per part from Onshape; the nest sets the sheet count.
- [ ] `c31` **Buy the plywood and measure its real thickness** · _waiting_ · waiting on `c10`
  Update the thickness variable before making toolpaths.
- [ ] `c29` **Make the toolpaths** · _waiting_ · waiting on `c10`, `c31`
  Use the makerspace's CAM software. Inside corners get the bit radius; add relief cuts where parts must fit square; add hold-down tabs.
- [ ] `c30` **Get ShopBot training and book machine time** · _ready_
  UCSD Makerspace CNC Router Shop, Design and Innovation Building, 2nd floor. Can happen any time before the cut.

### Makerspace cut (0/2)

- [ ] `c11` **Cut the panels on the ShopBot** · _waiting_ · waiting on `c29`, `c30`
- [ ] `c12` **Cut the marquee and bezel acrylic** · _waiting_ · waiting on `c28`
  Makerspace laser cutter, if the parts fit its bed.

### Assemble (0/4)

- [ ] `c13` **Dry-fit the carcass** · _waiting_ · waiting on `c11`
- [ ] `c14` **Assemble with glue blocks and screws; set threaded inserts** · _waiting_ · waiting on `c13`
- [ ] `c15` **Install AC inlet, power strip and fans** · _waiting_ · waiting on `c14`
- [ ] `c16` **Mount monitor, bezel, marquee and marquee lighting** · _waiting_ · waiting on `c14`, `p05`

### Finish (0/5)

- [ ] `c17` **Prime and paint, or clear coat** · _waiting_ · waiting on `c14`
- [ ] `c18` **Apply side art and marquee art** · _waiting_ · waiting on `c17`
- [ ] `c19` **Cut T-molding slots and fit T-molding (optional)** · _waiting_ · waiting on `c13`
  Handheld router with a slot cutter; the ShopBot can't cut into an edge.
- [ ] `c20` **Rubber feet and final cable management** · _waiting_ · waiting on `c15`
- [ ] `c32` **Decide on a base or wall mount with your friend** · _ready, decision_
  Once the rebuilt den has a layout.

### Cabinet decisions

| Topic | State | Choice | Notes |
|---|---|---|---|
| Form factor | Decided | Countertop 2-player cabinet for the gaming den |  |
| Style reference | Decided | MVS-style profile, proportions from a full-size reference plan | We Build Stuff plan imported into Onshape. |
| Carcass | Decided | Plywood cut on the UCSD Makerspace ShopBot (4x8 bed), screw-and-block joinery | Sheet thickness TBD: model it as a variable and measure the real sheets. |
| Panel width fit | Decided | Body 865 mm inside (= controlW), 890.4 mm outside with 12.7 mm walls | Per Will's Onshape variables, Nov 23. The control panel fits between the side walls. That leaves about 125 mm on each side of the 613.5 mm monitor body (LG spec). |
| Front apron | Decided | One oversized, removable front I/O plate: P1-P4 port modules plus spare bays with blank fillers | Per Will, Nov 22: oversize the front I/O for future expansion (e.g. handheld video inputs). One routed opening in the front strip; ports change by swapping modules or recutting the plate, not the cabinet. |
| Expansion headroom | Decided | Oversized front I/O and spare interior room for later add-ons | Per Will, Nov 22. Candidates: handheld split-screen through an HDMI multiviewer, more controller ports. |
| Marquee and bezel | Decided | Acrylic over printed art; LED-backlit marquee |  |
| Speaker placement | Proposed | Two 4" drivers in the face, one in the ~125 mm bay on each side of the screen | About 125 mm clear on each side of the monitor body behind the face, so 4" pods need walls of about 10 mm or less. The face is parallel to the screen, and the screen tilt is set from eye height, so the drivers aim at the player with no extra angling. Driver centers about 740 mm (29.1") apart, sound comes from the picture, and the header stays a full-width marquee. The header front (200 mm tall) is the fallback; confirm at the mockup listening test. |
| CAD | Decided | Onshape: critical dims, cardboard mockup, final model, CAD freeze, CNC files, cut |  |
| Mounting | Decided | Built to a standard 36" counter; base or wall mount decided later | The den is being rebuilt, so its counter doesn't exist yet. |

## Computer

6 of 16 done · 1 in progress · 6 waiting · 3 ready to start

### Inventory (4/4)

- [x] `p01` **Confirm the motherboard form factor**
  Both candidate boards (MSI Z270-A PRO and Z170A Gaming M5) are ATX.
- [x] `p02` **Note CPU model, cooler height, RAM and PSU age**
  Done Dec 1: the running build has an Intel Core i5-7600K (checked in Windows). RAM 2x8 GB G.Skill DDR4-2400 + 2x8 GB Corsair DDR4-3000; PSUs EVGA 650 G2 and NEX750B. Coolers: two Hyper 212-class towers, 159 mm tall with fan, 80 mm deep; keep one (plan bay clearance around ~170 mm above the board). PSU in the build is from around 2018. Melee/Dolphin wants strong single-core speed.
- [x] `p03` **Count rear USB ports and check for a USB 3.0 front header**
  Z270-A PRO: 4x USB 3.0 + 2x USB 2.0 rear; 2x USB 3.0 headers + 2x USB 2.0 headers (4 + 4 ports), so all four front USB ports can run from internal headers.
- [x] `p04` **Check that the Windows key transfers**

### Bench build (1/3)

- [ ] `p05` **Order the monitor and check it** · _ready_
  LG 27GS75Q-B. Confirm the VRR range reaches about 48 Hz and it has VESA 100 holes. Measure the body (spec 613.5 x 371.6 x 51.3 mm) and the picture's offset from the top and bottom edges, then update monitorBodyW/H and the bezel opening.
- [x] `p06` **Bench test: POST, temps, SSD, Windows install**
  Done. Dec 1: posts, Windows 11 installed on the Barracuda, but it ran slow off the hard drive. Dec 2: Windows reinstalled on the spare SSD from your main PC; the SSD is now the boot drive and the system is up and running. Plan was: minimum boot first (CPU, cooler, Corsair pair in A2/B2, GTX 1080, 650 G2), watching the EZ Debug LEDs. BIOS: XMP on, Intel PTT (TPM) on. Windows 11 from a Rufus USB, then chipset/LAN drivers and the latest NVIDIA security driver.
- [ ] `p15` **Reconnect the Barracuda as a second drive** · _ready_
  Plug its SATA data cable back in. In Disk Management, delete the old Windows partitions (this erases the first install) and make one new volume for replays, ROMs, media and older games. Then check in the BIOS that the SSD is still Boot Option #1.

### Software (1/5)

- [x] `p07` **Pick a game launcher / front-end** · _decision_
  Done Dec 11: RetroBat (see the launcher decision). It needs to launch emulators, Cuphead and other Steam games, World of Warcraft: Forever (Battle.net) and Slippi from the sticks and trackball.
- [ ] `p08` **Install Steam, Dolphin + Slippi and Cuphead** · _in progress_
  Steam is installed. Still to do: sign in to Steam, install Cuphead, install Slippi. Mainline Dolphin came with RetroBat.
- [ ] `p16` **Install Battle.net and World of Warcraft: Forever (stretch goal)** · _ready_
  Needs 128 GB free on an SSD, so it goes on the boot SSD, not the Barracuda. RetroBat does not scan Battle.net, so add the menu entry by hand.
- [ ] `p09` **Set up G-Sync over DisplayPort, auto-login, boot to launcher** · _waiting_ · waiting on `p05`, `p08`
  Auto-login to a local account, front-end at startup, notifications off, Windows Update active hours. BIOS: Restore after AC Power Loss set to Power On so the cab boots from its own power switch.
- [ ] `p10` **Install the WinUSB driver for the GameCube adapter** · _waiting_ · waiting on `p08`, `k12`
  Zadig: List All Devices, pick WUP-028, install WinUSB. Adapter must be in Wii U mode.

### Integrate (0/4)

- [ ] `p11` **Wire the power button to the motherboard header** · _waiting_ · waiting on `c15`
- [ ] `p14` **Pick the 4" drivers and the 2.1 amp** · _waiting, decision_ · waiting on `c33`
  Proposed Nov 23: 2x Dayton Audio DMA105-4 (Parts Express $19.98 each) and a ZK-TB21 2.1 board (~$25) on the PSU's 12 V. Alternative amp: Fosi BT30D. Order the drivers early so the mockup listening test (c34) can use them, and confirm the cutout on the real driver before drawing the face holes.
- [ ] `p12` **Wire the audio amp and speakers** · _waiting_ · waiting on `c15`, `p14`
  3.5 mm cable from the motherboard's green line-out to the amp input. Speaker wire from the L and R terminals to the two 4" drivers; the SUB output stays free for later. Power the amp from the PSU's Molex lead through a barrel adapter so it switches on and off with the PC.
- [ ] `p13` **Install the PC in the cabinet; thermal test under load** · _waiting_ · waiting on `c15`
  Run Melee (Slippi) and Cuphead with the rear door closed.

### Computer decisions

| Topic | State | Choice | Notes |
|---|---|---|---|
| Platform | Decided | Old gaming PC rebuilt around the GTX 1080 |  |
| Target load | Decided | In order: (1) retro game emulation, (2) Cuphead on the arcade controls, (3) World of Warcraft: Forever PvP battlegrounds on the arcade controls (stretch goal), (4) Super Smash Bros. Melee (Slippi). Also lighter modern Steam couch co-op games | Goals and their order set Dec 11. Couch co-op added Nov 22. World of Warcraft: Forever needs 128 GB free on an SSD. Heavier new releases mean 1080p or upscaling at low-medium settings; the i5-7600K's 4 threads are the limit, and a used i7-7700K is the drop-in upgrade. |
| Monitor | Decided | 27" 1440p IPS, G-Sync Compatible over DisplayPort (LG 27GS75Q-B) | Changed from 24" 1080p on Nov 17 to fill the ~30" body: better for 4-player split-screen and 4:3 games (~22" picture). The GTX 1080 handles 1440p for Melee and Cuphead. |
| Handheld split-screen | Later | HDMI multiviewer (e.g. OREI UHD-201MV, about $150) into the monitor's HDMI; the PC stays on DisplayPort | The LG 27GS75Q-B has no picture-by-picture. Two Steam Decks or other handhelds (e.g. WoW: Forever, which runs well on them) share the screen side by side, each about a 13.5 in letterboxed picture; audio usually from one source at a time. The PC's HDMI out can be one of the two sources. |
| Motherboard | Proposed | MSI Z270-A PRO (ATX) over the MSI Z170A Gaming M5 | Both candidates are ATX. Z270-A PRO: native 6th/7th gen support, 2x USB 3.0 + 2x USB 2.0 internal headers (4 + 4 ports), clean. Its CPU is unknown; move the i5-7600K over unless it holds an i7-6700K/7700K. Neither board has Wi-Fi. |
| Power supply | Proposed | EVGA SuperNOVA 650 G2 | Over the NEX750B: Super Flower Leadex, 80 Plus Gold, fully modular, ECO fan-stop mode (switch on the rear). 650 W covers the GTX 1080 + i5-7600K (roughly 300-350 W at full load). Use only the G2's own modular cables. |
| RAM | Open | Corsair 2x8 GB DDR4-3000 alone with XMP, or all four sticks (32 GB) set manually to DDR4-2400 15-17-17-35 at 1.35 V | Mixed kits default to DDR4-2133. 32 GB only pays off if two WoW clients run on the PC. Run MemTest86 if all four stay in. |
| Launcher / front-end | Decided | RetroBat | Decided Dec 11; installed and tested on the bench PC. Free. It installs and configures the emulators and their controller mappings itself. Cuphead comes in through its Steam scan; Slippi and World of Warcraft: Forever (Battle.net) each need a hand-made menu entry. Passed over: LaunchBox Big Box (paid, most polished, emulators configured by hand), Playnite (strongest for PC libraries), ES-DE (same menu family without the automation). Boot flow: auto-login a local account, start the front-end at login, notifications off. |
| Operating system | Decided | Windows 11 for now (Rufus install, unsupported-CPU bypass); SteamOS tabled | Per Will, Nov 23. The GTX 1080 gets Windows security drivers through Oct 2028 and games, Battle.net and anti-cheat run natively. See the SteamOS row for revisiting later. |
| SteamOS | Later | Revisit once SteamOS supports NVIDIA | Valve's NVIDIA work targets Turing and newer (GTX 16 / RTX 20 and up). NVIDIA's open kernel modules can't support Pascal, so the GTX 1080 probably won't be covered; switching would likely also mean a Radeon or a Turing-or-newer GeForce. |
| USB layout | Proposed | Picos, trackball, GC adapter, marquee LED on a 10-port powered hub; front USB direct to the motherboard |  |
| Audio | Decided | Start with two 4" full-range drivers; keep room for a sub in the design and add it later if wanted | Per Will, Nov 23. A 4" in a sealed box reaches lower than a 3" (the proposed DMA105-4 in about 2.8 L lands around 100 Hz before help from the counter and wall), so the sub becomes an upgrade, not a requirement. Buy a 2.1 amp board anyway: its sub output sits unused until a sub goes in, then it's a plug-in. Reserve a 5-8 L sub box envelope low in the bay (c06). |

## Controllers

4 of 32 done · 1 in progress · 18 waiting · 9 ready to start

### Design (4/13)

- [x] `k22` **Choose the panel material: steel + clear overlay, or clear acrylic** · _decision_
  Decided Nov 17: 1/4" transparent colored cast acrylic, laser cut at the makerspace.
- [ ] `k24` **Pick the trackball for the plate: U-Trak or Happ-style** · _ready, decision_
  No longer blocks CAD freeze (Dec 2): the trackball goes on a removable plate and can be picked when it's added. Size the plate opening and the depth under the panel for whichever you'd most likely use. Happ-style 3" fallback: about 139 x 139 mm on a plate, about 84 mm deep.
- [x] `k26` **Pick the button look: regular or clear** · _decision_
  Decided Nov 23: clear Seimitsu. Will preferred the feel and look of the PS-14-KN over the OBSN-30. Every button is a 30 mm PS-14-KN; colors set the roles (see Button colors).
- [x] `k28` **Order stage 1 fitment parts**
  One Focus Attack order, about $60: 2x JLF-TP-8YT, 1x Sanwa OBSN-30, 1x Seimitsu PS-14-KN, 1x LB-35. Coupons come from makerspace acrylic scrap. Lighting and aesthetic samples wait for stage 2.
- [x] `k25` **Model placeholder bodies for the panel parts in Onshape**
  Each part's geometry source is listed under Parts & BOM > Design staging. Draw from the listed dimensions now and check against the samples when they arrive; mark each part Modeled there.
- [ ] `k01` **Check U-Trak mounting on the trackball plate** · _waiting_ · waiting on `k31`
  Later, when the trackball goes in. U-Trak wants about 17 mm (19 mm max) under the bezel: stack spacer rings cut from offcuts under the plate, or make the plate thicker. Through-bolts with washers.
- [ ] `k31` **Design the removable trackball plate and blank cover** · _ready_
  Per Will, Dec 2: the trackball becomes a later add-on on its own removable plate in the center of the panel, like the front I/O modules. Starts with a blank cover. Size the opening for the trackball you'd most likely add (U-Trak: 82 mm cutout, 86 mm bezel, 3.2 in bolt pattern, about 2 in deep; Happ-style: about 139 x 139 mm, about 84 mm deep) and keep that depth clear under the panel. Room on the plate for the two click buttons keeps the whole trackball kit swappable.
- [ ] `k02` **Lay out the control panel** · _waiting_ · waiting on `k31`
  Model parametrically. One Vewlix 8-button cluster per player with the stick at its origin; copy it for P2 by a spacing variable (don't mirror: both players have the stick on the left). Variables: sheet thickness, kerf offset, 30 mm hole (every button is 30 mm), JLF shaft hole and bolt pattern (measure the sample), player spacing, front edge to stick, panel width/depth, the center opening for the removable trackball plate (k31), Start/Coin positions, and Menu/Exit somewhere hard to hit mid-game. Draw bezels at 34.5 mm. Sources: Slagcoin layout page (to-scale images, incl. 36.5 mm spacing versions at 300 PPI; mirror at mirrors.arcadecontrols.com/joystick/layout.html): insert as a scaled image in Onshape and trace. Cross-check against the Printables 190710 fight stick CAD. Slagcoin notes Vewlix's bottom index/middle pair sits closer than 36 mm, so check the Seimitsu lock ring clearance there with a test coupon.
- [ ] `k27` **Design the panel backlight: under-lit or edge-lit** · _waiting, decision_ · waiting on `k29`
  Under-lit: strip on the control box walls below the panel; no change to the panel. Edge-lit: strip against the panel edge so the engraving glows; needs a channel in the cabinet frame, so settle before the cabinet's final CAD.
- [ ] `k29` **Order stage 2 lighting and aesthetic samples** · _ready_
  Kori balltops already in hand (2, Nov 23). Still to get: the backlight strip and a tinted 1/4" acrylic sample. Feeds the backlight placement and sheet color.
- [ ] `k03` **Design the underside engraving** · _ready_
  Engraved on the back of the panel and read through the sheet, so mirror the art. Replaces printed art and an overlay.
- [ ] `k30` **Cut a full-size plywood test panel** · _waiting_ · waiting on `k02`
  Acrylic hole-fit coupons passed (Dec 2). Before the final cuts, cut one full-size test piece in plywood from the finished layout and check the outline, hole positions and spacing with the real sticks and buttons.
- [ ] `k04` **Export the panel DXF and cut it at the makerspace** · _waiting_ · waiting on `k02`, `k03`, `k30`
  All laser work on the Epilog Fusion Pro 48 (48 x 36 in bed): outline, button and stick holes, the trackball plate opening and its blank cover, mounting holes, underside engraving. Hole-fit coupons cut Dec 2 and all fits look good. Cut the full-size plywood test (k30) first.

### Front I/O (0/4)

- [ ] `k05` **Choose the GameCube adapter** · _ready, decision_
  Proposed: Mayflash W012 in Wii U mode. Works with Dolphin's native adapter support like the official one, and also has a PC mode.
- [ ] `k06` **Design the front I/O plate and player port modules** · _ready_
  Removable plate (laser-cut acrylic or printed) with every module bay the same size: P1-P4 (GameCube socket over USB-A, P1-P4 label) plus spare bays with blank fillers. Size the bay for the largest likely future module, e.g. HDMI + USB-C keystone couplers for a handheld dock. Modules print on the A1 Mini.
- [ ] `k07` **Print one module and test-fit a GC extension socket** · _waiting_ · waiting on `k06`, `k12`
  Check the socket can't push in when a plug is inserted, and pulls out cleanly.
- [ ] `k08` **Decide how the sticks give up XInput slots** · _ready, decision_
  The two Picos hold 2 of Windows' 4 XInput slots. Four modern pads plus the sticks is 6, so 4-pad games need the sticks out of the way.

### Order (0/4)

- [ ] `k09` **Order the clear buttons (balltops in hand)** · _in progress_
  Ordering now (Dec 2): 22 clear Seimitsu PS-14-KN. 8 yellow (top rows), 8 red (bottom rows), 6 smoke (Start x2, Coin x2, Menu, Exit). The two smoke trackball click buttons wait for the trackball plate. Balltops done (2x Kori in hand). Focus Attack caps each color at 16.
- [ ] `k10` **Order U-Trak trackball and USB adapter** · _ready_
  Later add-on (Dec 2): not needed for the panel build, since the trackball sits on its own removable plate. Out of stock at Ultimarc and Arcade Renovations as of Nov 17; sign up for restock alerts at both. Add Ultimarc's Extension Harness Pack (2.8 mm) and the two smoke click buttons when you order.
- [ ] `k11` **Order encoder boards and harnesses** · _ready_
  2x RP2040 Advanced Breakout Board (Focus Attack), 2x Paradise 20-pin harness, ground daisy chain, extra .110 wires.
- [ ] `k12` **Order GC adapter, 4 GC extension cables, 4 panel-mount USB-A** · _waiting_ · waiting on `k05`

### Build (0/5)

- [ ] `k13` **Update GP2040-CE on both boards** · _waiting_ · waiting on `k11`
  Boards ship pre-flashed. Set the pin map and XInput mode.
- [ ] `k14` **Bench-wire one player and test in Windows** · _waiting_ · waiting on `k13`
  Test on the breakout before the panel arrives.
- [ ] `k15` **Assemble the panel** · _waiting_ · waiting on `k04`, `k09`
  Acrylic panel, sticks, buttons, and the blank cover on the trackball plate.
- [ ] `k16` **Wire the harness and route USB to the hub** · _waiting_ · waiting on `k15`, `k14`
- [ ] `k17` **Install port modules; route GC to adapter and USB to PC** · _waiting_ · waiting on `k07`, `c14`

### Test (0/6)

- [ ] `k32` **Test Cuphead on the sticks, two players** · _waiting_ · waiting on `k16`, `p08`
  Primary goal. Cuphead should see each stick board as an XInput pad. Check move, jump, shoot, dash, EX, weapon switch and lock on the 8-button layout for both players.
- [ ] `k18` **Test four GameCube controllers in Slippi** · _waiting_ · waiting on `k17`, `p10`
  Set each port to GameCube Adapter for Wii U. Check the poll rate in the configure dialog.
- [ ] `k19` **Overclock adapter polling to 1000 Hz (optional)** · _waiting_ · waiting on `k18`
  Follow the Slippi adapter overclock guide.
- [ ] `k20` **Test 4-player split-screen with modern pads** · _waiting_ · waiting on `k08`, `k17`
- [ ] `k21` **Check P1/P2 stick order holds across reboots** · _waiting_ · waiting on `k16`
- [ ] `k33` **Map the panel to WoW: Forever's controller interface (stretch goal)** · _waiting_ · waiting on `k16`, `p16`
  Work out how one stick and 8 buttons per player, and later the trackball, cover movement, camera, targeting and abilities in battlegrounds, using the game's own controller interface.

### Controllers decisions

| Topic | State | Choice | Notes |
|---|---|---|---|
| Layout | Decided | 2 players, 8-button Vewlix-style, removable center trackball plate (trackball added later) |  |
| Panel build | Decided | 1/4" (6.35 mm) transparent colored cast acrylic, laser cut at the makerspace | Chosen over steel on Nov 17 for an N64-style clear look. One sheet, no overlay or printed art; graphics engraved on the underside. Sheet color still to pick. |
| Player spacing | Open | P1-P2 stick spacing, about 17-19 in in comparable builds | Sets panel width with the trackball between players. Settle with two people at the cardboard mockup. |
| Panel depth | Open | controlD is 380 mm now; trim to rest area + cluster + back row + margins (roughly 250-330 mm) | Will, Nov 23: 380 looks deeper than the layout needs. 380 came from the 12-16 in range for trackball panels, where the ball sits in front of the buttons; here it sits between players. What uses depth: rest area in front of the controls (common bartop regret is too little), the 8-button cluster (~90-110 mm), any back row of Start/Coin/Menu/Exit (~45-50 mm), screw margins (~15-20 mm). Before trimming: if the face sits at the panel's back edge, a shallower panel brings the 27" screen closer (desk norm ~600-800 mm eye to screen), so check eye-to-screen with hP and re-check the 15 deg tilt. Settle at the cardboard mockup with two players. |
| Panel mounting | Open | How the acrylic panel attaches and opens for wiring access | Screws are visible through a clear panel. Options: button-head screws into cleat inserts, or a hinged or lift-off panel. Use oversize holes for expansion. Changes the outline and hole set, so settle before CAD freeze. |
| Sticks | Decided | Sanwa JLF-TP-8YT | Two in hand (Nov 23). Balltop: translucent KDiT Kori to match the clear buttons; two in hand. |
| Buttons | Decided | Clear Seimitsu PS-14-KN 30 mm for every button (22 now, 2 trackball clicks later) + Kori balltops | Per Will, Nov 23, after the stage 1 samples arrived: he much prefers the feel and look of the clear Seimitsu over the Sanwa OBSN-30. No 24 mm buttons: one hole size, one part. The layout is already drawn at Seimitsu's 34.5 mm bezel. Seimitsu's thin black lock ring suits the 36.5 mm spacing. |
| Panel lighting | Decided | Ambient backlight under the clear panel; no per-button LEDs | Keeps the panel a laser-only job. Still open: under-lit vs edge-lit, and whether GP2040-CE's case LEDs drive the strip. |
| Button colors | Decided | All 30 mm clear Seimitsu: top row yellow, bottom row red, smoke for Start, Coin, Menu and Exit (8 + 8 + 6); two smoke trackball clicks come later with the trackball | Per Will, Nov 23: all 30 mm for simplicity, color tells the system buttons apart. Replaces the Neo Geo A-D bottom row and the brief orange top row. Dec 2: 22 buttons ordered now; the trackball clicks wait for the trackball plate. |
| Encoders | Decided | One Raspberry Pi Pico per player on GP2040-CE, XInput |  |
| Encoder board | Proposed | RP2040 Advanced Breakout Board (GP2040-CE) + Paradise 20-pin harness, one per player | Replaces a bare Pico + breakout: USB-C on board, plug-in harness, RGB LED port. |
| Trackball | Decided | Later add-on on a removable center plate; Ultimarc U-Trak 3" as a USB mouse preferred | Per Will, Dec 2: like the front I/O modules, the trackball gets its own plate in the center of the panel, with a blank cover until it's added. U-Trak out of stock at Ultimarc and Arcade Renovations as of Nov 17. Fallback: Happ-style 3" trackball on a plate. |
| GameCube ports | Proposed | Four front ports on extension cables into a Mayflash W012 (Wii U mode) | Moves GC support from 'later' into the build. |
| Modern pads | Proposed | Four front USB-A ports, one per player module |  |
| Wireless pads | Open | Xbox Wireless Adapter, optional |  |
| XInput slots | Open | Sticks hold 2 of 4 XInput slots; pick how to free them for 4-pad games | Options: GP2040-CE input-mode switch, a USB power switch on the Pico leads, or per-game Steam Input settings. |
| WoW on the arcade controls | Decided | Stretch goal: target World of Warcraft: Forever and map the panel to the game's own controller interface | Set Dec 11. The button mapping is not designed yet (k33). |
| Melee on the sticks | Later | HayBox firmware later |  |

## Bill of materials

### Cabinet ($500.00 to buy, $110.00 optional)

| ID | Part | Spec | Qty | Unit | Ext | Status | Stage | Source |
|---|---|---|---:|---:|---:|---|---|---|
| `b45` | Carcass panels | Plywood, 4x8 sheets (thickness TBD), cut on the makerspace ShopBot | 2 | $110.00 (Est.) | $220.00 | Buy | Not ordered |  |
| `b46` | Marquee | Clear cast acrylic 0.118", laser cut | 1 | $20.00 (Est.) | $20.00 | Buy | Not ordered | [sendcutsend.com](https://sendcutsend.com/materials/acrylic) |
| `b47` | Marquee art | Printed translite | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b48` | Marquee lighting | 5 V USB LED strip, white | 1 | $12.00 (Est.) | $12.00 | Buy | Not ordered |  |
| `b49` | Monitor bezel | Black acrylic 0.118" (or clear over art) | 1 | $35.00 (Est.) | $35.00 | Buy | Not ordered | [sendcutsend.com](https://sendcutsend.com/materials/acrylic) |
| `b50` | Monitor mount | VESA 100 pattern in plywood frame + M4 screws | 1 | $5.00 (Est.) | $5.00 | Buy | Not ordered |  |
| `b51` | T-molding | 1/2" T-molding, ~20 ft | 1 | $25.00 (Est.) | $25.00 | Optional | Not ordered |  |
| `b52` | Slot cutter bit | Router slot cutter for 1/2" T-molding | 1 | $25.00 (Est.) | $25.00 | Optional | Not ordered |  |
| `b53` | Cooling fans | 120 mm quiet PWM | 2 | $10.00 (Est.) | $20.00 | Buy | Not ordered |  |
| `b54` | Fan grilles / filters | 120 mm grille + dust filter | 2 | $5.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b55` | AC inlet | IEC C14 with switch + fuse | 1 | $10.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b56` | Power strip | Compact internal 4-outlet | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b57` | Rear door hardware | Hinges + magnetic catches or cam lock | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b58` | Control panel hinge / latch | Piano hinge or 2 hinges + 2 latches | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b59` | Threaded inserts | 1/4-20 or M5 inserts + machine screws | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b60` | Glue + wood screws | Wood glue + screws short enough not to break through | 1 | $15.00 (Est.) | $15.00 | Check | Not ordered |  |
| `b61` | Finish | Primer + paint, or clear coat | 1 | $40.00 (Est.) | $40.00 | Buy | Not ordered |  |
| `b62` | Side art | Printed vinyl | 1 | $60.00 (Est.) | $60.00 | Optional | Not ordered |  |
| `b63` | Rubber feet | Set of 4 | 1 | $8.00 (Est.) | $8.00 | Buy | Not ordered |  |
| `b64` | Cable management | Zip ties, adhesive mounts, clips | 1 | $10.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b65` | Mockup materials | Cardboard, hot glue, box cutter, 1:1 printed panel layout | 1 | $15.00 (Est.) | $15.00 | Buy | Not ordered |  |
| `b66` | Glue blocks | 3/4" square poplar or pine strip, ~16 ft | 1 | $20.00 (Est.) | $20.00 | Buy | Not ordered |  |
| `b67` | Base or wall mount | Depends on the rebuilt den | 1 | ? (Est.) | – | Future | Not ordered |  |

### Computer ($366.95 to buy, $25.00 optional)

| ID | Part | Spec | Qty | Unit | Ext | Status | Stage | Source |
|---|---|---|---:|---:|---:|---|---|---|
| `b28` | GPU | NVIDIA GTX 1080 | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b29` | CPU | Intel Core i5-7600K (4 cores / 4 threads, 3.8-4.2 GHz) | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b30` | Motherboard | MSI Z270-A PRO (ATX) | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b31` | CPU cooler | Cooler Master Hyper 212-class tower, 159 mm tall with fan | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b32` | RAM | DDR4: 2x8 GB Corsair 3000 + 2x8 GB G.Skill 2400 | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b33` | Storage | Spare SSD from your main PC (boot drive) | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b71` | Hard drive | Seagate Barracuda 2 TB HDD | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b34` | Power supply | EVGA SuperNOVA 650 G2 (80 Plus Gold, fully modular) | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b35` | Operating system | Windows 11 license | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b36` | Wi-Fi / Bluetooth | PCIe or USB adapter | 1 | $25.00 (Est.) | $25.00 | Optional | Not ordered |  |
| `b37` | Monitor | LG 27GS75Q-B: 27" 1440p IPS, 180 Hz, G-Sync Compatible, DP, VESA 100 | 1 | $199.99 | $199.99 | Buy | Not ordered | [bestbuy.com](https://www.bestbuy.com/site/6575404.p) |
| `b38` | DisplayPort cable | DP 1.2+, ~3 ft | 1 | $10.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b39` | USB hub | Powered USB 3.0 hub, 10-port, external PSU | 1 | $40.00 (Est.) | $40.00 | Buy | Not ordered |  |
| `b40` | Audio amp | ZK-TB21 2.1 amp board: 2x TPA3116D2, 50 W x2 + 100 W, DC 12-24 V, 3.5 mm AUX + Bluetooth, knobs for volume, bass, treble, sub level and sub frequency | 1 | $25.00 (Est.) | $25.00 | Buy | Not ordered |  |
| `b76` | Audio cables | 3.5 mm stereo cable (line-out to the ZK-TB21 AUX) + Molex-to-DC barrel adapter | 1 | $8.00 (Est.) | $8.00 | Buy | Not ordered |  |
| `b41` | Speakers | Dayton Audio DMA105-4: 4" aluminum-cone full-range, 4 Ω, 35 W RMS, ~90 dB (2.83 V), 70 Hz-20 kHz | 2 | $19.98 | $39.96 | Buy | Not ordered | [parts-express.com](https://www.parts-express.com/Dayton-Audio-DMA105-4-4-Dual-Magnet-Aluminum-Cone-Full-Range-Driver-4-Ohm-295-590) |
| `b73` | Subwoofer | 5.25" woofer / sub driver, 4 Ω | 1 | $35.00 (Est.) | $35.00 | Future | Not ordered |  |
| `b74` | Sub box and isolation | Ply or MDF offcuts, rubber isolation mounts, polyfill | 1 | $10.00 (Est.) | $10.00 | Future | Not ordered |  |
| `b42` | Speaker grilles | Hole pattern cut in the face beside the screen (sized for 4" drivers), or grille cloth | 2 | $5.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b75` | Speaker mounting boxes | Two sealed boxes for the 4" drivers (MDF, thin ply or printed), foam gasket tape, polyfill, speaker wire | 1 | $12.00 (Est.) | $12.00 | Buy | Not ordered |  |
| `b43` | Power button | 16-19 mm momentary metal pushbutton + lead | 1 | $12.00 (Est.) | $12.00 | Buy | Not ordered |  |
| `b44` | Motherboard mount | M3 brass standoffs + tray | 1 | $10.00 (Est.) | $10.00 | Buy | Not ordered |  |
| `b72` | Bench supplies | Thermal paste, 90%+ isopropyl + lint-free wipes, SATA data cable, 8 GB+ USB drive | 1 | $15.00 (Est.) | $15.00 | Check | Not ordered |  |

### Control panel ($393.20 to buy, $19.95 optional)

| ID | Part | Spec | Qty | Unit | Ext | Status | Stage | Source |
|---|---|---|---:|---:|---:|---|---|---|
| `b01` | Joystick | Sanwa JLF-TP-8YT (JLF-P1 mounting plate included) | 2 | $24.75 | $49.50 | Buy | On hand | [focusattack.com](https://focusattack.com/sanwa-jlf-tp-8yt-joystick-precursor-to-jlx-tp-8yt/) |
| `b02` | Balltop | KDiT Kori hollow balltop, translucent (35 mm) | 2 | $4.95 | $9.90 | Buy | On hand | [focusattack.com](https://focusattack.com/kori-35mm-hollow-balltop-yellow) |
| `b03` | Buttons, bottom row | Seimitsu PS-14-KN translucent red screw-in (bottom row, x2 players) | 8 | $4.25 | $34.00 | Buy | Ordered | [paradisearcadeshop.com](https://paradisearcadeshop.com/a/p/products/seimitsu-ps-14-kn-30-mm-screw-in-button-clear-red) |
| `b04` | Buttons, top row | Seimitsu PS-14-KN translucent yellow screw-in (top row, x2 players) | 8 | $4.25 | $34.00 | Buy | Ordered |  |
| `b05` | Start / Coin buttons | Seimitsu PS-14-KN smoke screw-in (30 mm) | 4 | $4.25 | $17.00 | Buy | Ordered | [focusattack.com](https://focusattack.com/seimitsu-ps-14-kn-30mm-screw-button-smoke/) |
| `b06` | Utility buttons | Seimitsu PS-14-KN smoke screw-in (30 mm) | 2 | $4.25 | $8.50 | Buy | Ordered | [focusattack.com](https://focusattack.com/seimitsu-ps-14-kn-30mm-screw-button-smoke/) |
| `b07` | Trackball | Ultimarc U-Trak 3" (blue, red, white or pearl) | 1 | $79.00 | $79.00 | Future | Not ordered | [ultimarc.com](https://www.ultimarc.com/trackballs-and-spinners/trackballs/u-trak/) |
| `b79` | Trackball plate + blank cover | Removable center plate, blank cover until the trackball is added | 1 | $0.00 | $0.00 | Have | Not ordered |  |
| `b08` | Trackball USB adapter | Ultimarc U-Trak USB adapter | 1 | $16.00 | $16.00 | Future | Not ordered | [arcaderenovations.com](https://www.arcaderenovations.com/utrak-usb-kit.html) |
| `b09` | Trackball lighting | U-Trak RGB LED panel kit (controller + 12 V PSU) | 1 | $19.95 | $19.95 | Optional | Not ordered | [arcaderenovations.com](https://arcaderenovations.com/utrak-trackball-red.html) |
| `b77` | Trackball click buttons | Seimitsu PS-14-KN smoke screw-in (30 mm) | 2 | $4.25 | $8.50 | Future | Not ordered | [focusattack.com](https://focusattack.com/seimitsu-ps-14-kn-30mm-screw-button-smoke/) |
| `b78` | Trackball button wires | Ultimarc Extension Harness Pack, 10 wires, 2.8 mm connectors | 1 | $13.00 | $13.00 | Future | Not ordered | [ultimarc.com](https://www.ultimarc.com/output/led-and-output-controller-accessories/extension-harness-pack/) |
| `b10` | Encoder board | RP2040 Advanced Breakout Board v5.6E (GP2040-CE) | 2 | $34.95 | $69.90 | Buy | Not ordered | [focusattack.com](https://focusattack.com/gp2040-ce-v5-6e-usb-b-usb-c-open-source-multi-console-fight-board) |
| `b11` | Wiring harness | Paradise 20-pin .100/.110 fight stick harness | 2 | $14.95 | $29.90 | Buy | Not ordered | [paradisearcadeshop.com](https://paradisearcadeshop.com/collections/sanwa/products/20-pin-100-110-fight-stick-harness) |
| `b12` | Ground daisy chain | 30 x .110" quick connects | 1 | $4.50 | $4.50 | Buy | Not ordered | [paradisearcadeshop.com](https://paradisearcadeshop.com/products/30-connection-black-daisy-chain-110) |
| `b13` | Extra button wires | Paradise 10-wire rainbow pack, .110" double-ended, 1 m | 1 | $7.50 | $7.50 | Buy | Not ordered |  |
| `b14` | USB cables | USB-C to USB-A, about 1 ft | 2 | $6.00 (Est.) | $12.00 | Buy | Not ordered |  |
| `b15` | Control panel (acrylic) | 1/4" transparent colored cast acrylic, 24 x 48 in sheet | 1 | $82.50 | $82.50 | Buy | Not ordered | [eplastics.com](https://www.eplastics.com/plexiglass/acrylic-sheets/transparent-colors) |
| `b16` | Panel mounting hardware | Pan-head screws + washers into the cabinet cleats | 1 | $6.00 (Est.) | $6.00 | Buy | Not ordered |  |
| `b17` | Panel graphics | Laser engraved on the underside of the panel | 1 | $0.00 (Est.) | $0.00 | Have | On hand |  |
| `b18` | Joystick hardware | M4 x 16 mm button-head screws + washers + nylock nuts (8 sets) | 1 | $8.00 (Est.) | $8.00 | Buy | Not ordered |  |
| `b19` | Trackball hardware | Spacer rings cut from panel offcuts + machine screws | 1 | $6.00 (Est.) | $6.00 | Future | Not ordered |  |
| `b69` | Trackball fallback (option) | RetroArcade.us 3" USB/PS2 trackball, white ball | 1 | $60.90 | $60.90 | Future | Not ordered | [shop.hollandcomputers.com](https://shop.hollandcomputers.com/product/arcade-game-3-inch-trackball-with-usb-and-ps2-interface-with-white-ball/) |
| `b70` | Panel backlight | 5 V addressable LED strip (WS2812-type) + PSU power lead | 1 | $20.00 (Est.) | $20.00 | Buy | Not ordered |  |

### Front I/O ($78.99 to buy, $25.00 optional)

| ID | Part | Spec | Qty | Unit | Ext | Status | Stage | Source |
|---|---|---|---:|---:|---:|---|---|---|
| `b20` | GameCube adapter | Mayflash W012 4-port, set to Wii U mode | 1 | $18.99 | $18.99 | Buy | Not ordered | [walmart.com](https://www.walmart.com/c/kp/gamecube-mayflash) |
| `b21` | GameCube extension cables | GC controller extension, ~6 ft | 4 | $7.00 (Est.) | $28.00 | Buy | Not ordered |  |
| `b22` | Front USB ports | Panel-mount USB-A extension, screw-mount, 1-2 ft | 4 | $6.00 (Est.) | $24.00 | Buy | Not ordered |  |
| `b23` | Port module hardware | M3 heat-set inserts + screws | 1 | $8.00 (Est.) | $8.00 | Buy | Not ordered |  |
| `b24` | Port module filament | PETG, black | 1 | $0.00 | $0.00 | Have | On hand |  |
| `b25` | GameCube controllers | Official or well-reviewed third-party | 4 | ? (Est.) | – | Check | Not ordered |  |
| `b26` | Wireless pad receiver | Xbox Wireless Adapter for Windows | 1 | $25.00 (Est.) | $25.00 | Optional | Not ordered |  |
| `b27` | Melee firmware for sticks | HayBox on the Picos (GameCube protocol) | 1 | $0.00 (Est.) | $0.00 | Future | Not ordered |  |

### Design data

- `b01` **Joystick**: JLF-P1 plate 95 x 53 x 1.6 mm. Plate to ball top 66.7 mm; overall height 103.6 mm, so about 37 mm hangs below the plate. M4 screws hold the plate.
- `b02` **Balltop**: 35 mm hollow translucent ball; screws onto the JLF shaft.
- `b03` **Buttons, bottom row**: 30 mm hole, fits 1/4" acrylic. Bezel 34.5 mm; about 32.5 mm deep below the panel. Thin black lock ring.
- `b04` **Buttons, top row**: Same as the bottom row.
- `b05` **Start / Coin buttons**: 30 mm hole, same as the game buttons.
- `b06` **Utility buttons**: 30 mm hole. Place where they're hard to hit mid-game (corner or top edge).
- `b07` **Trackball**: 3" ball. Cutout 82 mm without bezel, about 86 mm with the trim bezel (a 90 mm hole saw also works). Mounting holes on 3.2" spacing. Panel up to 19 mm; 17 mm is optimum with the bezel. About 2" deep below the panel.
- `b79` **Trackball plate + blank cover**: Opening sized for the likely trackball (U-Trak 86 mm bezel; Happ-style about 139 x 139 mm).
- `b77` **Trackball click buttons**: 30 mm hole, one each side of the trackball.
- `b10` **Encoder board**: Same footprint and connector layout as a Brook fighting board; 20-pin harness header.
- `b15` **Control panel (acrylic)**: Nominal 6.35 mm; cast varies about +/-10%, so 5.7-7.0 mm. Screw-in buttons (OBSN up to 8 mm, Seimitsu KN/DNK) fit as is; snap-ins (OBSF/OBSC, 2-3.9 mm) need underside pockets. Epilog Fusion Pro 48 bed is 48 x 36 in.
- `b69` **Trackball fallback (option)**: Happ-style housing about 139 x 139 x 84 mm deep, mounted on a plate.
- `b70` **Panel backlight**: Under-lit: mount on the control box walls, aimed across the underside. Edge-lit: needs a channel in the cabinet frame against the panel edge.
- `b37` **Monitor**: LG spec without stand: 613.5 x 371.6 x 51.3 mm (W x H x D). Retailers list 614.7 x 370.8 x 50.8, which is just 24.2 x 14.6 x 2.0 in converted. Picture about 597 x 336 mm. Side bezels are thin (~8 mm); the top and bottom share ~36 mm, so the picture likely isn't centered vertically in the body. VESA 100.
- `b41` **Speakers**: Square flange 104.1 x 104.1 mm, cutout about 98.4 mm (3.875"), depth 47.2 mm, 4 holes on a 127 mm circle. Bay: about 125 mm clear beside the monitor body, so box walls up to about 12 mm still clear the basket. Verify the cutout on the real driver.
- `b73` **Subwoofer**: Sealed box about 5-8 L.

## Control panel design staging

### Stage 1: mechanical fitment

| ID | Part | Role | Buy | CAD source | Stage |
|---|---|---|---|---|---|
| `s01` | Sanwa JLF-TP-8YT joystick | Stick, decided | 2 x $24.75 (Focus Attack) | [Community model](https://www.printables.com/model/190710-open-source-8-button-fight-stick-for-sanwa-parts) | In hand |
| `s02` | Sanwa OBSN-30 | 30 mm button, regular option | 1 x $3.25 (Focus Attack) | [Community model](https://makerworld.com/models/1530382) | In hand |
| `s03` | Seimitsu PS-14-KN | 30 mm button, clear option (chosen Nov 23) | 1 x $4.25 (Focus Attack) | [Spec only](https://paradisearcadeshop.com/collections/joystick-ball-tops-bat-tops/products/seimitsu-ps-14-kn-30-mm-screw-in-button-clear-red) | In hand |
| `s06` | Sanwa LB-35 balltop | Stand-in balltop for the mockup (look now Kori) | 1 x $2.75 (Focus Attack) | Simple shape | In hand |
| `s08` | RP2040 Advanced Breakout Board v5.6E | Encoder board, under the panel | Not needed to cut the panel; buy with the build order | [Open hardware](https://www.github.com/OpenStickCommunity/Hardware/blob/main/Boards/GP2040-CE%20Official%20Boards/RP2040%20Advanced%20Breakout%20Board/RP2040%20Advanced%20Breakout%20Board%20-%20Passthrough/README.md) | Not ordered / to model |
| `s11` | 1/4" acrylic scrap for test coupons | Hole-fit coupons: cut Dec 2, all fits look good | Free (Makerspace scrap) | Not needed | Modeled |
| `s12` | Ultimarc U-Trak 3" trackball | Trackball, later add-on on a removable center plate | Out of stock; model it from the drawing. Not needed for the first panel cut (Dec 2). | [Maker drawing](https://www.ultimarc.com/trackballs-and-spinners/trackballs/u-trak/) | Not ordered / to model |

### Stage 2: lighting and aesthetics

| ID | Part | Role | Buy | CAD source | Stage |
|---|---|---|---|---|---|
| `s07` | KDiT Kori hollow balltop | Balltop, decided (clear look) | 2 x $4.95 (Focus Attack) | Simple shape | In hand |
| `s10` | Panel backlight strip | Ambient backlight | 1 x $20.00 (Other) | Simple shape | Not ordered / to model |
| `s13` | Tinted 1/4" acrylic sample | Color and light test | 1 x $20.00 (Other) | Not needed | Not ordered / to model |
