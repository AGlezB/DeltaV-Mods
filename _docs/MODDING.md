# ΔV: Rings of Saturn mods - for modders

For those who read or change the code: how the repository is laid out, how the game loads a mod and how these mods
hook in, packaging and releasing, the users' wiki and the conventions they follow. The mods themselves, and how to
install them, are in the [README](../README.md); the game's terms, in [GLOSSARY.md](GLOSSARY.md); how the game works
behind them, in [GAME.md](GAME.md); every random event of the rings, in [EVENTS.md](EVENTS.md); what wins and loses
each faction's goodwill, and what else each one offers, in [FACTIONS.md](FACTIONS.md); the test harness, in
[`_tests/README.md`](../_tests/README.md).

## The repository

The mods are written in GDScript for the game's engine, Godot 3. Each top-level folder not starting with `_` or `.` is
one independent mod and ships as one zip. There is no build system: `package.ps1` builds a mod's release zip, and
`release.ps1`, run by `.github\workflows\release.yml` on every push to `main`, publishes the mods' new versions as
GitHub Releases (see [Packaging and releasing](#packaging-and-releasing)), `_docs\` holds the repository's docs (this
file, `GLOSSARY.md`, `GAME.md`, `EVENTS.md` and `FACTIONS.md`; the README stays at the root), `_tests\` is a test
harness for most mods (see [Testing](#testing)), `_bench\` simulates the nanodrones at work to tune DroneAltPriorities
(see [The drone bench](#the-drone-bench)), and `_wiki\` is the users' wiki, checked by `wiki.ps1`, published by
`.github\workflows\wiki.yml`, with its screenshots of the station, the OMS and the HUD taken by `_shots\shots.ps1` (see
[The users' wiki](#the-users-wiki)). The source has been in git since 14 Nov 2026, and `.gitignore` keeps out every zip,
so the versions released before that exist only as release zips. Later changes are in the git history and, from 1.0.0
on, in each mod's `CHANGES.md`.

## Folders outside the repo

The folders outside the repo differ per machine, so they are set in `paths.local.psd1` at the repo root, which is
git-ignored: copy `paths.example.psd1` to it and set yours. These docs name them by its keys: `TempDir\gdre` means
the `gdre` folder under `TempDir`. `_tests\run.ps1`, `package.ps1`, `release.ps1`, `wiki.ps1`, `_shots\shots.ps1`,
`_bench\bench.ps1` and `_bench\analyze.ps1` read the file, and in PowerShell
`$paths = Import-PowerShellDataFile .\paths.local.psd1` (from the repo root) gives `$paths.GameDir` and the others.
Never write their values into a committed file.

| Key or path | What |
|---|---|
| `GameDir` | The game (`Delta-V.exe`, `mods\`) |
| `TempDir\gdre\Delta-V-<version>\` | The decompiled game, one folder per game version (1.91.61, 1.92.5 and 1.93.1 so far) |
| `GodotDir` | Godot 3.6 (the game's engine) and GDRE Tools 2.7.4 |
| `TempDir` | Generated and temporary files: zips being packaged, test runs, the wiki's screenshot runs (`shots\`); never the repo |

The decompiled game is where the `res://` paths the mods extend resolve (`res://ModLoader.gd`,
`res://ships/modules/DockingArm.gd`, …). **Always read and test against the newest version there.** After a game
update, decompile it next to the older versions:
`gdre_tools.exe --recover="<GameDir>\Delta-V.pck" --output="<TempDir>\gdre\Delta-V-<version>"`. The harness takes the
newest folder by itself (by version number) and warns when `_tests\harness\vp_data.gd` was checked against another
version (`CHECKED_AGAINST`): then re-check the values it cites and update that constant.

## How the game loads a mod (`res://ModLoader.gd`, an autoload)

- Only with `--enable-mods`. **Every file** in `mods\` is mounted with `load_resource_pack(path, true)`, replacing
  game files at the same path. Two versions of one mod both load, and their `ModMain.gd` runs twice.
- Every zip entry whose file name starts with `modmain` and ends in `.gd` (case-insensitive) is loaded as
  `"res://" + <entry path>`. So the mod folder name, the zip root and every `res://<ModName>/…` path in the code
  must match.
- `ModMain` scripts run sorted by an optional `const MOD_PRIORITY` (default 0, ascending), then by path. Each is
  created with `new(modLoader)` and added as a child of the `ModLoader` node, so its `_ready` runs once the tree is up.
- All of this happens in `ModLoader`'s `_init`, while the engine creates the autoloads and before it loads the main
  scene (`Boot.tscn`). An extension installed from a `ModMain`'s `_init` therefore applies even to the boot scene
  (BootSkipLogos relies on it; the `boot` suite checks it). Autoloads after `ModLoader` in the game's
  `project.godot` (`Settings`, `Loader`, `CurrentGame`, …) are still null at that point. The engine creates them
  afterwards from their script paths, so an extension of one of their scripts installed then applies to the autoload
  itself (TransponderAltCodes extends `CurrentGame.gd`, HideStarfield and LidarLouderPing `Settings.gd`; their
  throwaway instances are safe because the game's scripts have no `_init` and no initializer that needs another
  autoload).
- `modLoader.installScriptExtension(path)` loads the child script, makes **one throwaway instance** of it (its
  `_init` runs with no scene or ship), then `take_over_path`s the parent's path: everything loaded afterwards gets
  the child. A second mod extending the same game script extends the first mod's extension. The throwaway instance
  is never freed, and it is what keeps the child script alive: freed, the script goes too and later loads get the
  game's script back (tried in the harness).
- Installing an extension from `_init` also loads, there and then, its parent script and whatever that script
  preloads (scenes, and the scripts their nodes hold), and the child's own preloads: all of it before the mods after it
  in path order install theirs. A scene loaded then keeps the scripts it was loaded with, so a later extension of one
  of them misses it. `ships/Shipyard.gd` preloads every ship scene: extending it would make every ship miss the later
  mods' extensions of ship scripts (CombatSimulator `WeaponSlot.gd` and `PDT.gd`, DerelictPatientCrew `ship-ctrl.gd`,
  DiveSkipTransit `ship-ctrl.gd`,
  DiveDisableAdrenalineBooster `CabinLight.gd`, DroneAltPriorities `Hud.gd`, GeologyByMass `ship-ctrl.gd`, `Hud.gd`,
  and `ProcessedCargoManifest.gd` and `MineralMark.gd`, on the HUD's displays, LidarContactCallout `Hud.gd`,
  LidarLouderPing `LIDAR.gd`,
  MassDriverLeadAim `PDT.gd`, TurretLockableFacing `PDT.gd` and `SystemList.gd`, WeaponMaxPowerSwitch `ship-ctrl.gd`
  and `SystemList.gd`).
  That is why CombatSimulator has no Shipyard extension; none of the game scripts the mods extend preloads a ship
  scene. ArmAltPullBehavior, first in path order, loads `ships/ship-ctrl.gd` that way, with the two scenes it preloads
  (`sfx/WeldingSparks.tscn`, `ships/modules/EVAflight.tscn`), whose scripts no mod extends (an extension of one of
  them would miss those scenes).
