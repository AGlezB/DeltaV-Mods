# GeologyByMass - ΔV: Rings of Saturn

Judges the ore your geologist identifies by the mass of each mineral in it instead of its value, as set on a new tab
of the OMS.

## Warning
This mod changes how the game plays. Compared to vanilla, while the switch on the mod's OMS tab is on, a chunk your
geologist has identified passes every row of the Geologist tab (the HUD's, the arm's, the drones', the NT Mining
Companion's) when it holds enough mass of a mineral switched on in the mod's tab, whatever the chunk is worth: the
rows' own mineral switches and *Minimum value* no longer count. So the masses decide which chunks keep a full info box,
and which ones the arm and the drones go for. With *Refueling mode* on too, every row also lets through chunks the
masses refuse, picked to refill the remass tank through the MPU up to a target. With the switch off the game plays as
vanilla; the mod's OMS tab is there either way.

Before reporting a bug with the info boxes, the arm's or the drones' choice of chunks, the full cargo alarm or the
Geologist tab to the game's developers, check that it also happens without the mod.

## What it does and why
- **What:** the Geologist tab has a row for each piece of equipment that picks chunks by their ore: the HUD, each
  AR-1500 arm, each plant of MPI Tug drones or MLF Haul Drones, and the NT Mining Companion (the cargo containers' rows
  pick the processed ore they carry instead, which the mod leaves alone). Each row has its own mineral switches and
  *Minimum value*. In the game, a chunk your geologist has identified passes a row when it is worth at least the row's
  *Minimum value* and holds a mineral switched on in it. The HUD's row decides which info boxes stay full (the game
  shrinks the others, hiding their kg list and price). The arm's row decides which chunks the arm takes, and each drone
  plant's row which chunks its drones work on. With the mod's switch on, a chunk passes every row when it holds, of one
  of the minerals switched on in the mod's tab, at least the least mass set for that mineral; its value, and the row's
  own mineral switches and *Minimum value*, no longer count. The masses are the ones the info box shows, as your
  geologist estimates them.
- **One set of switches and masses for every row:** the mod's tab has a switch and a least mass for each mineral, and
  they serve every row alike. The switches start as the game's own do for a new row: every mineral on. H2O (water) has
  none: it is the chunks' filler, which the MPU turns into remass, not an ore to store, so how much of it a chunk is
  worth taking for depends on the remass tank, which Refueling mode (below) judges.
- **What a mass is worth:** after each mineral's least mass, the tab shows what that mass of it is worth at the day's
  price, to compare a mass with the *Minimum value* it replaces.
- **The geologist aboard:** the masses are the geologist's estimates, so the line at the bottom of the tab says how
  good they are. With no geologist in the dive crew it warns that the masses will have no effect: without one, no chunk
  gets an info box, so none is ever identified. Otherwise it shows the crew's *Price prediction accuracy*, the figure
  the Your Crew screen shows, with the game's own words for it. The info boxes' masses come from the same figure, off
  by up to 100 % less it, so it is a guide to set the masses lower or higher. The game already shows that figure, so
  the mod shows it as it is rather than working out one of its own.
- **The overridden controls disabled:** while the switch is on, the Geologist tab disables and dims the mineral
  switches and the *Minimum value* of the rows the mod judges, since they no longer count, as the game dims a switch a
  row can't use. They stay in place, with their values; switched off, they work again, as they were.
- **The mineral switches back to their defaults at each dive:** the switch *Start every dive with the mineral switches
  at their defaults* puts every mineral's switch back to its default when a dive starts: every mineral on, as the
  switches start. During a dive you may switch minerals off as the hold fills, to keep the arm and the drones on the
  ones still worth the space; the switches are kept with the ship, so the next dive would start with that narrowed set
  although the hold is empty again. It leaves the switch at the top and the least masses alone. Off, the switches carry
  over from one dive to the next. The simulator and the station don't count as a dive.
- **No full cargo alarm for the minerals switched off:** when a mineral's storage fills, the game blinks its row in the
  processed cargo list and sounds the ship's alarm. A mineral switched off on the tab is one you want no more of, so
  its storage filling is no news: with *Skip full cargo alarm for disabled ores* on, and the switch at the top, the
  alarm stays silent for those minerals, while their rows still blink. Switch one back on, or the switch off, and the
  alarm sounds then if its storage is still full, as when it fills.
- **Refueling mode:** the masses hide the chunks that hold little of the minerals you want, though many of them are
  mostly water, which the MPU turns into remass. With *Refueling mode* on, and the switch at the top, every row also
  lets through such chunks, picked to refill the remass tank up to *Target remass %*, so they keep a full info box and
  the arm and the drones go for them, while the chunks rich in ore stay for the station. What the MPU does with a
  chunk: it strips the water first, into remass at its remass efficiency, of which the tank takes what fits and the
  rest is vented; then it stores the chunk's mineral at its mineral efficiency, as much as that mineral's storage
  takes, and vents the rest (both efficiencies follow its speed, as the *Tuning* screen shows them). The pick:
  - only while the tank, with the remass the chunks already in the hold will give, is below the target, and only as
    many chunks as it takes to reach it;
  - only identified chunks the masses refuse, with water, not in the hold: those on screen, which you can see, and
    those the arm holds or the arm or the drones are already going for, which stay picked wherever they are, so that
    they aren't dropped halfway;
  - chunks whose minerals are all switched on come first, since you take those anyway: those that would vent the least
    ore per kg of water first (with their storage full, the MPU vents their ore), then the most mineral, then the most
    water. Each one picked uses up the storage its ore takes, per mineral or, on a ship whose hold is one store for
    every mineral, from that store, so the ones after it may vent more;
  - chunks with a mineral switched off, which you want no more of, only when none of those is left: the least of that
    mineral per kg of water first, then the most water.

  It needs an MPU that makes remass, switched on in the Mechanic tab: a line at the bottom of the tab says what stops
  it otherwise. The *Antonoff Ore Purifier* stores no ore and keeps the chunks whole, so with it no chunk vents
  anything.
- **When it applies:** every time the game asks. Each info box checks again by itself about once a second, the arm
  each time it picks a target, and each drone plant at each of its scans, so a change shows within a second, as a
  change in the Geologist tab does. A chunk not yet identified is left to the game, which judges it by the row's
  *Minimum Albedo*.
- **Why:** a chunk's value mixes every mineral in it and moves with the market. When you are after a particular
  mineral, its mass is what tells you whether a chunk is worth the trip, for you and for your arm and drones alike.
- **Settings:** on the OMS tab right after the Geologist tab.
  - The switch at the top: on, the mod's switches and masses decide; off, the Geologist tab's rows do, as without the
    mod.
  - Under it, one row per mineral of the Geologist tab's columns but H2O: its switch, its name, a slider with its least
    mass in kg, and what that mass is worth.
  - Under them, the line on the geologist aboard, brought up to date, with the worths, each time the tab shows.
  - At the bottom, *Start every dive with the mineral switches at their defaults* and *Skip full cargo alarm for
    disabled ores*, dimmed with the rows while the switch at the top is off (they still work); *Refueling mode*,
    dimmed too while the MPU can't refuel; *Target remass %*, its slider, in %, disabled while *Refueling mode* is off;
    and last, shown only while something stops Refueling mode, the line that says what.
  - The sliders are the Geologist tab's own controls: pick the value to change it, then left and right (or drag the
    slider), and accept or cancel to leave. While the switch is off the rows are dimmed, but you can still set them.
  - Pointing at a mineral's switch or a slider, or selecting it, shows what it does. With a gamepad, the D-pad goes down
    from the switch at the top into the mineral switches, up and down either column (the switches, or the sliders'
    values), left and right between a row's switch and its slider's value, down from the last row through the
    switches at the bottom to the target's value, and never leaves the tab. Where the OMS is shorter than the tab, in
    a small window, the tab scrolls: to what the D-pad selects, with the mouse wheel and with the right stick.
  - The tab doesn't explain itself: the mod's page in the users' wiki does, and the tooltips say what each mineral's
    switch and slider do.
  - They are kept with your ship, next to the Geologist tab's own settings, and saved and loaded with them. A ship
    that never had them starts from the defaults, as it does for the *Minimum value*. A ship's masses from before the
    least masses keep their thresholds: a mineral's base plus its extra mass becomes its least mass, up to the slider's
    most.
  - The defaults of the switch at the top, the switch for the start of a dive, the alarm's and Refueling mode's are
    `ENABLED`, `RESET_AT_DIVE`, `SKIP_FULL_ALARM` and `REFUELING`; each mineral slider's default, range, step and unit
    are `MIN_MASS`, and the target's `REFUEL_TARGET`, all at the top of `GeologyByMass/Settings.gd`, inside the zip.