- `Mod.manifest` is not read by the game's loader.
- The loader also has `addTranslationsFromCSV`, `appendNodeInScene` and `saveScene` (unused so far; the harness's
  loader offers `addTranslationsFromCSV` too). **`addTranslationsFromCSV` reads nothing from a mod's zip**: a file in
  a zip reports its end before the first read (`eof_reached()` is true right after `open`, false after one `get_8()`),
  and `get_csv_line` checks for the end before reading (found in the harness's Godot 3.6). A mod's texts go in a
  `i18n/<locale>.po` loaded with `TranslationServer.add_translation(load(...))`, as the game loads its own `.po` files
  (LidarLouderPing).

## The two ways these mods hook in

1. **Script extension**: each extension file `extends "res://<game script>"`, and `ModMain.gd`'s `_init` only calls
   `installScriptExtension("res://<ModName>/<file>")` for each, in the order below (for the mods that extend
   `CurrentGame.gd`, before the engine creates the autoload), and, in a mod with texts of its own, loads its
   `i18n/en.po` (see [How the game loads a mod](#how-the-game-loads-a-mod-resmodloadergd-an-autoload)). The mods, each
   file → the game script it extends:
   - ArmAltPullBehavior: `Code.gd` → `ships/modules/DockingArm.gd`; `Ship.gd` → `ships/ship-ctrl.gd` (every ship's
     script, whose flight computer turns the player's ship no faster than its arms can hold their targets through).
   - ArmAltTargetSelection: `Code.gd` → `ships/modules/DockingArm.gd`; `DronePlant.gd` → `weapons/drone-plant.gd`. The
     second is a workaround for a game bug: it stops the maintenance drones holding the ship they repair, which kept the
     arm off it (GAME.md [Nanodrones](GAME.md#nanodrones)). It goes once the game fixes the bug.
   - AstrogationConditionalAutopilot: `Code.gd` → `hud/AstrogatorPanel.gd` (the OMS *Astrogator* tab, whose
     *Use autopilot* switch it sets at every destination the tab picks).
   - BootSkipLogos: `Code.gd` → `Boot.gd`.
   - CombatSimulator: `CurrentGame.gd` → `CurrentGame.gd` (the autoload, which holds the running arena and keeps what
     its ships do out of the save); `Code.gd` → `enceladus/Enceladus.gd` (the station, where Shift+Click on the
     simulator's buttons, or Shift plus its key, or their gamepad twins, opens its dialog, and *Start* runs its arena, a
     layer of the station's); `PauseMenu.gd` → `PauseLayer.gd` (the pause menu, whose station copy opens over the arena
     during a run, without its background and save buttons, with *End simulation*); `Hardpoint.gd` →
     `ships/WeaponSlot.gd` and `Turret.gd` → `ships/modules/PDT.gd` (the hardpoints and turrets, for its disabled
     weapons); `HudRingMap.gd` → `hud/Video.gd`, `HudGravimetric.gd` → `hud/GravimetricReadout.gd` and `MassDriver.gd`
     → `weapons/massdriver.gd` (the HUD's ring map, its gravimetric readout and the mass driver's reload sound, which the
     game keeps for a ship in the rings).
   - CrewCheapHireNotifier: `Code.gd` → `enceladus/EnceladusMenu.gd` (the *Crew* entry, and the titles of the Crew
     screen's tabs, which it marks with the entry; it also adds its settings screen to the station's right-hand screens,
     the children of `enceladus/HidingMarginContainer.gd`, copying the *Tuning* screen's frame and behaving like the
     game's screens); `HireScreen.gd` → `enceladus/HireableCrew.gd` (the *Hire* screen); `YourCrewScreen.gd` →
     `enceladus/CurrentCrewManagement.gd` (*Your Crew*, where its *Mentor hiring* marks each job's mentor, and the crew
     beyond a job's limit get a badge).
   - CrewPerfectSort: `HireableCrewSorted.gd` → `enceladus/HireableCrew.gd`; `CurrentCrewManagementSorted.gd` →
     `enceladus/CurrentCrewManagement.gd`; `EvaCrewSorted.gd` → `CurrentGame.gd` (the autoload, which picks the crew a
     derelict's conversation offers for an EVA).
   - DealerNotifier: `Code.gd` → `enceladus/EnceladusMenu.gd` (the *Dealer* entry's mark and Shift+Click, its settings
     screen copying the *Dealer* screen's frame); `DealerScreen.gd` → `enceladus/Dealer.gd` (the *Dealer* screen, whose
     refreshes tell it the stock).
   - DerelictPatientCrew: `Code.gd` → `ships/ship-ctrl.gd` (every ship's script, which runs an NPC ship's side of a
     conversation: when a derelict's question gets no answer, the derelict asks it again).
   - DiveDisableAdrenalineBooster: `Code.gd` → `ships/CabinLight.gd`.
   - DiveSkipTransit: `Code.gd` → `Game.gd` (the ring scene's cutscenes, and the notices its notification panel still
     had to show when it goes to the station); `Station.gd` → `enceladus/Enceladus.gd` (the station's fade-in and
     launch sequence, and its notification panel, which shows those notices); `StationMenu.gd` →
     `enceladus/EnceladusMenu.gd` (Shift+Click on the dive entry opens its settings screen, as CrewCheapHireNotifier's
     *Crew* entry does); `Ship.gd` → `ships/ship-ctrl.gd` (astrogation).
   - DroneAltPriorities: `Code.gd` → `weapons/drone-plant.gd` (the nanodrone plants' choice of target); `OmsScreen.gd`
     → `hud/Hud.gd` (its OMS tab, on a ship with tug or haul drones, added after the *Geologist* tab as GeologyByMass
     adds its own).
   - GeologyByMass: `Code.gd` → `ships/ship-ctrl.gd` (the rule every row of the *Geologist* tab is judged by,
     `isValidMineralTarget`, with the chunks its Refueling mode lets through to refill the remass tank; the minerals it
     switches off in its tab when their ore comes into a full storage, from `addProcessedCargo`, or as a chunk comes
     into the hold, from `processEnteringCargoBay`, and back on once there is room, with its Iron rule, from
     `_physics_process`; and its switch that puts every mineral's switch in its tab back to its default when the
     player's ship is built for a dive, from `_ready`); `OmsScreen.gd` → `hud/Hud.gd` (its OMS tab, added right after
     the *Geologist* tab from `instance()`); `GeologistTab.gd` → `hud/SystemMineralList.gd` (the *Geologist* tab's
     rows, whose mineral switches and Minimum values it disables and dims while its switch is on and its *Bypass mode*
     off); `CargoManifest.gd` → `hud/trtl/ProcessedCargoManifest.gd` (the processed cargo list on the HUD's displays
     and in the OMS, whose full cargo alarm it skips for the minerals switched off in its tab); `InfoBox.gd` →
     `hud/MineralMark.gd` (the info box by each identified chunk, whose value it shows along with the kg in a box made
     while its switch is on and its *Bypass mode* off, playing its own copy of the box's `PopIn`, and which it colours
     by how much of the chunk would be wasted, and by the iron its Iron rule has switched off, while its Refueling mode
     counts the chunk as fuel).
   - HideStarfield: `Code.gd` → `sfx/GalaxyBackground.gd` (the starry sky, which it hides while its switch is on);
     `GameSettings.gd` → `Settings.gd` (the autoload, whose `cfg` gets the mod's entry before the game loads it from
     the file); `SettingsScreen.gd` → `menu/SettingsLayer.gd` (the game's Settings screen, whose *Accessibility* tab
     gets the switch, a copy of the game's *Reduce Flickering*).
   - LidarContactCallout: `Code.gd` → `hud/Hud.gd` (the player's HUD in a dive or a simulator, whose comms line it
     adds its callouts to, as `gotMessage` adds the game's lines).
   - LidarLouderPing: `Code.gd` → `hud/LIDAR.gd` (the LIDAR's ping, which it moves to a bus of its own with the
     boost); `GameSettings.gd` → `Settings.gd` (the autoload, whose `cfg` gets the mod's entry before the game loads it
     from the file); `SettingsScreen.gd` → `menu/SettingsLayer.gd` (the game's Settings screen, whose *Accessibility*
     tab gets the slider, a copy of the game's *Double-press sensitivity* row, above the DLC's box).
   - MarketAdvisor: `Code.gd` → `enceladus/MineralMarket.gd` (the *Mineral Market*: the row of advice and the *Trade*
     button at its bottom, which trades through the market's own slider rows, the row under your cash in its header with
     what the ore it bought would sell for today, and Shift+Click on the *Trade* button, even disabled, opening its
     settings screen in the market's place, which copies the *Mineral Market*'s frame and the *Tuning* screen's
     description window); `StationMenu.gd` → `enceladus/EnceladusMenu.gd` (the alert mark on the *Mineral Market* entry,
     which a setting switches off; the entry's Shift+Click is left free).
   - MassDriverLeadAim: `Code.gd` → `ships/modules/PDT.gd` (the gimballed mounts, of which it changes those whose
     weapon is a mass driver, on every ship: their aim, through `aimOffset` from `getTarget` to the end of that physics
     frame, their target choice and their safety traces).
   - ServiceNotifier: `Code.gd` → `enceladus/EnceladusMenu.gd` (the alert mark on the *Services* entry, from the game's
     own rows of the *Services* screen, and Shift+Click on it opening its settings screen, which copies the *Services*
     screen's frame and the *Tuning* screen's description window).
   - ShipCopyPaste: `Code.gd` → `enceladus/SystemBuyUI.gd` (the *Fleet* screen's entries, whose buttons it also sets
     closer together; it prices through the *Equipment* screen's items).
   - ShipRepairAdvisor: `Code.gd` → `enceladus/Repairs.gd` (the *Repairs* screen: the row at its bottom, with the
     *Repair* button, which presses the screen's own *Fix* and *Replace*, its table, and the *Park* button, which also
     buys through the *Equipment* screen's items, after its confirmation; Shift+Click on *Repair*, or its gamepad twin,
     opening its settings screen in the *Repairs* screen's place, which copies the *Repairs* screen's frame and the
     *Tuning* screen's description window).
   - ShipSaleAdvisor: `Code.gd` → `enceladus/SystemBuyUI.gd` (the *Fleet* screen's entries: *Sell*'s offer to prepare
     the ship first and its dialog, priced through the *Equipment* screen's items and the *Repairs* screen's rules;
     Shift+Click on *Sell*, or its gamepad twin, opening its settings screen among the station's screens, which copies
     the *Fleet* screen's frame and the *Tuning* screen's description window; and a note at the bottom of the *Fleet*
     screen).
   - TransponderAltCodes: `Code.gd` → `CurrentGame.gd` (the autoload, where the game makes transponder codes, with a
     `node_added` handler, as the observers below have, for the objects whose code is built from a ship's);
     `NewGamePlusScreen.gd` → `menu/NewGamePlus.gd` (the *New Game Options* screen).
   - TurretLockableFacing: `Code.gd` → `ships/modules/PDT.gd` (the gimballed mounts, of which it changes only the
     turrets of the player's ship, while its facing lock is on); `MechanicTab.gd` → `hud/SystemList.gd` (the OMS
     *Mechanic* tab's list: the facing lock's row, last, and its key, an input action of the mod's own that `ModMain.gd`
     adds).
   - WeaponMaxPowerSwitch: `Code.gd` → `ships/ship-ctrl.gd` (every ship's script, through which every system reads its
     *Tuning*, `getTunedValue`: the switch, and the cabin light's colour); `MechanicTab.gd` → `hud/SystemList.gd` (the
     OMS *Mechanic* tab's list: the switch's row, first, and its key, an input action of the mod's own that `ModMain.gd`
     adds).

   Rules that let mods stack on the same script (the arm mods' headers sum them up):
   - Never call the parent's `_ready`, `_process`, `_physics_process` or `_notification`. Godot 3 runs them at every
     level of the script chain by itself: `_ready` base first (so `ship` etc. are set), `_process`,
     `_physics_process` and `_notification` child first.
   - Ordinary functions are not chained: call the parent with `.name()`, and fall through to it where the mod does
     not apply (`if not _targeting: return .switchTarget()`).
   - Gate the change on a condition (`systemName == "SYSTEM_SALVAGE_ARM" and ship != null`,
     `ship.isPlayerControlled()`), so the script's other users are untouched.
   - New members and helpers start with `_`, have unique names, and are listed in the README's For modders section.
2. **Scene-tree observer**: CrewHighlightJobAndSalary (`enceladus/CrewBio.gd`), ShipHighlightTypeAndPrice and
   ShipSortByTypeAndPrice (`enceladus/SystemBuyUI.gd`). No game script is changed: `ModMain.gd` adds a node with
   `Code.gd` (`add_child(preload("res://<ModName>/Code.gd").new())` in its `_init`), whose `_ready` connects the
   tree's `node_added`, matches `node.get_script().resource_path`, `yield`s a 0.3 s timer (entries fill their labels
   after entering the tree) and re-checks `is_instance_valid`. Entries get re-added (the dealer does it every hour),
   so handlers must be idempotent (`is_connected` checks, cached copies). Shared resources such as the game's fonts
   are duplicated, never edited; rows are hidden with `self_modulate` alpha 0, not `visible`, which the game toggles.
   HudHideLabels (the titles of the `hud/Display-*.tscn` screens) matches a Label's `text` instead of a script, and
   acts at once without the yield: `node_added` runs before any `_ready` of the new subtree, so the LIDAR's title
   (`hud/HardwareLabel.gd`, renamed in `_ready`) still holds its key.

## Cross-mod dependencies

- ArmAltPullBehavior and ArmAltTargetSelection both extend `DockingArm.gd` and both override `_ready` and
  `_physics_process`. `ModMain` scripts run in path order, so the chain is game ← ArmAltPullBehavior ←
  ArmAltTargetSelection. Their member names must stay distinct, and both find the intake the same way (grinder
  rotors / excavator claws via `ship.hasSystem`, the claws kept per excavator: `_clawsOf`, `_targetingClawsOf`): change
  `_entry` and `_intakePosition` together.
- ArmAltTargetSelection (`DronePlant.gd`, its workaround) and DroneAltPriorities (`Code.gd`) both extend
  `weapons/drone-plant.gd`. By path the chain is game ← ArmAltTargetSelection ← DroneAltPriorities.
  - ArmAltTargetSelection overrides only `_ready`, without calling the parent's, and turns `sanbus` off on repair
    plants.
  - DroneAltPriorities overrides `scanForTarget`, which reads `sanbus` only for tug and haul plants, and has no
    `_ready`.
  - So neither touches what the other changes. Their member and constant names must stay distinct. They are loaded
    together in `drones`, in every order.
- CrewCheapHireNotifier (`HireScreen.gd`) and CrewPerfectSort (`HireableCrewSorted.gd`) both extend `HireableCrew.gd`
  and both override `fillCrew`, each calling the parent's first: by path the chain is game ← CrewCheapHireNotifier ←
  CrewPerfectSort, and CrewPerfectSort only reorders the entries, so the marks stay (both orders tested in `crew`).
  Their member names must stay distinct.
- CrewCheapHireNotifier (`YourCrewScreen.gd`) and CrewPerfectSort (`CurrentCrewManagementSorted.gd`) both extend
  `CurrentCrewManagement.gd`, *Your Crew*, the same way: both override `fillCrew`, each calling the parent's first; by
  path the chain is game ← CrewCheapHireNotifier ← CrewPerfectSort. CrewPerfectSort only reorders the entries, and
  CrewCheapHireNotifier's badges hang inside an entry, so they move with it (both orders tested in `crew`).
  CrewCheapHireNotifier also overrides `_ready`, without calling the parent's, which CrewPerfectSort leaves alone.
  Their member names must stay distinct.
- CrewHighlightJobAndSalary and CrewCheapHireNotifier (`HireScreen.gd`) both change the *Hire* screen's entries
  (`enceladus/CrewBio.gd`), each in its own way: CrewHighlightJobAndSalary, an observer, colours their Labels with
  `font_color` overrides, which a Label's children don't take; CrewCheapHireNotifier hangs its badge in the name's
  Label with colours of its own, so the badge keeps its look under the dimmed name.
- CrewCheapHireNotifier (`Code.gd`), DealerNotifier (`Code.gd`), DiveSkipTransit (`StationMenu.gd`), MarketAdvisor
  (`StationMenu.gd`) and ServiceNotifier (`Code.gd`) all extend `EnceladusMenu.gd`, each for its own menu entry
  (MarketAdvisor's: *Mineral Market*; ServiceNotifier's: *Services*), and each writes only its own entry's text
  (CrewCheapHireNotifier's also the titles of the Crew screen's tabs, which no other mod touches). By path
  the chain is game ← CrewCheapHireNotifier ← DealerNotifier ← DiveSkipTransit ← MarketAdvisor ← ServiceNotifier; all
  override `_ready`, and all but DiveSkipTransit `_notification` (the game's script has neither), without calling the
  parent's. Their member names must stay distinct; opening one screen hides the others (`hidefoka`). Loaded together in
  `skip` (CrewCheapHireNotifier and DiveSkipTransit) and in `dealer` (all five, every order).
- CombatSimulator (`Code.gd`) and DiveSkipTransit (`Station.gd`) both extend `enceladus/Enceladus.gd`, the station: by
  path the chain is game ← CombatSimulator ← DiveSkipTransit. Both override `_ready` without calling the parent's;
  CombatSimulator adds `_input` (the game's script has none), DiveSkipTransit overrides `_on_DiveTarget_launch`. Their
  member names must stay distinct.
- CombatSimulator, CrewCheapHireNotifier, DealerNotifier, DiveSkipTransit, MarketAdvisor, ServiceNotifier,
  ShipRepairAdvisor and ShipSaleAdvisor each ship the same `Badge.gd`, loaded from its own folder
  (`res://<ModName>/Badge.gd`), so the copies never clash: keep them identical (see [Conventions](#conventions), the
  gamepad twin). ShipSaleAdvisor uses its gamepad twin and small font, not its badge.
- CombatSimulator (`CurrentGame.gd`), CrewPerfectSort (`EvaCrewSorted.gd`) and TransponderAltCodes (`Code.gd`) all
  extend `CurrentGame.gd`, the autoload, from `_init`: by path the chain is game ← CombatSimulator ← CrewPerfectSort ←
  TransponderAltCodes. They override different functions (CombatSimulator `giveXp`, `setStory`, `recordEncounter`,
  `setDestinationHighlight` and `addShip`; CrewPerfectSort `getSpecificMemberNr`; TransponderAltCodes `_ready`,
  `getNewTransponder`, `getTransponder`, `validateState` and `createPlayerShip`). Their member names must stay
  distinct.
- DroneAltPriorities (`OmsScreen.gd`) and GeologyByMass (`OmsScreen.gd`) both extend `hud/Hud.gd` and both add an OMS
  tab after the *Geologist* tab, each from its own override of `instance()`, which calls the parent's first and defers
  the tab: by path the chain is game ← DroneAltPriorities ← GeologyByMass. GeologyByMass puts its tab right after the
  *Geologist* tab, and DroneAltPriorities puts its own after the *Geologist* tab and the tabs the OMS's scene doesn't
  own, another mod's, so GeologyByMass's tab comes first in either load order, also when DroneAltPriorities adds its
  tab later (on a ship that lists its drones after the OMS is built). Both keep their entries in the HUD's
  `mineralConfig`, each under its own mod id. Their member names must stay distinct. Loaded together in `drones` (every
  order). DroneAltPriorities's plants still ask the ship which chunks pass their row (`_dapCheck`), so with
  GeologyByMass's switch on and its *Bypass mode* off, the identified chunks they rank are the ones its switches and
  masses let through, and those its Refueling mode picks (an unidentified one passes by the game's rule); the arm mods
  keep the game's `isValidTarget`, which asks the same, and for the AR-1500's row Refueling mode lets through every
  chunk it counts as fuel, not only its pick.
- LidarContactCallout (`Code.gd`) extends `hud/Hud.gd` too, after both by path: game ← DroneAltPriorities ←
  GeologyByMass ← LidarContactCallout. It overrides `instance()` as they do, calling the parent's first and deferring
  its set-up, and adds no tab, so its place in the chain changes nothing. Its member names must stay distinct from
  theirs. Loaded together in `callout` (every order).
- ArmAltPullBehavior (`Ship.gd`), DerelictPatientCrew (`Code.gd`), DiveSkipTransit (`Ship.gd`), GeologyByMass
  (`Code.gd`) and WeaponMaxPowerSwitch (`Code.gd`) all extend `ships/ship-ctrl.gd`, every ship's script, from `_init`:
  by path the chain is game ← ArmAltPullBehavior ← DerelictPatientCrew ← DiveSkipTransit ← GeologyByMass ←
  WeaponMaxPowerSwitch. They override different functions (ArmAltPullBehavior `getMaxRotationVelocity`,
  `autopilotControl` and `aiControl`, each calling the parent's; DerelictPatientCrew `aiDialogGotReply`,
  `aiHandleImpatience` and `aiDialogImpatient`, each falling through to the parent's; DiveSkipTransit `fastTravelTo`,
  GeologyByMass `isValidMineralTarget`, and `addProcessedCargo` and `processEnteringCargoBay`, which always call the
  parent's first, WeaponMaxPowerSwitch
  `getTunedValue`, which ArmAltPullBehavior's `getMaxRotationVelocity` reaches through the game's, for a *Tuning* entry
  WeaponMaxPowerSwitch leaves as it is); GeologyByMass also has a `_ready` and a `_physics_process`, which Godot runs at
  every level, and the others have neither. Their member names must stay distinct. Loaded together, each time in every
  order: DiveSkipTransit and GeologyByMass in `geology`, the three but ArmAltPullBehavior in `skip`, the four but
  DerelictPatientCrew in `power` and in `units`, all five in `derelict`.
- DiveDisableAdrenalineBooster extends `ships/CabinLight.gd`, whose nodes WeaponMaxPowerSwitch (`Code.gd`) tints red
  while its switch is on (their `modulate` and their spotlight's `color`): DiveDisableAdrenalineBooster only switches the
  booster off when a dive starts (`enabled`), and the game's script never sets a colour, so both apply. Loaded together
  in `dive` and `power` (both orders).
- ShipHighlightTypeAndPrice and ShipSortByTypeAndPrice find the ship entries by `node.get_script().resource_path`;
  ShipCopyPaste and ShipSaleAdvisor extend that script, and `take_over_path` keeps the path, so they still find them
  (loaded together in `fleet`). DealerNotifier reads the stock from the *Dealer* screen's entries in any order and hangs
  its badge in each entry's name, so it works with all three.
- ShipCopyPaste (`Code.gd`) and ShipSaleAdvisor (`Code.gd`) both extend `enceladus/SystemBuyUI.gd`, and change only the
  *Fleet* screen's entries (`owned`): by path the chain is game ← ShipCopyPaste ← ShipSaleAdvisor. Both override
  `_ready` and `_input` (the game's script has no `_input`) without calling the parent's; ShipCopyPaste overrides
  `checkCurrentAndOwned`, calling the parent's first, which ShipSaleAdvisor calls once *Sell*'s offer is worked out;
  ShipSaleAdvisor overrides `_on_Sell_pressed`, falling through to the parent's, and `checkPrice` and `focus`, calling
  the parent's first, which ShipCopyPaste leaves alone.
  ShipCopyPaste gives `Use` and `Sell`, with its Copy, copies of their button styles with narrower side margins
  (`add_stylebox_override`), which ShipSaleAdvisor doesn't touch. Their member names must stay distinct. Loaded together
  in `fleet` and `sale` (both orders).
- CombatSimulator (`Turret.gd`), MassDriverLeadAim (`Code.gd`) and TurretLockableFacing (`Code.gd`) all extend
  `ships/modules/PDT.gd`: by path the chain is game ← CombatSimulator ← MassDriverLeadAim ← TurretLockableFacing.
  CombatSimulator overrides `fire` and `perhapsFire`; MassDriverLeadAim `getTarget`, `score` and
  `isSafeToFireWithAngleAdjustment`, each calling the parent's, and `_ready`, without; TurretLockableFacing
  `getTarget`, and `_ready` and `_physics_process`, without calling the parent's. TurretLockableFacing's `getTarget`
  returns no target while the facing lock is on, without calling the parent's, and falls through to it otherwise, so a
  locked turret gets no lead and an unlocked one does. MassDriverLeadAim's lead is in `aimOffset` only from its
  `getTarget` to the end of that physics frame, and TurretLockableFacing reads `aimOffset` only while locked, when there
  is none in it. CombatSimulator disarms a turret by zeroing `firepower`, which a locked turret fires with, so a
  disarmed turret stays disarmed. Their member names must stay distinct. Loaded together in `combat` and `turret` (both
  orders, each also with MassDriverLeadAim, in both orders) and `lead` (all three, every order).
- HideStarfield and LidarLouderPing both extend `Settings.gd` (`GameSettings.gd`) and `menu/SettingsLayer.gd`
  (`SettingsScreen.gd`): by path both chains are game ← HideStarfield ← LidarLouderPing. Both override `loadFromFile`,
  each calling the parent's and making its own entry in `cfg` whole, under its own mod id, and each emitting
  `settingsChanged` when a load changes its own setting. Both override the screen's `_ready` without calling the
  parent's, and each adds only its own row to the *Accessibility* tab: HideStarfield's right under *Reduce Flickering*,
  LidarLouderPing's right before the DLC's box, so HideStarfield's comes first in either load order. Their member names
  must stay distinct (each preloads its `Shared.gd` under its own mod's name). Loaded together in `starfield` and
  `lidar` (both orders).
- TurretLockableFacing (`MechanicTab.gd`) and WeaponMaxPowerSwitch (`MechanicTab.gd`) both extend `hud/SystemList.gd`,
  the OMS *Mechanic* tab's list: by path the chain is game ← TurretLockableFacing ← WeaponMaxPowerSwitch. Both override
  `update`, calling the parent's first, and add `_input` (the game's script has none), each for its own key action.
  WeaponMaxPowerSwitch keeps its row first and TurretLockableFacing its row last, each moving only its own cells, so the
  game's rows stay between them; WeaponMaxPowerSwitch's alarm player sits beside the ship's alarm, not in the list, so
  the list's last child stays TurretLockableFacing's. Their member names must stay distinct, and their keys (`Shared.gd`
  `KEY`) different. Loaded together in `turret` and `power` (both orders).

## Packaging and releasing

A mod ships as a zip that holds the whole mod folder (README, `CHANGES.md` and images included) at its root, with a
copy of the repository's `LICENSE` in it: the MIT License asks for its notice in every copy. `package.ps1` (PowerShell 7)
builds it as `<ModName>-<version>.zip`, in `TempDir` or in `-OutDir`; on GitHub it is `<ModName>.zip` (see
Publishing, below):

```powershell
.\package.ps1 <ModName>                # builds the zip and prints its path
.\package.ps1 <ModName> -VersionOnly   # prints the manifest's version, without checking CHANGES.md
.\package.ps1 <ModName> -CheckOnly     # runs the release's checks, builds nothing
```

The version comes from `[version]` of `Mod.manifest`. The script refuses to overwrite a zip, refuses a mod whose
`CHANGES.md` doesn't start with that version, and refuses a mod whose page in the users' wiki is missing or out of date
(`wiki.ps1 -Mod <ModName>`, see [The users' wiki](#the-users-wiki)): a mod needs its page from 1.0.0 on, and below 1.0.0
must have none yet. It checks that every entry is `<ModName>/…` with forward slashes: the game needs them for the
`res://` paths, and Windows PowerShell 5.1's `Compress-Archive` writes `\` instead, hence PowerShell 7.

**Test builds.** A change is tried in the game before it is released, often over several builds, so a build only
changes what the mod needs to work: the README, `CHANGES.md`, the wiki page and the repository's docs wait for the
release, which brings them all up to date at once. Each build has a prerelease version of the last release,
`x.y.z-next-<n>`: `version_prerelease = "next-<n>"` in `[version]`, after `version_bugfix`, with `x.y.z` unchanged and
`n` going up by one with every build, from 1 after a release. `package.ps1` builds it as `<ModName>-x.y.z-next-<n>.zip`
without the `CHANGES.md` and wiki checks, and `-CheckOnly` fails for it. A test build is never committed, so never
pushed: `release.ps1` fails for a mod whose version is a prerelease. (The mods' `Settings.gd` read only
`x.y.z` as the version they save.)

A release gets a new version, picked by semver (see [Conventions](#conventions)) from the changes since the last
release, set in `[version]` of `<ModName>\Mod.manifest`, with the test builds' `version_prerelease` removed. From 1.0.0
on, those changes are the `## NEXT` section of `<ModName>\CHANGES.md`, which is then renamed to that number. Before
1.0.0 there is no `CHANGES.md`, and the git history is the only record of them. A new mod's first release is its
manifest version as it is. The release also brings up to date everything else its changes touch (the README, the wiki
page, the docs, the harness), and `package.ps1 <ModName> -CheckOnly` passes before it is committed.

**Publishing.** A push to `main` publishes: `.github\workflows\release.yml` runs `release.ps1` on every push to `main`
(and by hand: Actions, Release, Run workflow). Each mod at 1.0.0 or later whose manifest version has no tag
`<ModName>-<version>` on GitHub gets a GitHub Release of that name, never marked Latest, with the tag at the push's
commit, the zip `package.ps1` builds (so its checks stop a release there too) and, as notes, links to the mod's wiki
page and Home's [Installing mods](../_wiki/Home.md#installing-mods), then what changed since the mod's newest release:
every section of `CHANGES.md` above that version, each under its version's heading when there are several, since
versions committed but held back from a push are released together and only the newest gets a release ("First release."
for a mod with no release yet). On GitHub the zip is named `<ModName>.zip`, without the version, so that a player's
newer zip overwrites the older one in the game's `mods` folder instead of loading next to it; the zips built locally
(test builds, the ones installed) keep the version in their names, to tell them apart. The older mod
releases, published before this naming, hold `<ModName>-<version>.zip`, which `release.ps1` takes too. Then the All mods
release, the only one marked Latest (so `…/releases/latest`, which Home and the README link, leads to it), holds the
newest published zip of every mod in the repo, downloaded from the mod's release and never rebuilt, as `<ModName>.zip`,
with a line per mod (its wiki page, its release and version, and its manifest's `description`). Whenever those zips or
those lines change, a new All mods (tag `all-mods-<commit>`) replaces it, and the old one is deleted with its tag. A mod
below 1.0.0 is never published: its first release on GitHub is its 1.0.0. Building a zip and trying it in the game
publishes nothing; the push does. A version pushed to `main` is final: it is never rolled back, and the workflow fails
for a mod whose version is below its newest release. One mod failing doesn't stop the others. `.\release.ps1 -DryRun`
shows what the next push would release: it builds the zips in a new folder in `TempDir`, each as `<ModName>.zip` in a
folder `<ModName>-<version>`, and prints their notes, and publishes nothing (publishing runs only in the workflow). The
tags and the releases' names carry the version; the zips on GitHub don't.

Keep exactly one zip per mod in the game's `mods` folder: the game loads every file there, so two versions of one mod
would both load (see [How the game loads a mod](#how-the-game-loads-a-mod-resmodloadergd-an-autoload)). A zip from
GitHub overwrites only the one of the same name: a zip with a version in its name (a local build, or one from an older
release) stays, and must be taken out. The running game keeps every zip in `mods` open, so close it before replacing
one: otherwise the old zip can't be moved out, while the new one can still be moved in. A renamed mod's first release
also takes the zips of its old name out of `mods` (see [Conventions](#conventions)): they have another name, and would
load next to it.

## Testing

`_tests\run.ps1` (PowerShell 7) tests most of the mods in a headless Godot 3.6, in a few seconds, against the newest
decompiled game; `.\_tests\run.ps1` runs every suite. What each suite checks, the options and the baseline results are
in [`_tests/README.md`](../_tests/README.md). The harness doesn't replace the game: the real check is playing the game
with the mods.

## The drone bench

`_bench\bench.ps1` (PowerShell 7) runs deterministic simulations of the nanodrones at work, in a headless Godot 3.6,
to choose from data how DroneAltPriorities ranks chunks: its control scenario is unattended mining in an
*Antonoff-Titan K225*, with the game's own drone, PDW, excavator, chunk and roid scripts, and the game's scenes and maps
read from the newest decompiled game at run time. It reuses the harness's autoload stubs and mod loader. The scenario,
the modes, what a run measures and how it stays deterministic are in [`_bench/README.md`](../_bench/README.md).

## The users' wiki

The repository's GitHub wiki explains each mod to players, so that sharing a mod means sharing a link: one page per
mod, in plain words, with "without the mod / with the mod" pictures where a mod changes what the screen shows. A mod
gets its page (with its pictures, its `_shots\shots.psd1` entry and its lines in Home and the sidebar) at 1.0.0, as it
gets its README: a mod below 1.0.0 has neither. Its
source is `_wiki\`; `.github\workflows\wiki.yml` copies it to the wiki when a push to `main` changes it, or when the
workflow is run by hand (Actions, Wiki, Run workflow). The wiki is a mirror: whatever is edited on the website is
overwritten at the next publish, so edit `_wiki\` only. The wiki's settings restrict editing to collaborators.

**Files.** `_wiki\` holds only pages and images, since everything in it is published:

- `Home.md`: the warning that a mod might break, or work in unexpected ways, alongside another mod or a DLC that touches
  the same parts of the game; what the mods are, every mod in groups with a plain one-line summary, [Mods that change
  how the game plays](../_wiki/Home.md#mods-that-change-how-the-game-plays), [Installing
  mods](../_wiki/Home.md#installing-mods) (where a zip comes from, the `mods` folder, `--enable-mods`, a backup of the
  save), and [Disclaimer](../_wiki/Home.md#disclaimer) (the game belongs to Kodera Software, the author has no tie to it
  or to the company, and everything in the repository is given as is, for free, without warranty).
- `_Sidebar.md` (Home and every mod page, in Home's groups) and `_Footer.md` (on every page: the mods are unofficial,
  the short disclaimer with its link to Home's, the source code, the license, the AI credit).
- `<ModName>.md`, one per mod: the page's name is the mod's, so its link is `…/wiki/<ModName>`.
- `images\<ModName>-<view>-without.png` and `-with.png` (a single picture: `<ModName>-<view>.png`): PNG, at most 2 MB,
  a screenshot cropped to the part of the screen that changes. The mods' READMEs keep their pictures here too (the
  arm diagrams), linked as `../_wiki/images/<file>`, so a mod's zip carries none; such a picture's values are listed
  in the values block of the mod's page like any other.

**Pictures.** Only mods with a screen of their own, or that add to or change a game screen, have screenshots; mods
that only reorder a list or change how the game plays have none. Every screenshot is taken with bloom off (the game's
*Bloom* setting at *No Bloom*). Screenshots of the station's screens, and of the OMS and the HUD (in a dive `shots.ps1`
starts), are taken by `_shots\shots.ps1` in an isolated copy of the game, from a fixture save, each mod's in a run
without it and a run with it ([`_shots/README.md`](../_shots/README.md); its steps in `_shots\shots.psd1`); those that
depend on what is around the ship (the info boxes by the chunks), by hand, the pair from the same save, ship and view.
`shots.ps1` also draws the game's ships and weapons alone, for a page that explains combat (CombatSimulator's): one
ship per series (its base model; the variants' reactors sit the same) nose up with a heat map of where hits damage its
reactors, and each weapon mounted on a ship with its cone, range and, for a turret, its pick-up areas. Every ship is
drawn at one scale where it fits; each picture has a scale bar of a round length, which the run prints and the page
states (see `_shots/README.md` [Ship and weapon pictures](../_shots/README.md#ship-and-weapon-pictures)).

**A mod's page**, in this order (GitHub shows the file name as the title, so there is no `#` heading):

1. One sentence on what the mod does for the player.
2. `## What changes`: what the player sees or gets, compared with the game without the mod. Pictures go side by side
   in a two-column table, "Without the mod" and "With the mod", or one under the other when they are wide (the HUD);
   each has alt text. Where what the player sees depends on a piece of equipment they pick (HudHideLabels: the HUD),
   each choice gets a folded section, `<details>` with the name the game shows as its `<summary>`, holding its pair
   one under the other; blank lines around the pictures inside, so GitHub renders them.
3. `## Settings`, for a mod that has any: how to open them, and for each its name as the screen shows it, what it
   does, its default and its range, in the units the screen shows.
4. `## Changes how the game plays`, exactly when the README has a Warning section: in short, what differs from the
   normal game, and to try without the mod before reporting a bug to the game's developers.
5. `## Works with other mods`, where it matters (mods that stack, mods that must not be installed together).
6. `## Install`: a link to Home's [Installing mods](../_wiki/Home.md#installing-mods).
7. The values block (below).

A page that is also a reference to the game (CombatSimulator's `## Ships` and `## Weapons`) has those sections after
Install, before the values block. What the station doesn't sell, or sells only after a story event, is folded away
as a spoiler: `<details>` with `<summary><b>SPOILER ALERT</b>: … (click to show)</summary>` (TransponderAltCodes,
CombatSimulator).

**Writing.** For players of any age the game is for: short sentences, "you", the active voice. Game words exactly as
the game shows them in English (check them in the newest decompiled game's `i18n/en.po`), each explained in a few
words the first time a page uses it if a new player wouldn't know it ("remass, your ship's propellant"). No code words:
no constant, file or member names, translation keys, "script" or "world units". Numbers in the units the game shows,
rounded where that reads better, ranges written with "to". No mod versions (the version rule holds here too). The
wiki describes `main`, so for a while it can be ahead of a zip already shared.

**The values block.** The wiki is the one place besides the code where a constant's value may appear (see
[Conventions](#conventions)), and the values block is what keeps it true. Every mod page ends with a hidden comment
listing what the page shows, in its text or its pictures, that can change. For a made-up mod:

```
<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.92.5
SomeMod/Settings.gd SETTINGS.share.default = 0.25 -> 25 % | images/SomeMod-settings.png
SomeMod/i18n/en.po SOMEMOD_SHARE = "Share of the cargo"
SomeMod/Code.gd SEGMENTS = 12
game: 45 m, how far the AR-1500 reaches (ships/modules/SalvageArm.tscn scale, Arm.gd armLength)
note: 400 t and 100 t, an example worked out from the share's default: change it with that
-->
```

- A value line: a file of a mod (a `.gd`, or a `.po` for the mod's on-screen texts), a constant (`NAME`, `NAME.key`,
  `NAME[0]`; a key may have dashes, as the game's model keys do: `MODEL_CODES.TRTL-LCB`) or a text's key, `=` its value written as in the code, then optionally `->` how the page writes it (10 %,
  4.5 m, 24x, on) and `|` the pictures that show it. A constant that names another one is followed to its value, and
  one that names one of the engine's (`KEY_L`, `JOY_BUTTON_2`) is written and compared by that name.
- `game:` a value of the base game, in words, with where it comes from; `game-checked:` the game version the page's
  game values and its "without" pictures were checked against.
- `note:` a number in the text that isn't a value (a rule of thumb, an example).
- The wiki quotes only constants, the mods' `.po` texts and `game:` values. A value written inline in the code becomes
  a constant first.

**`wiki.ps1`** (PowerShell 7) checks every page, or with `-Mod <ModName>` one page. It fails when:

- a listed value no longer matches the code (it names the page's lines showing the old value, and the pictures to
  re-take), or a listed value doesn't show in the page's text or a picture;
- a number in a page's text isn't in its values block (names such as *OCP-209* or K37 don't count);
- a setting the mod describes isn't listed: every setting of its `Settings.gd` (its default, its `min` and `max`, the
  text of its `label`, unless that is empty: a slider that another control's label names) and every *Tuning* entry it
  registers (`registerSubsystem`: the constants of its default and range, the text of its key);
- a mod at 1.0.0 or later has no page, Home or the sidebar doesn't link it, or a page has no mod; a mod below 1.0.0
  has a page; a page's Changes how the game plays section doesn't match its README's Warning section;
- a link between pages or to a heading doesn't resolve, an image is missing (spelling counts: GitHub's servers are
  case-sensitive), unused, not a PNG or larger than 2 MB, or `_wiki\` holds anything but pages and `images\`; a mod's
  README shows a picture from anywhere but `_wiki\images\`.

Where `paths.local.psd1` points at a decompiled game, it also warns when a page's `game-checked` is older than the
newest one. It runs by hand (`.\wiki.ps1`), in `package.ps1` for the mod being packaged (so a release stops before
anything is built), and in the workflow before anything is published (so a push that leaves a page out of date fails
there).

**Keeping it up to date.** A change to anything a mod's page says (behaviour, settings, a listed value or text, a screen
its pictures show) updates the page, its values block and its pictures in the release that ships it (test builds leave
them for the release, see [Packaging and releasing](#packaging-and-releasing)). A release reviews the page against the
mod's `## NEXT` bullets, since no check catches a change of behaviour. A picture `wiki.ps1` names to re-take is taken
again with `.\_shots\shots.ps1 -Mod <ModName>`, or by hand for one of the info boxes. After a game update, every page's
`game:` lines are checked against the new version, then its `game-checked` changes. Its pictures are taken again
(`.\_shots\shots.ps1 -NewFixture`) only where the update changes what the mod acts on (a title HudHideLabels hides is
gone, renamed or already hidden by the game itself). A change to anything else on screen, such as the background,
colours or shaders, doesn't make a pair wrong, however different it looks. A mod reaching 1.0.0 adds its page, and its
lines in Home and the sidebar; removing a mod removes them.

## Conventions

- **Godot 3 GDScript, not Godot 4**: `.method()` for parent calls, `yield(…, "timeout")`, `connect("signal", self,
  "method")`, `PoolVector2Array`, `xform`, `extents`, `add_color_override`.
- Tabs; UTF-8 without BOM; LF line endings (`.gitattributes` enforces them whatever `core.autocrlf` says). Script
  extensions use the game's camelCase, the observer mods snake_case: match the file.
- **A comment on a declaration has a blank line above it**, so that it never reads as part of the line before it. A
  declaration here is a constant, a variable, a function, a signal, an enum or an inner class; a parameter of a
  PowerShell script or function; an entry of a dictionary or list kept as data (`SETTINGS`, a `.psd1` file) or of a
  file the code reads (a `.po` text, a workflow's key); and a statement at the top level of a PowerShell script,
  outside any function. Declarations that share one comment stay together under it. A comment on the first entry of a
  list, directly under the line that opens the list (`const SETTINGS = {`, `param(`, `@{`), has no blank line above
  it. A comment inside a function's body, between two of its lines, needs none. This holds in every file of the repo
  that is code, or that the code reads and has comments (`.psd1`, `.po`, the workflows' `.yml`, `project.godot`, the
  bench's sweep lists); not in Markdown.
- **File names in a mod folder**:
  - `ModMain.gd` only hooks the mod in, and keeps its name (the game runs only zip entries named `modmain*.gd`): a
    script extension calls `installScriptExtension("res://<ModName>/Code.gd")`, an observer adds a node with
    `Code.gd` (see [The two ways these mods hook in](#the-two-ways-these-mods-hook-in)).
  - `Code.gd` is the mod's main code.
  - A second script extension next to `Code.gd` is named for the screen it changes (CrewCheapHireNotifier's
    `HireScreen.gd`, the *Hire* screen; DiveSkipTransit's `StationMenu.gd`, the station menu), or, for a part of the
    game that isn't a screen, for the part (CombatSimulator's `PauseMenu.gd`, the pause menu; `Hardpoint.gd`,
    `ships/WeaponSlot.gd`; HideStarfield's and LidarLouderPing's `GameSettings.gd`, the game's `Settings.gd`, since a
    mod's `Settings.gd` is its settings model). Every script extension is listed in [The two ways these mods hook
    in](#the-two-ways-these-mods-hook-in). Code more than one of them uses goes in `Settings.gd`, which they already
    share (CrewCheapHireNotifier's rules, `limitFor` / `isCheapHire` / `isMentor` / `isExcess`, and its crew screens'
    badge, `entryBadge`; DiveSkipTransit's static helpers, `playThrough`, `chargeDv`, `chargeSeconds`, `holdVelocity`,
    `handOverGrace`), and in a mod without one, in `Shared.gd`: static functions in a script never instanced
    (`extends Reference`), reached through a preload constant named for the mod as `Settings.gd` is (CrewPerfectSort's
    *Your Crew* order, `yourCrewBefore`). The code is never copied into each script.
  - A script of the mod's own that isn't an extension is named for what it is: CombatSimulator's `CombatLayer.gd` (its
    arena, a layer the station's extension adds), `CombatMap.gd` (the arena's map, built on `TheRing.gd` with
    `extends` but never installed: a subclass made with `new()`, not a replacement of the game's script) and
    `ShipList.gd` (its dialog's ship list, a tab of `SettingsUI.gd`); MarketAdvisor's, ShipRepairAdvisor's and
    ShipSaleAdvisor's `Advisor.gd` (the advice: static functions of what the player can see, which touch neither the
    game nor the scene); LidarLouderPing's `PingDemo.gd` (the pings its slider plays while it has the focus, a node the
    settings screen's extension adds to the slider); ShipRepairAdvisor's `ParkDialog.gd` (its *Park* button's
    confirmation); ShipSaleAdvisor's `FleetNote.gd` (its note at the bottom of the *Fleet* screen); `Badge.gd` (the
    badges, see [Shift badge](GLOSSARY.md#shift-badge)), the same file in every mod that has one.
  - `SettingsUI.gd` is the mod's settings UI, when it has one.
  - `Settings.gd`, only in a mod with a settings UI, is the settings model `Code.gd` and `SettingsUI.gd` share, built
    like the game's own `Settings` autoload (`res://Settings.gd`: a `cfg` dict of defaults, a `ConfigFile` in
    `user://`, `loadFromFile` / `saveToFile`, a `settingsChanged` signal). A `const` can't hold a value the player
    changes and Godot 3 has no static variables, so one shared instance holds, for each setting:
    - its current value;
    - its description (key, default, type, range or choices, label keys), so each default is declared once, there;
    - the conversion between the units shown and the ones the code uses (10 world units = 1 m, a fraction shown
      as %);
    - clamping of what is loaded, so a settings file edited by hand can't break the code;
    - saving, with a format version (renaming a saved key without a migration is a major version; DiveSkipTransit's
      `loadFromFile` migrates format 2's `skipArrival` and `skipExit` into `skipTransit`);
    - a change signal, so a change applies at once.

    The mod's version is read from the zip's `Mod.manifest`, not repeated. Scripts reach the file through a preload
    constant named for the mod, never `Settings`, which would hide the game's autoload (and stacked extensions break
    on same-named constants). Constants that aren't settings (game paths, fallbacks) stay in `Code.gd`. The first
    mod with settings settles the API.

    The API, as settled by CrewCheapHireNotifier (`extends Reference`):
    - `static func shared()`: the one instance, kept as metadata of the script (`load()` of its own path), which every
      script that preloads the file gets as the same cached resource.
    - `const SETTINGS`: one description per setting, in display order: `label`, `default`, `min`, `max`, `step`, `unit`,
      `shown`, the factor from the stored value to the one shown (a fraction shown as %), and `perJob` where the setting
      holds one value per job (CrewCheapHireNotifier's crew limit), all sharing its default, range and step. `label` is
      a translation key of the mod's `i18n/en.po`. A switch (DiveSkipTransit's skips) has `type: "bool"` and only
      `label` and `default` besides: no range, unit or conversion, and anything that isn't a bool gives its default; the
      screen shows it with the game's *Tuning* switch. Where a mod's settings mix switches and sliders, each has a
      `type` (`"bool"` or `"float"`), and a slider its `min`, `max`, `step` and `unit`: CrewCheapHireNotifier's
      *Mentor hiring* among its sliders, which keep their `shown`, and DiveSkipTransit's transit speed among its
      switches, with the `format` of the value shown; `group` puts a DiveSkipTransit setting in one of the screen's
      groups, and `dimmedWhen` names the switch while which it doesn't apply; CrewCheapHireNotifier's `enabledWhen`
      (its *Minimum mentor lead*, which needs *Mentor hiring*) names the switch without which it doesn't apply, and the
      screen dims and disables its row while that switch is off. `perModel` (DealerNotifier's ship switch)
      is `perJob` for the ship models the dealer can offer; DealerNotifier's other switches, *New* and *Used*, aren't per
      model and have a `group`. `perService` (ServiceNotifier's switch) is the same for the services it watches, by `serviceName`.
      `var cfg`: the current values by key (a dictionary by job, model or service key for a per-job, per-model or
      per-service setting), set to the defaults in `_init`. `const FORMAT_VERSION`.
    - `jobs()`: the jobs a per-job setting has values for, the game's `CurrentGame.occupations`; `isPerJob(key)`.
      DealerNotifier's `models()` and `isPerModel(key)` are the same for its ship models, and its `getValue` /
      `setValue` take a model where CrewCheapHireNotifier's take a job. ServiceNotifier's `isPerService(key)` has no
      list: its services are the *Services* screen's rows, and one with no value stored gives the default; its
      `getValue` / `setValue` take a service.
    - `getValue(key, job = null)`; `setValue(key, value, job = null)` clamps and snaps to the step, and only on a
      change stores (`saveToState()`) and emits `settingsChanged`; `job` is only for a per-job setting.
      `toShown(key, value)` / `fromShown(key, shown)`.
    - `loadFromState()` / `saveToState()`: settings kept per save game (CrewCheapHireNotifier's, CombatSimulator's,
      DealerNotifier's, MarketAdvisor's, ServiceNotifier's, ShipRepairAdvisor's, ShipSaleAdvisor's) live in
      `CurrentGame.state.ui` (the game's per-save UI store, `setUiValue` / `getUiValue`, written with the save as JSON,
      so numbers come back as floats) under the mod's id from `Mod.manifest`, so other authors' mods can't collide; the
      entry holds `formatVersion`, `modVersion`
      and one value per setting (a copy of the dictionary for a per-job setting). MarketAdvisor's also holds the tonnes
      its *Trade* button bought (`parked`, through `getParked` / `setParked`), and DealerNotifier's the ships already
      seen (`known`), which aren't settings: stored without `settingsChanged`. Loading starts from the defaults and
      clamps and snaps each saved value. A mod whose settings are game-wide (DiveSkipTransit's) uses the `user://`
      `ConfigFile` above instead, with `loadFromFile` / `saveToFile`: a file of its own, `user://<the mod's id>.cfg`
      (in `filePath`, so a test can point it elsewhere), holding one section named by the mod's id with the same entry,
      written at every change; `shared()` loads it when it makes the instance.
    - `modId()`, `modName()`, `modVersion()`: read from `Mod.manifest` (path: the script's folder) with `ConfigFile`.

    `SettingsUI.gd` builds the screen from `SETTINGS` through `toShown`, with the game's own UI parts, and writes back
    with `setValue(key, fromShown(key, shown), job)`; `Code.gd` loads the save's values when its scene is built (the
    station is rebuilt after every load and new game) and listens to `settingsChanged`.

    Players don't open the zip, so they never read the README: the screen explains every setting itself, as the game's
    *Tuning* screen does. Under the title, a window framed as the *Tuning* screen's description shows the selected row's
    description: the key of its `label` followed by `DESCRIPTION_SUFFIX` (`SettingsUI.gd`'s; CombatSimulator's, which
    two scripts share, in its `Settings.gd`), in the mod's `i18n/en.po`. It is set on every `tuningChanged`, which a row
    emits when it changes and when it gets the focus (`Tuning.gd` `tuningChanged` does the same with `<key>_DESC`).
    Every setting has one, written as the game's `TUNE_*_DESC` are: what it does, a blank line, then the details.
    CrewCheapHireNotifier, DiveSkipTransit, MarketAdvisor, ShipRepairAdvisor and ShipSaleAdvisor have it, and so has
    CombatSimulator's dialog, on each of its tabs. The OMS tabs of DroneAltPriorities and GeologyByMass have no room for
    the window: each row's description is its tooltip, which the game's tooltip node shows on hover and on focus.
    DroneAltPriorities's are one short line each, and GeologyByMass's has one only on its mineral switches and sliders;
    their wiki pages explain the rest, at the author's choice, so that the tabs fit the OMS. DealerNotifier is the
    exception: its switches (*New* and *Used*, then one per ship model) are explained by its README and its wiki page,
    not on the screen, at the author's choice.
    Its window, framed as the *Dealer* screen's,
    shows the game's own description of the selected ship, as the *Dealer* does (`<shipName>_DESC`), and nothing for
    *New* and *Used*. ServiceNotifier's switches, one per service, share one `label`, their tooltip; its window shows
    the description of the service's kind (`Settings.gd` `KINDS`), with the service's name and, for a cooldown, how long
    it lasts, followed by the game's own offer for the service, as the *Services* screen shows it.
  - A mod without a settings UI has no `Settings.gd`, and no constants file either: that would only add a prefix to
    every use. Code its scripts share goes in `Shared.gd` (above).
  - Settings that belong to a ship system go in the game's *Tuning* screen instead (`registerSubsystem` from the
    system's `onSetup`; no mod has one now). The game draws them, keeps them per ship with its tuning (saved with the
    game) and signals a change (`tuningChanged`), so the mod has no stored value, saving or signal of its own. With
    one or two, their default, range and step are constants in `Code.gd`, read through a clamping helper. With more,
    or spread over several game systems, they split into `Settings.gd` (the descriptions and a clamped read from a
    ship; no shared instance) and `TuningUI.gd` (the registration, called from `Code.gd`'s `onSetup`).
  - A setting that belongs to the ship's equipment, as a *Tuning* setting does, but is set elsewhere
    (TurretLockableFacing's angle, on its row of the OMS *Mechanic* tab, for the turrets fitted) is kept in the ship's
    tuning too, without a *Tuning* entry: one entry under the mod's id, with `formatVersion` and `modVersion`, through
    `getConfig("tuning")`, so the game saves it and carries it with the ship. Its default, range and step are
    constants, read through a clamping helper that never writes.
  - Settings that change what a game system's own settings already decide follow that system's pattern
    (GeologyByMass): they live in that system's config, next to the game's, under the mod's id from
    `Mod.manifest`, changed in place as the game changes its own, so the game saves, loads and carries them. Then
    `Settings.gd` has one instance per system or ship, made by each script that reads it (no `shared()`, no
    `loadFrom…` / `saveTo…`, no signal when the game re-reads by itself): the descriptions as constants, getters that
    never write and give the defaults where nothing is stored (clamped, snapped to the step), setters that write only
    a change, an entry with `formatVersion` and `modVersion`, and `modId()` / `modName()` / `modVersion()`.
    GeologyByMass and DroneAltPriorities keep theirs in the HUD's `mineralConfig` (the ship's `hud.config`), next to
    the *Geologist* tab's settings, for the whole ship, so their `Settings.gd` is made from the ship rather than the HUD
    (`ship.getConfig("hud.config")`): GeologyByMass's ship rule and OMS tab, DroneAltPriorities's drone plants and OMS
    tab, each make their own instance, and all read the same entry, so a change applies at once with no signal. A
    setting meant to last only one dive (GeologyByMass's *Bypass mode*) stays out of the config: it is a meta of the
    ship node, which the game builds anew for every dive, so it is never saved and every dive starts with its default.
  - A game-wide setting that changes what the game's own settings already decide (HideStarfield's switch, beside the
    game's *Postprocessing* and *Lights*, which decide whether the starry sky shows; LidarLouderPing's boost, beside
    the game's volumes and *Accessibility* switches, for a sound the game plays the same on every ship) goes in the
    game's Settings screen and file, as a setting of the game's own: a row on the screen's tab, a copy of a game switch
    (`menu/SteamingMode.gd`) or of a game slider's row (`menu/Details.gd` and its label) bound to the mod's entry, and
    that entry in the `Settings` autoload's `cfg`, under the mod's id, with `formatVersion` and `modVersion`. An extension of `Settings.gd` puts the entry in `cfg` before the
    game's `loadFromFile` reads it and makes it whole after (a value that isn't valid gives the default), so the game
    loads it, saves it and puts it back on *Cancel* with its own; the mod emits `settingsChanged` when a load changes
    it, which the game's `applySettings` may not. The mod has no settings UI of its own, so no `Settings.gd`: the
    getters, which never write, and the repair of the entry are in `Shared.gd`.
  - `i18n/<locale>.po` (`i18n/en.po`, …), in a subfolder named as the game's own `i18n/`: the mod's texts in that
    language, loaded by `ModMain.gd` (see [How the game loads a
    mod](#how-the-game-loads-a-mod-resmodloadergd-an-autoload)). English is Godot's fallback language, so `en.po` covers
    every language until it gets its own file.
  - CrewPerfectSort, with three extensions and no single main file, keeps its file names for now: each extension is
    named for the list it sorts, with `Sorted` after it (`EvaCrewSorted.gd`, the EVA choice).
- Tunables are commented `const`s at the top of `Code.gd`, and the README names them as what a user may edit inside
  the zip. In a mod with a settings UI they are settings in `Settings.gd`, and the README names them as settings; a
  *Tuning* entry's default, range and step stay constants in `Code.gd` (see above), and a setting in the game's
  Settings screen has them in `Shared.gd` (HideStarfield, LidarLouderPing), and the README names the entry or the
  setting.
- **A constant's value exists in one place only: where the constant is declared**, so that changing it touches nothing
  but that file. READMEs, manifests, these docs, `CLAUDE.md`, comments in other files and the tests refer to a constant
  by its name and never repeat its value or a figure computed from it. The one exception is the users' wiki, which shows
  players the values they meet: each page lists every value it shows in its values block, and `wiki.ps1` fails when one
  no longer matches the code (see [The users' wiki](#the-users-wiki)). The tests read constants from the mod (`_const`
  in `units.gd`, the mod's `Shared.gd` and a demo's instance in `lidar.gd`, the script's constant map in `hud.gd`) and
  build their layouts from them, so another value of a constant still passes. Base-game values a modder would have
  trouble finding may be quoted (the arm's 45 m reach; the game shows 10 world units as 1 m). The arm diagrams, whose
  legends show values of their mods' constants, are pictures of the users' wiki, listed in their pages' values blocks.
- **Every Shift+Click has a gamepad twin**, so a mod works with a controller as well as with a mouse: `PAD_BUTTON`
  pressed on the highlighted control while `PAD_MODIFIER` is held (`Badge.gd` `isPadShortcut`; at the station the game
  gives neither button a use), and for a key with Shift, its gamepad button with `PAD_MODIFIER` (CombatSimulator's twin
  of Shift+J). The control gets a Shift badge (`Badge.gd` `dress`, `hangBeside`), whose text and tooltip follow the
  control scheme ([Control scheme](GLOSSARY.md#control-scheme)): "Shift" and `<MOD>_SETTINGS_TOOLTIP` with keyboard and
  mouse, the twin and `<MOD>_SETTINGS_TOOLTIP_PAD` with a gamepad (`setShiftTooltips`), shown by the game's own tooltip
  node (`attachTooltip`): on hover, and with a gamepad, which shows no hover, while the control has the focus (its
  `focusOwner`). The entry keeps no tooltip of its own. `Badge.gd` is the same file in each mod that has it: a change to
  one is copied to all. The one exception to the badge is ShipSaleAdvisor's Shift+Click on *Sell*, which every entry of
  the *Fleet* screen has: one note at the bottom of the screen says it for all of them instead, its text following the
  control scheme as a badge's does (`FleetNote.gd`).
- A mod's screen works with the D-pad and the gamepad's buttons as the game's do: the D-pad moves between its controls
  (focus neighbours where the layout alone doesn't lead there), B and Start close it (`ui_cancel`, `pause`), LB and RB
  switch its tabs, and the right stick scrolls a text that doesn't fit (`ui_scroll_up2` / `ui_scroll_down2`, at the
  game's speed: `enceladus/ScrollWithAnalog.gd`). Its descriptions show when a control is highlighted, as on hover.
- Read values from the game (the ship's nodes and collision shapes, scene files, the arm's own properties), never
  from per-ship tables. A constant is only a fallback for when the game data can't be read (`CHUNK_RADIUS_FALLBACK`).
- Game behaviour a mod relies on is cited with the game file and function it comes from (`Game.gd`
  `_respawn_ship`, `hud/SystemList.gd`). Check it in the decompiled source, not from memory.
- Versions follow [semver](https://semver.org): **major** for a change that breaks what players or modders rely on (a
  feature removed or changed incompatibly, saved settings that no longer load), **minor** for new behaviour or settings
  that keep the old working, **patch** for fixes and for changes with no visible effect (a file renamed, code moved
  between files). Every zip released gets a new version, and a released version is never changed; a test build's zip
  gets a prerelease of the last release, `x.y.z-next-<n>` (see [Packaging and releasing](#packaging-and-releasing)). A
  new mod always starts at **0.0.0**, except a renamed one (below). Going to 1.0.0 comes with a clean-up: all logging
  removed, the code simplified, and the what and why of each feature documented in the README for other modders.
- **A renamed mod** is not a new version of the old one: it is a new mod that replaces it, with the same behaviour and
  only another name. It keeps the old one's version, and its `CHANGES.md` if it has one, retitled, with no section for
  the rename; its first release is that version under the new name. Everything that names the mod follows the new
  name: the folder, `Mod.manifest`'s `name` and `id`, the `res://` paths, the members' prefix, the wiki page, the
  tests. Nothing names the old one any more, as nothing names a mod that was removed; its first release takes the old
  name's zips out of `mods` (see [Packaging and releasing](#packaging-and-releasing)).
- **A mod's files never name another mod**: not its code and comments, its texts, its manifest, its README or the new
  sections of its `CHANGES.md` (the released ones stay as they were). Each mod is independent and ships alone, so such a
  mention would describe another mod's code, go stale when that mod changes, and need a release of a mod that didn't
  change. Where mods meet (the same game script extended, the order they load in, a pair the harness loads together) is
  written in [Cross-mod dependencies](#cross-mod-dependencies); a mod's README and comments say only what the mod itself
  does there, in general terms ("other mods may extend `EnceladusMenu.gd` for their own entries: this one writes only
  the *Crew* entry's text"). The repository's own docs, the harness and the users' wiki (its Works with other mods
  sections) may name mods.
- **The version lives only in `[version]` of `Mod.manifest` and in `CHANGES.md`**. It never appears anywhere else in
  the mod: not in the README (whose Install step says "the mod's zip" and names neither the mod nor the zip), the
  code, comments or images. Godot's and the game's own versions may be mentioned. The harness (`_tests\`, its suites
  and its README) may name a mod's released versions where it compares the code with their zips (`-ModZip`), since
  that comparison needs them. The version is bumped only at release, and between releases only the test builds'
  prerelease changes (see [Packaging and releasing](#packaging-and-releasing)).
- **`CHANGES.md`**: a mod at 1.0.0 or later gets one in its folder (so it ships in the zip) as soon as it changes after
  1.0.0. Changes not yet released are listed in a `## NEXT` section at the top, by the release at the latest (test
  builds leave it for the release), while the manifest keeps the released version (with a test build's prerelease). At
  release the section is renamed to the new version (see [Packaging and releasing](#packaging-and-releasing)), so below
  it there is one section per released version above 1.0.0, newest on top. 1.0.0 is the baseline and gets no section,
  nor do the versions before it: only changes from 1.0.0 on matter. Entries are short bullets on what changed for a
  player or a modder (behaviour, fixes, files, constants and members renamed or added, README changes); like everywhere
  else, they name a constant and never repeat its value.

  ```markdown
  # <ModName> - Changes

  ## NEXT
  - …

  ## 1.2.1
  - …
  ```
- `Mod.manifest`: `id = "AGlezB.<ModName>"`, `author = "AGlezB"`, a one-line `description` that only says what the
  mod does (the details go in the README), the `group` tag naming the game script or the part of the game the mod
  touches (`DockingArm`, `Hud`), `manifest_version = 2.2`. The game's modding wiki has an outdated manifest format; follow
  [DVTools](https://github.com/rwqfsfasxc100/DVTools).
- A mod gets its README at 1.0.0, with its page in the users' wiki; below 1.0.0 it has neither, and its zip carries
  no README.
- README layout: `# <ModName> - ΔV: Rings of Saturn`; the summary (no version), with its images, if any (kept in
  `_wiki\images\` and linked from there, see [The users' wiki](#the-users-wiki), so the zip carries none); for a mod
  that changes how the game plays in a dive, `## Warning`: in short, what it changes compared to vanilla, and to check a
  bug without the mod before reporting it to the game's developers; `## What it does and why` (What / Why bullets);
  `## For modders` for script extensions (what is extended, overrides, new members, constants, how it was tested);
  `## Install` (three steps; the second, the same in every README, is "Put the mod's zip in it, and remove any other
  version of the mod from there: they would all load. Do not unzip it."; the third, `--enable-mods`); the "Mods are
  unofficial … Keep a backup of your save." line; `## About` (made with the help of Claude; MIT License);
  `## Disclaimer` (the game belongs to Kodera Software, the author has no tie to it or to the company, the mod is
  provided as is, for free, without warranty; the same text in every README, ending with a pointer to the MIT License,
  which says so in full). When the behaviour changes, the release that ships it updates the README's text, Warning
  section and figures too, and the mod's page in the users' wiki.
- The root `README.md`, `_docs\` (this file, `GAME.md`, `EVENTS.md`, `FACTIONS.md`, `GLOSSARY.md`),
  `_tests/README.md` and `_wiki\` are the repository's own (they ship in no zip, and `CHANGES.md` doesn't list their
  changes). Update the README's [Mods](../README.md#mods) table when a mod reaches 1.0.0 or is removed or a mod's
  summary changes, and its [Mods that change how the game plays](../README.md#mods-that-change-how-the-game-plays) when
  a mod gains or loses its Warning section, and the wiki's Home and sidebar with them; update `_tests/README.md` with
  every change to the harness or its suites.
- In the repository's own docs, as in the mods' READMEs and the wiki, italics mark text the game or a mod shows,
  written as its `i18n/en.po` writes it: names, labels, ship models, destinations, achievements. A line the game says
  goes in double quotes. A reference to a section is a link to it, with the file named before the link when it is
  another one (GAME.md [Chaos](GAME.md#chaos)), never italics.

## Salvage arm facts (for the ArmAlt mods)

- Only ships with high-stress hardpoints can mount the AR-1500 arm (not the Cothon series, not the Kitsune).
- Intakes: a grinder (two toothed rotors, e.g. the Eagle-Prospector-VP), an excavator (a beak that splits in the
  middle, e.g. the EIME), or the *OCP-209*'s side bay (opens front to back, mounts two arms).
- The arm reaches only ahead of its mount; each section turns about 180°, like a human arm.
- Mineral chunks weigh about 5 t. The ship in the author's in-game tests is over 111 t, and can reach about three
  times that with equipment and load. The arm is normally used while moving at 10–40 m/s, rarely standing still.