## For modders
- Six scripts: `Code.gd` (the rule, Refueling mode and the start of a dive, a script extension of the ship),
  `OmsScreen.gd` (adding the tab, a script extension of the HUD), `GeologistTab.gd` (disabling the overridden controls,
  a script extension of the Geologist tab), `CargoManifest.gd` (the full cargo alarm, a script extension of the
  processed cargo list), `SettingsUI.gd` (the tab) and `Settings.gd` (the settings model they share).
- Script extensions (`installScriptExtension` in `ModMain.gd`, in that order) of `res://ships/ship-ctrl.gd`, the script
  of every ship (`Code.gd`), of `res://hud/Hud.gd`, the script of every ship's HUD (`hud/Hud.tscn`,
  `hud/HudBare.tscn`; `OmsScreen.gd`), of `res://hud/SystemMineralList.gd`, the Geologist tab's list of rows
  (`GeologistTab.gd`), and of `res://hud/trtl/ProcessedCargoManifest.gd`, the processed cargo list on the HUD's
  displays, in the OMS and on the *Tuning* screen (`CargoManifest.gd`). The Geologist tab's list lives only in
  `hud/OMS.tscn`, which the HUD scene holds as an instance placeholder, so it loads when a HUD builds its OMS, long
  after the mods are installed; none of the game scripts extended here preloads a scene with either list. The tag
  `group = Hud` in `Mod.manifest` names the HUD, whose Geologist tab the mod's settings and rule belong to.
- **The rows:** the Geologist tab (`hud/SystemMineralList.gd`) shows a row for every system with `mineralTargetting`,
  each kept in that system's own config, `mineralConfig` (`minerals`, `minValue`, `albedo`): the HUD's is the ship's
  `hud.config`, a hardpoint system's `weaponSlot.<slot>.config`.
- **The rule:** every system asks the ship whether a chunk passes its row: `ships/ship-ctrl.gd`
  `isValidMineralTarget(object, config)`, with the system's own `mineralConfig`. The callers: the HUD (`hud/Hud.gd`
  `isValidMineralTarget(body)`, which each info box, `hud/MineralMark.gd`, asks now and then, `mineralConfigReexamine`,
  through `hud/AutopilotOverlay.gd`; a "no" plays the box's `diminish` animation); the AR-1500 arm
  (`ships/modules/DockingArm.gd` `isValidTarget`, with `pickupOnlyMineralTargets`); the tug and haul drone plants
  (`weapons/drone-plant.gd` `scanForTarget`, after the USV-GOT recon drone's queue, which they take without asking); the
  NT Mining Companion's AI, for its cradle's row, and a ship's AI catching a chunk with its haul drones (both in
  `ship-ctrl.gd`). Mods that keep those calls follow the rule too. The mod's override, for the player's ship
  (`playerControlled`) with the switch on and a row that has `minerals` and `minValue`: an identified chunk passes when
  it holds, of some mineral switched on in the mod's tab, at least that mineral's least mass, or, with Refueling mode,
  when it is among the chunks Refueling mode picks (below), whichever row asks. `Settings.gd` `massRule()`
  reads the saved entry once per call, and gives null with the switch off, else the least mass of each mineral switched
  on, by mineral: the drone plants ask about every chunk in reach at each scan, and every read of the ship's config
  takes its lock. The row's own `minerals` and `minValue` aren't read. The masses come from the ship's
  `identifiedObjects[hash(object)][0]`, the kg per mineral the box stores (`MineralMark.gd` `scanParent`, then
  `identifyMinerals` / `identifyValue` -> `ship-ctrl.gd` `addIdentifiedObject`). Anything else (the switch off, another
  ship, a row without mineral targeting, a chunk not in `identifiedObjects`) falls through to the game's: by the value
  against `minValue` and the LIDAR return against `albedo`.
- **Refueling mode** (`Code.gd`): `_geologyByMassRefuels(object)` answers from the chunks last picked, by hash
  (`_geologyByMassChosen`), picked anew at most every `_GEOLOGY_BY_MASS_REFUEL_INTERVAL` seconds
  (`_geologyByMassChosenAt`), since each info box asks about once a second, up to 200 boxes (`hud/AutopilotOverlay.gd`
  `mineralMarkerMax`), and the drone plants ask about every chunk in reach. `_geologyByMassChoose()` picks none unless
  `Settings.gd` `isRefueling()`, and `refuelingProblem()` is empty: the ship's MPU (`mpu()`: the child the config's
  `cargo.equipment` names, `MPU_SLOT`, the MPU's `slot`, when it has a `remassEfficiency`; every MPU a ship can take
  is a child of the ship, and the ones the config doesn't name remove themselves, `MineralProcessingUnit.gd`
  `_ready`) is fitted, makes remass and is `enabled` (the Mechanic tab's switch); else the problem is the key of the
  tab's error line.
  - The MPU (`ships/modules/MineralProcessingUnit.gd` `_physics_process`, on the chunks in its area): while a chunk's
    `fillerContent` is above `_GEOLOGY_BY_MASS_WATER_LEFT`, it strips the water at its tuned speed into
    `remassEfficiency`^(2 - ratio) of remass, clamped to `reactiveMassMax`, the ratio being its tuned speed
    (`getKgps`, *Tuning*'s `TUNE_MPU_SPEED`) over `kgps`; then, with `removeChunks`, it stores mass ×
    `mineralEfficiency`^ratio × `mineralContent` of the chunk's mineral, up to `getProcessedCargoCapacity(mineral)` +
    `internalStorage` (`ship-ctrl.gd` `addProcessedCargo`), vents the rest and removes the chunk.
    `_geologyByMassEfficiencies()` gives both efficiencies, as the *Tuning* screen shows them (`getParameters`), the
    ore's 0 without `removeChunks` (the *Antonoff Ore Purifier*).
  - What is wanted: `reactiveMassMax` × `getRefuelTarget()` / 100, less `reactiveMass`, less the remass the chunks in
    the hold (`cargo`) will still give (`_geologyByMassHold()`, which also gives the ore they will still store).
  - The candidates, from `identifiedObjects` (the masses the boxes show, the water under the game's key for it,
    `WATER`): the chunks the masses refuse, with water, not in `cargo`. Those the ship holds (`temporaryCargo`: the arm
    adds its target once it locks on, `DockingArm.gd` `targetAsCargo`) or one of its systems targets
    (`systemTargets`: `DockingArm.gd`, `weapons/drone-plant.gd` with `sanbus`, the NT Mining Companion's AI through
    `aiHomeCradle`) are taken first, wherever they are (`_geologyByMassTake()`), so that the pick changing doesn't make
    a system drop its chunk; the others count only on screen (`_geologyByMassOnScreen()`: the chunk's canvas position,
    where `hud/MineralMark.gd` places its box, inside its viewport's visible rect; `project.godot` sets no stretch
    mode, so that rect is the window).
  - Those with every mineral switched on go to `_geologyByMassTakeOn()`, which takes them in the order of
    `_geologyByMassLessWaste()` (the ore vented per kg of water, `_geologyByMassVented()`, then the most mineral, then
    the most water) until their remass covers the want. Each one taken uses up what its ore takes of each store
    (`_geologyByMassUse()`: per mineral, or one store, `""`, when `processedCargoStorageType` isn't `divided`; the room
    from `_geologyByMassFree()`: the capacity plus `internalStorage`, less what is stored and the hold's ore to come),
    so a candidate's vented ore is worked out again when its turn comes, and one that now ranks below the next goes
    back in at its place (`bsearch_custom`).
  - Only with none of those, the candidates with a mineral switched off, in the order of `_geologyByMassWetter()` (the
    switched-off mineral per kg of water, then the most water), until their remass covers the want.
- **The full cargo alarm** (`CargoManifest.gd`): the list rebuilds its rows every `readEvery` seconds while it shows;
  a mineral whose stored mass reaches `getProcessedCargoCapacity` blinks, and the first time, the list sounds the
  ship's alarm (`ship-ctrl.gd` `soundAlert`) and records the mineral in `alerted`, cleared once it is below again. The
  extension's `_process`, for the player's ship, runs before the game's (Godot runs every level, the child's first): it
  records each mineral `Settings.gd` `alarmSkipped()` names in `alerted` beforehand (`_geologyByMassMarked`), so the
  game skips the alarm and still blinks the row, and clears what it recorded once the mineral is no longer skipped, so
  the game sounds the alarm then if the mineral is still full.
- **The start of a dive** (`Code.gd` `_ready`): a dive starts in the ring scene, whose `Game.gd` `_ready` builds the
  player's ship anew (`_respawn_ship` -> `CurrentGame.recreatePlayerShip`, which hands it the saved config itself,
  `state.ship.config`) with `zone` "rings" and `initialize` true, then adds it to the tree. The HUD is a child of the
  ship, so by the ship's `_ready` it has made its `mineralConfig`, where the settings live. For such a ship
  (`playerControlled`), `Settings.gd` `diveStarted()` puts every mineral's switch back to its default while
  `RESET_AT_DIVE` is on. The game's other builds of the player's ship don't match: the station's
  (`enceladus/Enceladus.gd`, `Upgrades.gd`, no zone), the simulator's (`zone` "sim") and the copy that replaces it
  after a teleport mid-dive (`_respawn_ship` with `previous` sets `initialize` false). A save always loads at the
  station (`menu/TitleMenu.gd`), so only a new dive reaches the ring scene. The mod's tab is built later, on the ship's
  `instance` (deferred), so it shows the switches as the dive's start left them.
- **The tab:** the HUD builds the OMS (`hud/OMS.tscn`) in `instance()`, replacing its `Inventory` placeholder. The
  mod's `instance()` (`OmsScreen.gd`) calls the parent's, then adds its tab with `call_deferred`: a preheated ship's
  HUD calls `instance()` from its `_ready` before it loads `mineralConfig` from the ship, and the tab shows the values
  stored there. Only a HUD with `mineralTargetting` gets it, since the settings go next to that HUD's row. The tab goes
  into the OMS's own `tabsPath` (`hud/OMS.gd`), right after `CREW_OCCUPATION_GEOLOGIST`, once per OMS, and copies that
  tab's `theme` and `rect_clip_content`. Its node name is its title key, which the game's
  TabContainer draws translated, as it draws the role tabs' keys. Nothing in the game refers to the OMS's tabs by
  index. The tab is a `Tabs` node, as every OMS page is, built from the Geologist tab's own parts
  (`hud/SystemMineralList.gd`): `hud/components/MineralSystemToggle.tscn` for the switch at the top and each mineral's,
  `hud/components/MineralLabel.tscn` for the names (coloured from `CurrentGame.specificMineralColors`, without focus)
  and `hud/components/PriceLabel.tscn`, the *Minimum value* control, for the sliders, with the mod's format
  (`SLIDER_FORMAT` and the unit, a `%` written twice since the control formats with it), range, step and bar width
  (`SLIDER_WIDTH` in `SettingsUI.gd`), and its tooltip on both the bar (`GAME_SLIDER_BAR`) and the value
  (`GAME_SLIDER_VALUE`, the button the D-pad lands on). At the bottom, under the line on the geologist: the switch for
  the start of a dive (`_resetAtDive`), the alarm's (`_skipAlarm`) and Refueling mode's (`_refueling`), each the same
  switch with its label beside it (`_switch()`), the first two dimmed with the grid while the switch at the top is off,
  Refueling mode's too while `refuelingProblem()` names a problem; the target's name and slider in one row
  (`_refuelTargetRow`, `_refuelTarget`), dimmed as Refueling mode's row, and also dimmed and disabled (its value's
  button `disabled`, its bar not `editable`) while Refueling mode is off; last, `_refuelingError`, the problem's text,
  shown only while there is one, so nothing above it moves (`_dim()`). The tab's parts stand `SECTION_SPACING` apart,
  less than the OMS theme's gap, so that they fit the OMS's height in more windows: the game draws its UI in screen
  pixels (`project.godot` sets no stretch mode), so the OMS is shorter in a smaller window. There they scroll: they are
  in the game's own scroll container (`GAME_SCROLL`, `enceladus/ScrollWithAnalog.gd`, which also scrolls with the right
  stick, `ui_scroll_up2` / `ui_scroll_down2`, as the OMS's Pilot tab has it), set as the Mechanic tab's
  (`hud/OMS.tscn`): `follow_focus`, so the D-pad brings what it selects into view, and no sideways scrolling. The
  released game draws no Godot tooltips: the control's own tooltip node (`menu/sfx/PlaySoundsOnTheseButtons.tscn`,
  `GAME_TOOLTIP`) shows them on hover and on focus, and each mineral switch gets one of its own. A grid of four columns, one row per
  mineral: the switch, the name, the least mass slider and what that mass is worth at the day's price
  (`CurrentGame.getMineralMarketPricePerKg`, as the info box prices a chunk, shown as `VALUE_FORMAT`), which follows
  its slider. Under it, the line on the geologist aboard (`_geologistLine()`): with no geologist (`GAME_GEOLOGIST`) in
  the dive crew (`CurrentGame.getCrewNumberWithRole`), `NO_GEOLOGIST`; else the crew's Price prediction accuracy as the
  Your Crew screen shows it (`enceladus/CurrentCrewManagement.gd` `fillStats`): the stat `GAME_PREDICTION` of
  `CurrentGame.getCrewStats()` (the dive crew's best talent, morale included), times 100, as `PREDICTION_FORMAT`, the
  format of that screen's `GeologistPredictionValue` (`enceladus/Crew.tscn`), after the game's own text for its name,
  the same key, joined by `STAT_FORMAT`. So the line comes translated in every language the game has. The info box's
  mass error comes from the same stat: within ±(1 - the stat) (`hud/MineralMark.gd` `_ready`,
  `CurrentGame.getGeologistAccurancy`). `menu/TabsWithGamepadControl.gd` focuses the switch at the top when the tab is
  chosen. The D-pad's way from there (`_linkFocus()`, set as `hud/SystemMineralList.gd` `adjustFocus` sets the
  Geologist tab's): down to the first mineral's switch; up and down a column, the switches or the sliders' values, in
  the rows' order, the first row's leading back up to the switch at the top; left and right between a row's switch and
  its slider's value (`focus_neighbour_*`); down from the last row, either column, through the switches at the bottom
  to the target's value, which takes the focus even disabled, and back up the same way. At the ends and the outer
  sides a control is its own neighbour, so the focus never leaves the tab, and once A turns a value into its bar, left
  and right are the bar's. The values are filled in when the tab enters the tree and whenever it shows, only where they
  differ (`_press()`, `_move()`), so opening it stores nothing; the worths, the geologist's line and what the MPU allows
  follow the day's prices, the crew and the ship each time.
- **The overridden controls disabled** (`GeologistTab.gd`): the list builds a row per system in `updateSystems`: a
  mineral switch per mineral (`hud/components/MineralSystemToggle.tscn`, whose `toggled` reaches the list's `toggle`
  with the row's system bound) and a Minimum value control at the end (`hud/components/PriceLabel.tscn`), which it
  disables for a system with `onlyMinerals` and without `oreValueFilter` (the cargo containers' docks, whose switches
  pick the processed ore they take); disabled, the control hides its slider and its value (`PriceLabel.gd`
  `_setDisabled`). Every row it leaves enabled is judged by the ship's rule (the HUD, the arm, the tug and haul plants,
  the NT Mining Companion), so with the switch on, for the player's ship, the extension disables those rows' mineral
  switches (`disabled`) and their Minimum value's button (`_GEOLOGY_BY_MASS_VALUE`, which would open its bar,
  `RepeatingHSlider.gd` `_on_Label_pressed`) and bar (`_GEOLOGY_BY_MASS_BAR`, `editable` off, so the mouse can't drag
  it), and dims each with the list's own `modulateDisabled`, as the game dims a switch a row can't use; `PriceLabel.gd`'s
  own `disabled` would hide them. Off, it puts each back as the game set it, recorded on the control, in node meta
  (`_GEOLOGY_BY_MASS_GAME`), the first time. The controls keep their focus, as the game's disabled switches do, so the
  D-pad still crosses them. It finds the controls by their connections to the list (`_geologyByMassControls()`): the
  Minimum values by `valueChanged` to `value`, which tells them from the Minimum Albedo controls (the same script,
  connected to `albedo`), the switches by `toggled` to `toggle`, each with its row's system, and leaves out the rows
  `updateSystems` has queued for freeing. It applies at the end of `updateSystems`, and from `_process` on a change:
  the game processes the list only while it shows (`_visibilityChanged`), and the mod's switch is on another tab, so
  the change shows when the Geologist tab does. It stores nothing.
- **The settings model** (`Settings.gd`, a `Reference`): made from the ship, since the values belong to it, by each
  script that reads them, on first use: the ship's rule (`Code.gd`), the HUD's tab (`OmsScreen.gd`), the Geologist
  tab (`GeologistTab.gd`) and the processed cargo list (`CargoManifest.gd`). They read and write the same entry, so a
  change on the tab applies at once, with no signal. `ENABLED`, `RESET_AT_DIVE`, `SKIP_FULL_ALARM`, `REFUELING`,
  `MINERAL_SWITCH`, `MIN_MASS` and `REFUEL_TARGET` describe the switch at the top, the switch for the start of a dive,
  the alarm's, Refueling mode's, the mineral switches, their sliders and the target (label, which is the tooltip of a
  mineral's switch and slider; for the switches, their default; for the sliders, default, min, max, step and unit; one
  description for every mineral); `REFUELING_NO_MPU`, `REFUELING_NO_REMASS` and `REFUELING_MPU_OFF` are the error
  line's texts. `minerals()` lists the minerals with a row: every mineral of `CurrentGame.mineralPrices` but `WATER`,
  in the order of the Geologist tab's columns. `isEnabled()` / `setEnabled(how)`, `isResetAtDive()` /
  `setResetAtDive(how)`, `isSkipFullAlarm()` / `setSkipFullAlarm(how)`, `isRefuelingMode()` / `setRefuelingMode(how)`,
  `getRefuelTarget()` / `setRefuelTarget(percent)` (in % as the slider shows it), `diveStarted()` (with
  `RESET_AT_DIVE` on, every mineral's switch set to its default, `mineralDefault(mineral)` below, each written only on
  a change), `isMineralOn(mineral)` / `setMineralOn(mineral, how)`, whose default
  (`mineralDefault(mineral)`) is the game's own for a new row (`CurrentGame.traceMinerals`, as `Hud.gd`,
  `DockingArm.gd` and `drone-plant.gd` `_ready` start theirs), `getMinMass(mineral)` / `setMinMass(mineral, kg)`, and
  `massRule()`, the same reads for the rule with the entry read once (above); `alarmSkipped()`, the minerals switched
  off while the switch at the top and the alarm's are on, else none, read once for the list, which asks every frame;
  `isRefueling()`, the switch at the top and Refueling mode's both on; `mpu()` and `refuelingProblem()` (above).
  Reading never writes, and gives the defaults where nothing is stored; a slider's value is clamped and snapped to the
  step, a switch that isn't a bool and a value that isn't a number give the default, so a save edited by hand can't
  break anything; a setter writes only a change.
  `available()`: the ship's HUD has made its `mineralConfig` (a HUD with mineral targeting). `modId()`, `modName()`
  and `modVersion()` read `Mod.manifest`. Scripts reach it through the preload constant `GeologyByMass`, never
  `Settings`, which would hide the game's autoload.
- **Where they are kept:** in the HUD's `mineralConfig`, the dict the ship's config holds as `hud.config`
  (`HUD_CONFIG`; `Hud.gd` `_ready`), under the mod's id from `Mod.manifest`, changed in place as `Hud.gd`
  `setMinValue` changes the *Minimum value*. So the game saves, loads and carries them with the ship
  (`CurrentGame.state.ship.config`, written as JSON, so numbers come back as floats). The entry holds `formatVersion`
  (`FORMAT_VERSION`), `modVersion`, `enabled`, `resetAtDive`, `skipFullAlarm`, `refueling`, `refuelTarget` (in %),
  `minMass` (kg by mineral) and `mineralOn` (on or off by mineral), every mineral's written at each change. Format 4
  had H2O among the minerals of `minMass` and `mineralOn`, which is ignored and dropped at the next change; before
  format 5 there were no `skipFullAlarm`, `refueling` and `refuelTarget`, which read as their defaults. Format 3 kept
  the switch for the start of a dive as `allAtDive`,
  which reads as `resetAtDive`; an entry with neither reads it as its default. Format 1 kept each mineral's least mass
  in `minMass` too; format 2 kept a base for every mineral in `baseMass` and each mineral's extra mass on top of it in
  `extraMass`: an entry with `extraMass` reads each least mass as the base plus the extra, clamped to the slider's
  range, which keeps every threshold up to the slider's most. Neither had `mineralOn`, which reads as the defaults. The
  next change rewrites the entry in the current format. The game reads only its own keys there (`minerals`,
  `minValue`, `albedo`). A saved key renamed without a migration, or a new id, would lose the saved values.
- Overrides, ordinary functions that fall through to the parent with `.name()`: `isValidMineralTarget(object, config)`
  in `Code.gd`, `instance()` in `OmsScreen.gd`, `updateSystems(systems)` in `GeologistTab.gd`. `Code.gd` also has a
  `_ready`, and `GeologistTab.gd` and `CargoManifest.gd` a `_process`: Godot runs those at every level, so none calls
  the parent's.
- Members of `Code.gd`: `GeologyByMass` (preload), `_GEOLOGY_BY_MASS_REFUEL_INTERVAL`, `_GEOLOGY_BY_MASS_WATER_LEFT`,
  `_geologyByMassSettings`, `_geologyByMassChosen`, `_geologyByMassChosenAt`, `_geologyByMass()`,
  `_geologyByMassPasses()`, `_geologyByMassRefuels()`, `_geologyByMassEfficiencies()`, `_geologyByMassHold()`,
  `_geologyByMassChoose()`, `_geologyByMassTake()`, `_geologyByMassTakeOn()`, `_geologyByMassLessWaste()`,
  `_geologyByMassWetter()`, `_geologyByMassOnScreen()`, `_geologyByMassUse()`, `_geologyByMassVented()` and
  `_geologyByMassFree()`. Of `OmsScreen.gd`: `GeologyByMass` and `_GEOLOGY_BY_MASS_UI` (preloads),
  `_GEOLOGY_BY_MASS_TAB`, `_GEOLOGY_BY_MASS_AFTER`, `_geologyByMassSettings`, `_geologyByMass()` and
  `_addGeologyByMassTab()`. Of `GeologistTab.gd`: `GeologyByMass` (preload), `_GEOLOGY_BY_MASS_VALUE`,
  `_GEOLOGY_BY_MASS_BAR`, `_GEOLOGY_BY_MASS_GAME`, `_geologyByMassSettings`, `_geologyByMassOverridden`,
  `_geologyByMass()`, `_geologyByMassOverride()` and `_geologyByMassControls()`. Of `CargoManifest.gd`: `GeologyByMass`
  (preload), `_geologyByMassSettings`, `_geologyByMassMarked` and `_geologyByMass()`.
- **Stacking.** Other mods may extend the same game scripts: the engine's callbacks (`_ready`, `_process`) never call
  the parent's, since Godot runs every level by itself; `isValidMineralTarget` falls through to the parent's wherever
  the mod's rule doesn't apply, and `instance()` and `updateSystems` call the parent's first; `CargoManifest.gd` only
  adds to the list's `alerted` what it clears again; the members listed above all carry the mod's name. Whatever asks
  the ship's rule follows it.
- Tested only outside the game, in a headless Godot 3.6 (the `geology` suite of the repository's test harness): the
  rule on ships of the game's `ship-ctrl.gd`, out of the tree, with the HUD's row and an arm's or drone plant's row,
  compared with the game's own script where the game decides; Refueling mode's pick on such ships, with chunks on and
  off screen, in the hold, held or targeted, a stub of the MPU and every storage case; the alarm with the game's
  `ProcessedCargoManifest.gd` on a stub ship; the start of a dive on such ships, built as `Game.gd`
  builds the player's, the station's, the simulator's and a teleport's copy; the tab with the game's `Hud.gd`, `OMS.gd`,
  `TabsWithGamepadControl.gd`, `PriceLabel.gd`, `RepeatingHSlider.gd`, `MineralLabel.gd`, `MineralSystemToggle.gd` and
  `PlaySoundsOnTheseButtons.gd`, an OMS built as its scene nests the tabs, and stubs of the ship and of `CurrentGame`,
  with the D-pad's way through the tab and the line on the geologist for every Education level and with morale; the
  Geologist tab with the game's `SystemMineralList.gd` in that OMS, with rows for the HUD, an arm and a cargo
  container's dock. The real check is playing the game.

## Install
1. In the game folder (next to `Delta-V.exe`), create a folder named `mods`.
2. Put the mod's zip in it, and remove any other version of the mod from there: they would all load. Do not unzip it.
3. Launch the game with `--enable-mods`.

Mods are unofficial and can break after game updates. Keep a backup of your save.

## About
Made with the help of AI (Claude, by Anthropic).
Licensed under the MIT License.

## Disclaimer
ΔV: Rings of Saturn is made and owned by Kodera Software. The game's name, and everything from the game this mod uses
or shows, belong to Kodera Software.

The author of this mod has no tie of any kind to the game or to Kodera Software. Kodera Software didn't make,
check or approve this mod, and doesn't support it.

This mod is provided as is, for free, and without warranty of any kind, express or implied: use it at your own risk.
The MIT License it is licensed under says so in full.
