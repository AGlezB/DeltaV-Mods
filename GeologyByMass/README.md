# GeologyByMass - ΔV: Rings of Saturn

Judges the ore your geologist identifies by the mass of each mineral in it instead of its value, as set on a new tab
of the OMS.

## Warning
This mod changes how the game plays. Compared to vanilla, while the switch on the mod's OMS tab is on, a chunk your
geologist has identified passes every row of the Geologist tab (the HUD's, the arm's, the drones', the NT Mining
Companion's) when it holds enough mass of a mineral switched on in the mod's tab, whatever the chunk is worth: the
rows' own mineral switches and *Minimum value* no longer count. So the masses decide which chunks keep a full info box,
and which ones the arm and the drones go for, and an info box shows its chunk's value along with its kg, without the
game's wait. With *Refueling mode* on too, the rows also let through chunks the masses
refuse, as fuel to refill the remass tank through the MPU up to a target: the info boxes and the arm every such chunk,
each box coloured by how much of its chunk would be wasted, the drones and the NT Mining Companion the best ones. With
*Auto-disable ores when full* on, the mod also switches a mineral off on its tab when that mineral's ore comes into its
full storage, and back on once it has room again, and with the *Iron rule* on too, it sets iron's switch to keep the
iron set aboard, and no more. With the switch off, or *Bypass mode* on, the game plays as vanilla; the mod's OMS tab
is there either way.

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
- **The value with the kg:** the game's info box shows its chunk's kg first, and its value only seconds later. While
  the mod applies, the masses decide, not the value, so a box shows its value along with its kg. The game records the
  chunk twice, with its kg and then with its value, and the box now records it once, with both: the *Geologist* tab's
  mineral map, which keeps the latest finds of each mineral, keeps more chunks before it forgets the oldest. A box the
  HUD's row doesn't let through shrinks that much sooner, since the game shrinks a box only once it has shown in full.
  A box keeps the way it was made: one made while the mod doesn't apply shows the game's wait.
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
- **Minerals switched off when their storage is full:** once a mineral's storage is full, the MPU vents any more of it,
  so the chunks taken for it only waste the arm's and the drones' time. With *Auto-disable ores when full* on, and the
  switch at the top, the mod switches a mineral off on the tab whenever its ore comes into its storage while that is
  full, in the same step that stores the ore, so its alarm follows *Skip full cargo alarm for disabled ores*. That is
  each chunk the MPU finishes: a mineral you switch back on by hand while its storage is full goes off again with its
  next ore, and a storage that filled while the mod didn't apply switches its mineral off with its next ore. A mineral
  it switched off goes back on once its storage has the free space set under it, *Free space to re-enable*, for the
  minerals used up a little at a time (the Fabrication Plant prints slugs and drone parts from stored ore), so one
  missing kilo doesn't switch it back on. A mineral you switch off by hand is never switched back on: you may want only
  so much of it. *Start every dive with the mineral switches at their defaults* forgets what it switched off. On a ship
  whose minerals share one storage, a full storage says nothing about one mineral, so there the switch and everything
  that goes with it are dimmed and disabled, and it does nothing.
- **Counting the chunks in the hold:** the chunks already in the hold will fill the storage too, once the MPU gets to
  them, so by the time the storage is full, the arm and the drones may have brought in many more chunks of that
  mineral, all to be vented. With *Count chunks in the cargo hold* on too, the ore those chunks will give counts as
  stored: a mineral goes off as soon as a chunk of it comes into the hold and, with the others there, fills its
  storage, and back on only once the storage has the free space set beyond that ore. Each chunk counts by what the MPU
  will store of it: its real mineral content, not the info box's estimate, at the MPU's ore efficiency.
- **The Iron rule:** iron weighs the ship down for little value, so you may want none of it, or only a little for the
  Fabrication Plant, which prints nanodrone parts and mass driver slugs from it. With the *Iron rule* on too, iron's
  switch is the mod's: on while the ship holds less iron than the amount set beside it (with the hold's iron, while
  *Count chunks in the cargo hold* counts it), off from that amount on, so the ship keeps that much iron and takes no
  more; at 0, iron's switch stays off. A change to iron's switch by hand is set back at the next check; switched off,
  the rule leaves iron's switch as it is, yours again. The amount goes no higher than the ship's iron storage holds.
- **Which minerals you switched off:** while *Auto-disable ores when full* is on, a mineral you switched off by hand
  says *MANUAL* after its worth, so you can tell it from those the mod switched off, which it switches back on.
- **Bypass mode:** the switch at the top is kept with the ship, so switching it off for a while in a dive, to let the
  game judge the chunks, carries over into the next dive if you forget to switch it back on. *Bypass mode* does the
  same for the rest of the dive only: it is never saved, every dive starts with it off, and the mod's settings stay as
  they are. While it is on, the mod acts as with its switch at the top off: the Geologist tab's rows judge the chunks
  and their controls work again, and there are no Refueling mode picks, no skipped alarms, and no minerals switched off
  or back on (a storage that fills meanwhile switches its mineral off with its next ore once Bypass mode is off).
- **Refueling mode:** the masses hide the chunks that hold little of the minerals you want, though many of them are
  mostly water, which the MPU turns into remass. With *Refueling mode* on, and the switch at the top, the rows also let
  through such chunks, as fuel to refill the remass tank up to *Target remass %*, while the chunks rich in ore stay for
  the station. What the MPU does with a chunk: it strips the water first, into remass at its remass efficiency, of
  which the tank takes what fits and the rest is vented, but leaves the last of it (it stops once the chunk is almost
  all ore, or very light); then it stores the chunk's mineral at its mineral efficiency, as much as that mineral's
  storage takes, and vents the rest (both efficiencies follow its speed, as the *Tuning* screen shows them).
  - **What counts as fuel:** only while the tank, with the remass the chunks already in the hold will give, is below
    the target. The chunks the arm holds don't count, since it can still lose them. Once the target is reached, nothing
    counts until more than one step of the target's slider is wanted again: every chunk taken in brings the remass
    wanted down and every burn takes it back up, so without that gap the info boxes would shrink and grow back over and
    over at the target. The candidates are the identified chunks the masses refuse, with water the MPU will strip, not
    in the hold.
  - **The info boxes and the arm take every candidate,** wherever it is: reaching a chunk costs remass, which the mod
    can't weigh, so a chunk right ahead may be a better pick than a better one behind, and you choose among them by
    flying. Each candidate's info box shows how much of the chunk would be wasted against its water, on its border and
    its text: green for nothing, through yellow, to red for nearly all of it. Wasted is the ore the MPU would vent, its
    storage full once the hold has given its ore, and every mineral switched off in the tab, which you want no more of.
    Iron the Iron rule has switched off is worse to take than ore to vent: the ship already holds the iron you want. So
    while the rule acts, the boxes of the chunks without that iron go from green to yellow, and those with it from
    yellow to red, each by how much of it would be wasted: every box with unneeded iron is redder than every box
    without. The colours are dimmer than the game's boxes, so the boxes of the chunks that pass on mass stand out among
    them. The arm reaches only what is close, so it takes what you fly it to.
  - **The drones and the NT Mining Companion take the best,** since they fly out for their chunks: only as many as it
    takes to reach the target, among those on screen, which you can see, and those the arm holds or the arm or the
    drones are already going for, which stay picked wherever they are, so that they aren't dropped halfway. Chunks
    whose minerals are all switched on come first, since you take those anyway: those that would vent the least ore
    per kg of water first (with their storage full, the MPU vents their ore), then the most water, for the fewest
    trips, then the most mineral. Each one picked uses up the storage its ore takes, per mineral or, on a ship whose
    hold is one store for every mineral, from that store, so the ones after it may vent more. Chunks with a mineral
    switched off come only after all of those, while what is wanted isn't covered yet, and chunks with iron the Iron
    rule has switched off only after all of those: the least of that mineral, or of that iron, per kg of water first,
    then the most water.
  - **At least the Transit reserve:** the HUD's *Transit reserve* is the remass the trip back burns on the main drives,
    at the ship's mass, cargo included; without it, the xenon drive flies the rest, slower. With *At least the Transit
    reserve* on, the target is the *Transit reserve* where that is more than *Target remass %*, never more than the
    tank, so a heavy hold raises it.

  It needs an MPU that makes remass, switched on in the Mechanic tab: a line at the bottom of the tab says what stops
  it otherwise. The *Antonoff Ore Purifier* stores no ore and keeps the chunks whole, so with it no chunk vents
  anything.
- **When it applies:** every time the game asks. Each info box checks again by itself about once a second, the arm
  each time it picks a target, and each drone plant at each of its scans, so a change shows within a second, as a
  change in the Geologist tab does; a fuel chunk's box asks for its colour every half second. A chunk not yet
  identified is left to the game, which judges it by the row's *Minimum Albedo*.
- **Why:** a chunk's value mixes every mineral in it and moves with the market. When you are after a particular
  mineral, its mass is what tells you whether a chunk is worth the trip, for you and for your arm and drones alike.
- **Settings:** on the OMS tab right after the Geologist tab.
  - The switch at the top: on, the mod's switches and masses decide; off, the Geologist tab's rows do, as without the
    mod.
  - Under it, one row per mineral of the Geologist tab's columns but H2O: its switch, its name, a slider with its least
    mass in kg, what that mass is worth and, while *Auto-disable ores when full* is on, *MANUAL* after a mineral
    switched off by hand. A least mass saved above the slider's most reads as the most.
  - Under them, the line on the geologist aboard, brought up to date, with the worths, each time the tab shows.
  - At the bottom: *Start every dive with the mineral switches at their defaults*; *Auto-disable ores when full*, with
    *Count chunks in the cargo hold* on its right; *Free space to re-enable*, its slider, in kg; the *Iron rule*, with
    the iron to keep on its right, in kg, its slider reaching no higher than the ship's iron storage; *Skip full cargo
    alarm for disabled ores*; *Refueling mode*, dimmed while the MPU can't refuel; *Target remass %*, its slider, in %,
    with *At least the Transit reserve* on its right, both disabled while *Refueling mode* is off; *Bypass mode*; and
    last, shown only while something stops Refueling mode, the line that says what. *Count chunks in the cargo hold*,
    the free space and the *Iron rule* are disabled while *Auto-disable ores when full* is off, the iron to keep also
    while the *Iron rule* is off, and all four, with *Auto-disable ores when full*, are dimmed and disabled on a ship
    whose minerals share one storage.
  - While the switch at the top is off, or *Bypass mode* on, everything but those two switches is dimmed, and still
    works; *Bypass mode* is dimmed while the switch at the top is off.
  - The sliders are the Geologist tab's own controls: pick the value to change it, then left and right (or drag the
    slider), and accept or cancel to leave.
  - Pointing at a mineral's switch or a slider, or selecting it, shows what it does. With a gamepad, the D-pad goes down
    from the switch at the top into the mineral switches, up and down either column (the switches, or the sliders'
    values), left and right between a row's switch and its slider's value, down from the last row through the
    switches and sliders at the bottom to *Bypass mode*, right from one of them to the second control on its row and
    back left, and never leaves the tab. Where the OMS is shorter than the tab, in a small window, the tab scrolls: to
    what the D-pad selects, with the mouse wheel and with the right stick.
  - The tab doesn't explain itself: the mod's page in the users' wiki does, and the tooltips say what each mineral's
    switch and slider do.
  - They are kept with your ship, next to the Geologist tab's own settings, and saved and loaded with them. A ship
    that never had them starts from the defaults, as it does for the *Minimum value*. A ship's masses from before the
    least masses keep their thresholds: a mineral's base plus its extra mass becomes its least mass, up to the slider's
    most.
  - The defaults of the switch at the top, the switch for the start of a dive, *Auto-disable ores when full*, *Count
    chunks in the cargo hold*, the *Iron rule*, the alarm's, Refueling mode's and *At least the Transit reserve* are
    `ENABLED`, `RESET_AT_DIVE`, `AUTO_DISABLE`, `COUNT_HOLD`, `IRON_RULE`, `SKIP_FULL_ALARM`, `REFUELING` and
    `REFUEL_TRANSIT`, and what *Bypass mode* is at the start of a dive `BYPASS`; each mineral slider's default, range,
    step and unit are `MIN_MASS`, the target's `REFUEL_TARGET` (whose step is also the gap before Refueling mode starts
    again), the iron to keep's `IRON_TARGET`, and the free space's `REENABLE_FREE` (its values are powers of ten: the
    slider shows 10 to its value, in kg), all at the top of `GeologyByMass/Settings.gd`, inside the zip. The info boxes'
    colours are `_GEOLOGY_BY_MASS_SHADES`, dimmed by `_GEOLOGY_BY_MASS_SHADE_BRIGHTNESS`, at the top of
    `GeologyByMass/InfoBox.gd`; where the boxes of the chunks with iron the Iron rule has switched off start on their
    scale is `_GEOLOGY_BY_MASS_IRON_SHADE`, at the top of `GeologyByMass/Code.gd`.

## For modders
- Seven scripts: `Code.gd` (the rule, Refueling mode, the minerals switched off when their storage is full, the Iron
  rule and the start of a dive, a script extension of the ship), `OmsScreen.gd` (adding the tab, a script extension of
  the HUD), `GeologistTab.gd` (disabling the overridden controls, a script extension of the Geologist tab),
  `CargoManifest.gd` (the full cargo alarm, a script extension of the processed cargo list), `InfoBox.gd` (the value
  shown with the kg, and the colours of the fuel chunks' info boxes, a script extension of the info box),
  `SettingsUI.gd` (the tab) and `Settings.gd` (the settings model they share).
- Script extensions (`installScriptExtension` in `ModMain.gd`, in that order) of `res://ships/ship-ctrl.gd`, the script
  of every ship (`Code.gd`), of `res://hud/Hud.gd`, the script of every ship's HUD (`hud/Hud.tscn`,
  `hud/HudBare.tscn`; `OmsScreen.gd`), of `res://hud/SystemMineralList.gd`, the Geologist tab's list of rows
  (`GeologistTab.gd`), of `res://hud/trtl/ProcessedCargoManifest.gd`, the processed cargo list on the HUD's
  displays, in the OMS and on the *Tuning* screen (`CargoManifest.gd`), and of `res://hud/MineralMark.gd`, the info box
  by each identified chunk (`InfoBox.gd`). The Geologist tab's list lives only in `hud/OMS.tscn`, which the HUD scene
  holds as an instance placeholder, so it loads when a HUD builds its OMS, long after the mods are installed; the info
  box's scene, `hud/MineralMark.tscn`, is held by the HUD's displays (`hud/Display-*.tscn`), which load with a ship;
  none of the game scripts extended here preloads a scene with either list or a display. The tag `group = Hud` in
  `Mod.manifest` names the HUD, whose Geologist tab the mod's settings and rule belong to.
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
  (`playerControlled`) while the mod applies and with a row that has `minerals` and `minValue`: an identified chunk
  passes when it holds, of some mineral switched on in the mod's tab, at least that mineral's least mass, or, with
  Refueling mode, when Refueling mode lets it through that row (below). `Settings.gd`
  `massRule()` reads the saved entry once per call, and gives null while the mod doesn't apply (`applies()`: the switch
  off, or *Bypass mode* on), else the least mass of each mineral switched on, by mineral: the drone plants ask about
  every chunk in reach at each scan, and every read of the ship's config takes its lock. The row's own `minerals` and
  `minValue` aren't read. The masses come from the ship's `identifiedObjects[hash(object)][0]`, the kg per mineral the
  box stores (`MineralMark.gd` `scanParent`, then `identifyMinerals` / `identifyValue`, or `identifyValue` alone in a
  box made while the mod applies, see the info box below -> `ship-ctrl.gd` `addIdentifiedObject`). Anything else (the
  mod not applying, another ship, a row without mineral targeting, a chunk not in `identifiedObjects`) falls through to
  the game's: by the value against `minValue` and the LIDAR return against `albedo`.
- **Refueling mode** (`Code.gd`): `_geologyByMassRefuels(object, config)` answers from what was last worked out
  (`_geologyByMassRefresh()`), anew at most every `_GEOLOGY_BY_MASS_REFUEL_INTERVAL` seconds (`_geologyByMassChosenAt`),
  since each info box asks about once a second, up to 200 boxes (`hud/AutopilotOverlay.gd` `mineralMarkerMax`), and
  the drone plants ask about every chunk in reach: for the wide rows (`_geologyByMassWideRows`), every candidate
  (`_geologyByMassFuel`, by hash), for the others the pick (`_geologyByMassChosen`, by hash). `_geologyByMassChoose()`
  works out both, and gives none unless `Settings.gd` `isRefueling()`, and `refuelingProblem()` is empty: the ship's
  MPU (`mpu()`: the piece the config's `cargo.equipment` names, `MPU_SLOT`, the MPU's `slot`, when it has a
  `remassEfficiency`; every MPU a ship can take is one of its pieces, and the ones the config doesn't name remove
  themselves, `MineralProcessingUnit.gd` `_ready`) is fitted, makes remass and is `enabled` (the Mechanic tab's
  switch); else the problem is the key of the tab's error line. The ship's pieces (`pieces()`) are where the game looks
  for its systems (`ship-ctrl.gd` `getSystemsFiredBy`): the ship's children, and the pieces on a part that moves,
  which the ship keeps in `externalSystems` instead (`registerExternal`: the EIME's MPUs on its claws,
  `ships/EIME.tscn`; the *ND-LIS Kitsune*'s hardpoint on its front, `ships/kitsune.tscn`).
  - The MPU (`ships/modules/MineralProcessingUnit.gd` `_physics_process`, on the chunks in its area): while a chunk's
    `fillerContent` is above `_GEOLOGY_BY_MASS_WATER_LEFT` and its mass above `_GEOLOGY_BY_MASS_MASS_LEFT`, it strips
    the water at its tuned speed into `remassEfficiency`^(2 - ratio) of remass, clamped to `reactiveMassMax`, the ratio
    being its tuned speed (`getKgps`, *Tuning*'s `TUNE_MPU_SPEED`) over `kgps`; then, with `removeChunks`, it stores
    mass × `mineralEfficiency`^ratio × `mineralContent` of the chunk's mineral, up to
    `getProcessedCargoCapacity(mineral)` + `internalStorage` (`ship-ctrl.gd` `addProcessedCargo`), vents the rest and
    removes the chunk, with the water still in it. `_geologyByMassStripped()` gives the water it strips: down to the
    larger of the mass left with `_GEOLOGY_BY_MASS_WATER_LEFT` of water and `_GEOLOGY_BY_MASS_MASS_LEFT`.
    `_geologyByMassEfficiencies()` gives both efficiencies, as the *Tuning* screen shows them (`getParameters`), the
    ore's 0 without `removeChunks` (the *Antonoff Ore Purifier*).
  - What is wanted: the target, less `reactiveMass`, less the remass the chunks in the hold (`cargo`) will still give
    (`_geologyByMassHold()`, which also gives the ore they will still store; only the chunks it can still claim, since
    the MPU queues a finished chunk for removal before it leaves `cargo`). The chunks the arm holds (`temporaryCargo`,
    not in `cargo` yet) don't count, since it can still lose them. The target is `reactiveMassMax` ×
    `getRefuelTarget()` / 100, or with `isRefuelTransit()` the HUD's *Transit reserve* where that is more
    (`sensorGet("return.fuel")`: `ship-ctrl.gd` `getRemassRequiredForDv` for `CurrentGame.dvToEnceladus` at the ship's
    mass, cargo included), never more than `reactiveMassMax`. The restart gap (`_geologyByMassFueling`): once nothing
    is wanted, nothing is let through until more than `reactiveMassMax` × `REFUEL_TARGET`'s `step` / 100 is wanted,
    then down to none again.
  - The candidates, from `identifiedObjects` (the masses the boxes show, the water under the game's key for it,
    `WATER`): the chunks the masses refuse, with water the MPU will strip, not in `cargo`. Each one's shade goes in
    `_geologyByMassFuel` before any is taken, from its waste share: the kg wasted, the ore the MPU would vent
    (`_geologyByMassVented()`, from what its ore switched on takes of each store, `_geologyByMassUse()`) and its
    minerals switched off, over those and its water stripped. While the Iron rule acts (`Settings.gd` `ironRuling()`)
    and has switched iron off (no `IRON` in `massRule()`), a candidate's iron (`iron`) is unneeded: the shade of one
    without it is the share × `_GEOLOGY_BY_MASS_IRON_SHADE`, and of one with it `_GEOLOGY_BY_MASS_IRON_SHADE` + the
    share × (1 - `_GEOLOGY_BY_MASS_IRON_SHADE`), so every box with unneeded iron is redder than every box without.
    Otherwise the shade is the share.
  - **The wide rows** (`_geologyByMassRows()`): the `mineralConfig` of the HUD (with `isValidMineralTarget`:
    `hud/Hud.gd`, a child of the ship, which the info boxes ask through `hud/AutopilotOverlay.gd`) and of the AR-1500
    arm (`ships/modules/DockingArm.gd` with `pickupOnlyMineralTargets`: `ships/modules/SalvageArm.tscn`). The arm is
    mounted on a hardpoint, one of the ship's pieces (`pieces()`, above), that holds it as its `system`
    (`ships/WeaponSlot.gd`, `weapons/WeaponSlot.tscn`), through which the *Geologist* tab reads its row too
    (`hud/SystemMineralList.gd`, from the ship's systems, `externalSystems` among them), so the mod looks at the piece
    each of the ship's pieces holds, or at that piece itself where it holds none. Each system passes its own
    dictionary as it is, and Godot 3 compares dictionaries by reference, so the row is told by the dictionary itself.
    The NT Mining Companion's cradle is a `DockingArm` without `pickupOnlyMineralTargets`, and a drone plant has
    neither, so they get the pick.
  - **The pick:** those the ship holds (`temporaryCargo`: the arm adds its target once it locks on, `DockingArm.gd`
    `targetAsCargo`) or one of its systems targets (`systemTargets`: `DockingArm.gd`, `weapons/drone-plant.gd` with
    `sanbus`, the NT Mining Companion's AI through `aiHomeCradle`) are taken first, wherever they are
    (`_geologyByMassTake()`), so that the pick changing doesn't make a system drop its chunk; the others count only on
    screen (`_geologyByMassOnScreen()`: the chunk's canvas position, where `hud/MineralMark.gd` places its box, inside
    its viewport's visible rect; `project.godot` sets no stretch mode, so that rect is the window). Those with every
    mineral switched on go to `_geologyByMassTakeOn()`, which takes them in the order of `_geologyByMassLessWaste()`
    (the ore vented per kg of water, then the most water, then the most mineral) until their remass covers the want,
    and gives the remass covered. Each one taken uses up what its ore takes of each store (per mineral, or one store,
    `""`, when `processedCargoStorageType` isn't `divided`; the room from `_geologyByMassFree()`: the capacity plus
    `internalStorage`, less what is stored and the hold's ore to come), so a candidate's vented ore is worked out
    again when its turn comes, and one that now ranks below the next goes back in at its place (`bsearch_custom`).
    Then, while the want isn't covered, the candidates with a mineral switched off, and after all of them those with
    unneeded iron, each group in the order of `_geologyByMassWetter()` (the kg switched off per kg of water, for those
    with unneeded iron its iron, then the most water).
  - `_geologyByMassShade(body)` gives a chunk's shade for its info box, or -1 for a chunk that is no candidate, and
    always on another ship.
- **The info box** (`InfoBox.gd`): the game's box (`hud/MineralMark.tscn`) draws its border with a `StyleBoxFlat` every
  box shares, dimmed by the panel's `self_modulate`, and its text with the HUD theme's white Labels
  (`hud/TNTRL-theme.tres`): the mineral, kg and unit Labels `scanParent` adds to `gc`, deferred, and `priceLabel`. Its
  animations (`PopIn`, `diminish`, `undiminish`) set margins and `modulate` only. Every
  `_GEOLOGY_BY_MASS_SHADE_INTERVAL` (`_geologyByMassShadeIn`), the box asks its ship for its chunk's shade
  (`_geologyByMassShade`, under the ship's claim) and, when it or the count of `gc`'s Labels changed
  (`_geologyByMassShown`, `_geologyByMassLabels`), paints it (`_geologyByMassPaint()`): the colour between the two of
  `_GEOLOGY_BY_MASS_SHADES` around the shade (`_geologyByMassColour()`), times `_GEOLOGY_BY_MASS_SHADE_BRIGHTNESS`
  (`_geologyByMassScaled()`) as every Label's `custom_colors/font_color`, and times `_GEOLOGY_BY_MASS_BORDER` more as
  the border of the box's own copy of the style (`_geologyByMassStyle`, from `_geologyByMassGameStyle`). The colours
  have no channel above the game's white text, so a fuel box is dimmer than the others. At -1 it gives the game's style
  back and clears the Labels' colour. The game's *Colorblind mode* recolours the whole screen afterwards, these colours
  included (`accessability/ColorblindCorrection.tscn`, a CanvasLayer above the HUD's), so the box doesn't read it.
  The value with the kg: the game's `_process` plays the animation the box's `play` names (`PopIn`) once its random
  delay (`cnt`) runs out. `PopIn` shows `gc`, then calls `identifyMinerals` (the masses stored in the ship's
  `identifiedObjects` with a value of 0: `ship-ctrl.gd` `addIdentifiedObject`, which also adds a find of each mineral
  to the mineral map's history, `addMineralHistory`), and only seconds later shows `priceLabel` and calls
  `identifyValue` (the masses and the value, and another find). When the mod applies as a box is made (`_ready`, which
  Godot runs after the game's; `Settings.gd` `applies()`, under the ship's claim), the box plays its own copy instead,
  added to its AnimationPlayer as `_GEOLOGY_BY_MASS_POP_IN` and named in `play` (`_geologyByMassQuickened()`): without
  the `identifyMinerals` key, and with every key after the last of `gc`'s tracks (found by the path to `gc`) earlier by
  the time from `identifyMinerals` to `identifyValue`, and the `length` with them. So `priceLabel` shows with the list,
  `identifyValue`, in `identifyMinerals`' place, stores the masses and the value in one record and one find, and the
  animation ends sooner, so a `diminish` or `undiminish` that `_physics_process` queues behind it
  (`AnimationPlayer.queue`) comes sooner too. Where the animation lacks either call, or a move would put a track's keys
  out of order, there is no copy and the box plays the game's `PopIn`, as one made while the mod doesn't apply does:
  the game plays it only once.
- **The full cargo alarm** (`CargoManifest.gd`): the list rebuilds its rows every `readEvery` seconds while it shows;
  a mineral whose stored mass reaches `getProcessedCargoCapacity` blinks, and the first time, the list sounds the
  ship's alarm (`ship-ctrl.gd` `soundAlert`) and records the mineral in `alerted`, cleared once it is below again. The
  extension's `_process`, for the player's ship, runs before the game's (Godot runs every level, the child's first): it
  records each mineral `Settings.gd` `alarmSkipped()` names in `alerted` beforehand (`_geologyByMassMarked`), so the
  game skips the alarm and still blinks the row, and clears what it recorded once the mineral is no longer skipped, so
  the game sounds the alarm then if the mineral is still full.
- **Minerals switched off when their storage is full** (`Code.gd`): all the ore that comes into a storage passes
  `ship-ctrl.gd` `addProcessedCargo(mineral, amount, capacity)`: the MPU's (`ships/modules/MineralProcessingUnit.gd`),
  which makes it for every chunk it finishes, venting what doesn't fit, the arm's from what it holds
  (`ships/modules/DockingArm.gd`) and a habitat's trade (`story/habitat/TradingHub.gd`). The override calls the
  parent's, then, for the player's ship, a mineral other than `WATER` (which goes to the tank) and a ship whose
  minerals each have a storage of their own (`Settings.gd` `hasSharedStorage()`: `processedCargoStorageType` other
  than `divided`), if the storage is full, the cargo list's own test (`getProcessedCargo(mineral) >=
  getProcessedCargoCapacity(mineral)`, `hud/trtl/ProcessedCargoManifest.gd`), calls `Settings.gd`
  `cargoFilled(mineral)`: while the mod applies and `AUTO_DISABLE` is on, the mineral's switch goes off, if it was on,
  and the entry marks it (`autoOff`). So the mineral is off before the cargo list next looks, and `alarmSkipped()`
  names it. `_physics_process`, for the player's ship, every `_GEOLOGY_BY_MASS_REENABLE_INTERVAL`
  (`_geologyByMassReenableIn`): each mineral `autoReenabling()` gives (marked and still off; none unless the mod
  applies with `AUTO_DISABLE` on, on such a ship), whose storage has at least `reenableFreeKg()` free (10 to the power
  `getReenableFree()`), goes back on with `autoReenable()`, which also forgets the mark. It polls, since ore leaves the
  storage in many ways: the Fabrication Plant's prints, cargo containers carrying it off, the arm handing it over, the
  station between dives. A change by hand (`setMineralOn()`) forgets the mark, so a mineral switched off by hand is
  never switched back on, and `diveStarted()` forgets every mark.
- **The hold counted** (`Code.gd`, while `Settings.gd` `countsHold()`: `COUNT_HOLD` on while `AUTO_DISABLE` applies, on
  such a ship): `_geologyByMassHoldOre()` gives the ore the hold's chunks will still give the MPU, by mineral, as
  `_geologyByMassHold()` counts it for Refueling mode: each chunk's mass × `mineralContent` (what the chunk holds, not
  the box's estimate) × the MPU's ore efficiency at its tuned speed. A chunk coming into the hold passes `ship-ctrl.gd`
  `processEnteringCargoBay(body)`, once for each area of the hold it enters: the override calls the parent's, and only
  when the chunk wasn't in `cargoLut` before and is now (its first area), switches its mineral off (`cargoFilled()`)
  once the stored ore and the hold's reach the storage. `_physics_process` counts the hold's ore against the free space
  too. `addProcessedCargo` counts the storage alone, since the chunk being stored is still in the hold then.
- **The Iron rule** (`Code.gd` `_geologyByMassIronRule()`, while `Settings.gd` `ironRuling()`: `IRON_RULE` on while
  `AUTO_DISABLE` applies, on such a ship): at every check of `_physics_process`, and as an iron chunk comes into the
  hold while the hold counts, `setIronByRule()` sets iron's switch (`IRON`) on while the stored iron, with the hold's
  while it counts, is below `ironTargetKg()` (the iron to keep, `getIronTarget()`, at most `ironTargetMax()`: the
  ship's iron storage, `getProcessedCargoCapacity(IRON)`, down to a step of `IRON_TARGET`, within its range), and off
  from it on, marked as the mod's (`autoOff`, so the tab shows no `MANUAL_OFF` on it), writing only a change; so a
  change by hand is set back at the next check, and with the iron to keep at 0 (no stored iron is below it), iron's
  switch stays off. `autoReenabling()` leaves iron out while the rule acts, and `setIronRule(false)` forgets iron's
  mark, so that iron's switch is the player's again, as it is. The Fabrication Plant prints nanodrone parts and mass
  driver slugs from iron (`ships/modules/MineralProcessingUnit.gd` `tryToDraw`).
- ***Bypass mode*** (`Settings.gd` `isBypassMode()` / `setBypassMode()`): kept as a meta of the ship node
  (`BYPASS_META`), never in the entry, so it is never saved. The game builds the player's ship anew for every dive
  (`Game.gd` `_respawn_ship` -> `CurrentGame.recreatePlayerShip`, which removes the old one) and every simulator run,
  and astrogation moves the world around the ship (`ship-ctrl.gd` `teleportTo`; `Game.gd` connects the ship's
  `teleport` to `_respawn_ship`, but nothing in the game emits it), so it lasts one dive. `applies()` (the switch at
  the top on and *Bypass mode* off) gates the rule (`massRule()`), Refueling mode (`isRefueling()`), the alarm
  (`alarmSkipped()`), the minerals switched off and back on (`cargoFilled()`, `autoReenabling()`, `countsHold()`), the
  Iron rule (`ironRuling()`) and the Geologist tab's controls; `isEnabled()` is the stored switch, which the tab shows.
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
  (`GAME_SLIDER_VALUE`, the button the D-pad lands on). At the bottom, under the line on the geologist, each switch the
  same switch with its label beside it (`_switch()`), each slider after its name in one row (`_sliderRow()`), a second
  control of a row after it, a switch `SWITCH_PAIR_SPACING` further than the row's gap: the switch for the start of a
  dive (`_resetAtDive`); the one that switches minerals off when their storage is full (`_autoDisable`), disabled on a
  ship whose minerals share their storage (`hasSharedStorage()`), with the hold's on its right (`_countHoldRow`,
  `_countHold`); its free space (`_reenableFreeRow`, `_reenableFree`), whose value shows the kg, 10 to the slider's
  value (`_showReenableFree()`, written deferred on a change, since `PriceLabel.gd` writes its own text after reporting
  it); the Iron rule (`_ironRuleRow`, `_ironRule`), with the iron to keep after its label (`_ironTarget`, whose bar's
  `max_value` is `ironTargetMax()`, and which shows `ironTargetKg()` with its own signal blocked, so that showing a
  stored value capped there doesn't store it); the hold's switch, the free space and the Iron rule disabled (a value's
  button `disabled`, its bar not `editable`) unless that switch is on and the storage isn't shared, the iron to keep
  also while the Iron rule is off; the alarm's (`_skipAlarm`) and Refueling mode's (`_refueling`); the target
  (`_refuelTargetRow`, `_refuelTarget`), with the Transit reserve's switch on its right (`_refuelTransitRow`,
  `_refuelTransit`, labelled with the game's own name for it, `GAME_TRANSIT_RESERVE`, in `REFUEL_TRANSIT`'s label), both
  also disabled while Refueling mode is off; *Bypass mode* (`_bypass`); last, `_refuelingError`, the problem's text,
  shown only while there is one, so nothing above it moves. `_dim()` dims the grid and every row at the bottom while
  the mod doesn't apply (`applies()`), but *Bypass mode*'s, dimmed only while the switch at the top is off; a disabled
  row and its slider dimmed too (a second control inside a row only where the row isn't, so it is never dimmed twice),
  and Refueling mode and the target while `refuelingProblem()` names a problem; every control stays adjustable but the
  disabled ones. The tab's parts stand `SECTION_SPACING` apart,
  less than the OMS theme's gap, so that they fit the OMS's height in more windows: the game draws its UI in screen
  pixels (`project.godot` sets no stretch mode), so the OMS is shorter in a smaller window. There they scroll: they are
  in the game's own scroll container (`GAME_SCROLL`, `enceladus/ScrollWithAnalog.gd`, which also scrolls with the right
  stick, `ui_scroll_up2` / `ui_scroll_down2`, as the OMS's Pilot tab has it), set as the Mechanic tab's
  (`hud/OMS.tscn`): `follow_focus`, so the D-pad brings what it selects into view, and no sideways scrolling. The
  released game draws no Godot tooltips: the control's own tooltip node (`menu/sfx/PlaySoundsOnTheseButtons.tscn`,
  `GAME_TOOLTIP`) shows them on hover and on focus, and each mineral switch gets one of its own. A grid of five columns,
  one row per mineral: the switch, the name, the least mass slider, what that mass is worth at the day's price
  (`CurrentGame.getMineralMarketPricePerKg`, as the info box prices a chunk, shown as `VALUE_FORMAT`), which follows
  its slider, and a tag (`_tags`), `TAG_SPACING` after the worth, so it doesn't read as part of the price: `MANUAL_OFF`
  on a mineral switched off but not marked (switched off by hand), while `AUTO_DISABLE` is on and applies to the ship.
  While the tab shows, `_process` presses each mineral's switch as stored and sets the tags (`_followSwitches()`, from
  one read of the entry, `switchStates()`), since the mod switches minerals off and back on by itself. Under the grid,
  the line on the geologist aboard (`_geologistLine()`): with no geologist (`GAME_GEOLOGIST`) in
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
  its slider's value (`focus_neighbour_*`); down from the last row, either column, through the switch for the start of
  a dive, the one that switches minerals off, its free space's value, the Iron rule's, the alarm's and Refueling mode's
  switches and the target's value to *Bypass mode*, a disabled control taking the focus too, and back up the same way;
  right from the switch that switches minerals off to the hold's, from the Iron rule to the iron's value and from the
  target's value to the Transit reserve's switch, each going up and down as the control on its left does, and back
  left to it. At the ends
  and the outer sides a control is its own neighbour, so the focus never leaves the tab, and once A turns a value into
  its bar, left and right are the bar's. The values are filled in when the tab enters the tree and whenever it shows,
  only where they differ (`_press()`, `_move()`), so opening it stores nothing; the worths, the geologist's line and
  what the MPU allows follow the day's prices, the crew and the ship each time.
- **The overridden controls disabled** (`GeologistTab.gd`): the list builds a row per system in `updateSystems`: a
  mineral switch per mineral (`hud/components/MineralSystemToggle.tscn`, whose `toggled` reaches the list's `toggle`
  with the row's system bound) and a Minimum value control at the end (`hud/components/PriceLabel.tscn`), which it
  disables for a system with `onlyMinerals` and without `oreValueFilter` (the cargo containers' docks, whose switches
  pick the processed ore they take); disabled, the control hides its slider and its value (`PriceLabel.gd`
  `_setDisabled`). Every row it leaves enabled is judged by the ship's rule (the HUD, the arm, the tug and haul plants,
  the NT Mining Companion), so while the mod applies (`Settings.gd` `applies()`: the switch on and *Bypass mode*
  off), for the player's ship, the extension disables those rows' mineral switches (`disabled`) and their Minimum
  value's button (`_GEOLOGY_BY_MASS_VALUE`, which would open its bar, `RepeatingHSlider.gd` `_on_Label_pressed`) and bar
  (`_GEOLOGY_BY_MASS_BAR`, `editable` off, so the mouse can't drag it), and dims each with the list's own
  `modulateDisabled`, as the game dims a switch a row can't use; `PriceLabel.gd`'s own `disabled` would hide them.
  Otherwise it puts each back as the game set it, recorded on the control, in node meta (`_GEOLOGY_BY_MASS_GAME`), the
  first time. The controls keep their focus, as the game's disabled switches do, so the
  D-pad still crosses them. It finds the controls by their connections to the list (`_geologyByMassControls()`): the
  Minimum values by `valueChanged` to `value`, which tells them from the Minimum Albedo controls (the same script,
  connected to `albedo`), the switches by `toggled` to `toggle`, each with its row's system, and leaves out the rows
  `updateSystems` has queued for freeing. It applies at the end of `updateSystems`, and from `_process` on a change:
  the game processes the list only while it shows (`_visibilityChanged`), and the mod's switches are on another tab,
  so a change shows when the Geologist tab does. It stores nothing.
- **The settings model** (`Settings.gd`, a `Reference`): made from the ship, since the values belong to it, by each
  script that reads them, on first use: the ship's rule (`Code.gd`), the HUD's tab (`OmsScreen.gd`), the Geologist
  tab (`GeologistTab.gd`) and the processed cargo list (`CargoManifest.gd`). They read and write the same entry, so a
  change on the tab applies at once, with no signal. `ENABLED`, `RESET_AT_DIVE`, `AUTO_DISABLE`, `COUNT_HOLD`,
  `REENABLE_FREE`, `IRON_RULE`, `IRON_TARGET`, `SKIP_FULL_ALARM`, `REFUELING`, `REFUEL_TARGET`, `REFUEL_TRANSIT`,
  `BYPASS`, `MINERAL_SWITCH` and `MIN_MASS` describe the switch at the top, the switch for the start of a dive, the one
  that switches minerals off when their storage is full, the hold's, its free space (whose value is a power of ten:
  `reenableFreeKg()` gives the kg), the Iron rule, the iron to keep (no label of its own: the Iron rule's names it),
  the alarm's, Refueling mode's, the target, the Transit reserve's switch, *Bypass mode*, the mineral switches and
  their sliders (label, which is the tooltip of a mineral's switch and slider; for the switches, their default; for the
  sliders, default, min, max, step and unit; one description for every mineral); `IRON` is iron's key among the
  minerals; `REFUELING_NO_MPU`, `REFUELING_NO_REMASS` and `REFUELING_MPU_OFF` are the error line's texts. `minerals()`
  lists the minerals with a row: every mineral of `CurrentGame.mineralPrices` but `WATER`, in the order of the
  Geologist tab's columns. `isEnabled()` / `setEnabled(how)`, `isResetAtDive()` / `setResetAtDive(how)`,
  `isSkipFullAlarm()` / `setSkipFullAlarm(how)`, `isRefuelingMode()` / `setRefuelingMode(how)`, `getRefuelTarget()` /
  `setRefuelTarget(percent)` (in % as the slider shows it), `isRefuelTransit()` / `setRefuelTransit(how)`,
  `diveStarted()` (with `RESET_AT_DIVE` on, every mineral's switch set to its default, `mineralDefault(mineral)` below,
  each written only on a change), `isMineralOn(mineral)` / `setMineralOn(mineral, how)`, whose default
  (`mineralDefault(mineral)`) is the game's own for a new row (`CurrentGame.traceMinerals`, as `Hud.gd`,
  `DockingArm.gd` and `drone-plant.gd` `_ready` start theirs), `getMinMass(mineral)` / `setMinMass(mineral, kg)`, and
  `massRule()`, the same reads for the rule with the entry read once (above); `alarmSkipped()`, the minerals switched
  off while the mod applies and the alarm's switch is on, else none, read once for the list, which asks every frame;
  `isRefueling()`, the mod applying and Refueling mode's switch on; `pieces()`, `mpu()` and `refuelingProblem()`
  (above).
  `isAutoDisable()` / `setAutoDisable(how)`, `isCountHold()` / `setCountHold(how)`, `countsHold()`,
  `getReenableFree()` / `setReenableFree(exponent)` and `reenableFreeKg()`, `isIronRule()` / `setIronRule(how)`,
  `getIronTarget()` / `setIronTarget(kg)`, `ironTargetMax()`, `ironTargetKg()`, `ironRuling()`, `setIronByRule(on)`,
  `hasSharedStorage()`, `cargoFilled(mineral)`, `autoReenabling()` and `autoReenable(mineral)` (above), with
  `setMineralOn()` forgetting the mineral's mark and `diveStarted()` every mark; `switchStates()`, every mineral's
  switch and mark from one read, for the tab; `isBypassMode()` / `setBypassMode(how)` and `applies()` (above).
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
  (`FORMAT_VERSION`), `modVersion`, `enabled`, `resetAtDive`, `autoDisable`, `countHold`, `reenableFree` (the slider's
  value, the power of ten), `ironRule`, `ironTarget` (in kg, as the slider stores it), `autoOff` (true by mineral, for
  the minerals the mod switched off that are still off), `skipFullAlarm`, `refueling`, `refuelTarget` (in %),
  `refuelTransit`, `minMass` (kg by mineral) and `mineralOn` (on or off by mineral), every mineral's written at each
  change; never *Bypass mode*. Before format 7 there were no `countHold`, `ironRule`, `ironTarget` and
  `refuelTransit`, and before format 6 no `autoDisable`, `reenableFree` and `autoOff`, which read as their defaults (no
  mineral marked). Format 4 had H2O among the minerals of `minMass` and `mineralOn`, which is ignored and dropped at the
  next change; before format 5 there were no `skipFullAlarm`, `refueling` and `refuelTarget`, which read as their
  defaults. Format 3 kept the switch for the start of a dive as `allAtDive`, which reads as `resetAtDive`; an entry
  with neither reads it as its default. Format 1 kept each mineral's least mass in `minMass` too; format 2 kept a base
  for every mineral in `baseMass` and each mineral's extra mass on top of it in `extraMass`: an entry with `extraMass`
  reads each least mass as the base plus the extra, clamped to the slider's range, which keeps every threshold up to
  the slider's most. Neither had `mineralOn`, which reads as the defaults. The next change rewrites the entry in the
  current format. The game reads only its own keys there (`minerals`, `minValue`, `albedo`). A saved key renamed
  without a migration, or a new id, would lose the saved values.
- Overrides, ordinary functions that fall through to the parent with `.name()`: `isValidMineralTarget(object, config)`,
  and `addProcessedCargo(mineral, amount, capacity)` and `processEnteringCargoBay(body)`, which always call the
  parent's first, in `Code.gd`, `instance()` in `OmsScreen.gd`, `updateSystems(systems)` in `GeologistTab.gd`.
  `Code.gd` and `InfoBox.gd` also have a `_ready` and a `_physics_process`, `GeologistTab.gd` and `CargoManifest.gd` a
  `_process`: Godot runs those at every level, so none calls the parent's.
- Members of `Code.gd`: `GeologyByMass` (preload), `_GEOLOGY_BY_MASS_REFUEL_INTERVAL`, `_GEOLOGY_BY_MASS_WATER_LEFT`,
  `_GEOLOGY_BY_MASS_MASS_LEFT`, `_GEOLOGY_BY_MASS_IRON_SHADE`, `_GEOLOGY_BY_MASS_REENABLE_INTERVAL`,
  `_geologyByMassSettings`, `_geologyByMassReenableIn`, `_geologyByMassChosen`, `_geologyByMassFuel`,
  `_geologyByMassWideRows`, `_geologyByMassChosenAt`, `_geologyByMassFueling`, `_geologyByMassHoldOre()`,
  `_geologyByMassIronRule()`, `_geologyByMass()`, `_geologyByMassPasses()`, `_geologyByMassRefuels()`,
  `_geologyByMassShade()`, `_geologyByMassRefresh()`, `_geologyByMassRows()`, `_geologyByMassEfficiencies()`,
  `_geologyByMassHold()`, `_geologyByMassStripped()`, `_geologyByMassChoose()`, `_geologyByMassTake()`,
  `_geologyByMassTakeOn()`, `_geologyByMassLessWaste()`, `_geologyByMassWetter()`, `_geologyByMassOnScreen()`,
  `_geologyByMassUse()`, `_geologyByMassVented()` and `_geologyByMassFree()`. Of `OmsScreen.gd`: `GeologyByMass` and
  `_GEOLOGY_BY_MASS_UI` (preloads), `_GEOLOGY_BY_MASS_TAB`, `_GEOLOGY_BY_MASS_AFTER`, `_geologyByMassSettings`,
  `_geologyByMass()` and `_addGeologyByMassTab()`. Of `GeologistTab.gd`: `GeologyByMass` (preload),
  `_GEOLOGY_BY_MASS_VALUE`, `_GEOLOGY_BY_MASS_BAR`, `_GEOLOGY_BY_MASS_GAME`, `_geologyByMassSettings`,
  `_geologyByMassOverridden`, `_geologyByMass()`, `_geologyByMassOverride()` and `_geologyByMassControls()`. Of
  `CargoManifest.gd`: `GeologyByMass` (preload), `_geologyByMassSettings`, `_geologyByMassMarked` and
  `_geologyByMass()`. Of `InfoBox.gd`: `_GEOLOGY_BY_MASS_SHADES`, `_GEOLOGY_BY_MASS_SHADE_BRIGHTNESS`,
  `_GEOLOGY_BY_MASS_BORDER`, `_GEOLOGY_BY_MASS_SHADE_INTERVAL`, `_GEOLOGY_BY_MASS_POP_IN`, `_geologyByMassShadeIn`,
  `_geologyByMassShown`, `_geologyByMassLabels`, `_geologyByMassGameStyle`, `_geologyByMassStyle`,
  `_geologyByMassQuickened()`, `_geologyByMassPaint()`, `_geologyByMassColour()` and `_geologyByMassScaled()`.
- **Stacking.** Other mods may extend the same game scripts: the engine's callbacks (`_ready`, `_process`,
  `_physics_process`) never call the parent's, since Godot runs every level by itself; `isValidMineralTarget` falls
  through to the parent's wherever the mod's rule doesn't apply, `addProcessedCargo` and `processEnteringCargoBay`
  always call the parent's and only read the storage and the hold after it, and `instance()` and `updateSystems` call
  the parent's first; `CargoManifest.gd` only adds to the list's `alerted` what it clears again; `InfoBox.gd` paints
  only its own box, on its own copy of the style, and gives the game's look back, and copies the animation `play`
  names as its `_ready` runs (the game's `PopIn`, or another that an extension below put there), under a name of its
  own, leaving that one as it was; the members listed above all carry the mod's name. Whatever asks the ship's rule
  follows it.
- Tested only outside the game, in a headless Godot 3.6 (the `geology` suite of the repository's test harness): the
  rule on ships of the game's `ship-ctrl.gd`, out of the tree, with the HUD's row and an arm's or drone plant's row,
  compared with the game's own script where the game decides; Refueling mode on such ships, with chunks on and off
  screen, in the hold, held or targeted, a stub of the MPU (also on a part that moves, in `externalSystems`) and every
  storage case: the pick (unneeded iron last), the water it strips, the restart gap, the Transit reserve, the wide rows
  (a stub of the HUD as a child of the ship, and of the arm, the cradle and a drone plant, each on a stub of a
  hardpoint, the arm's also on a part that moves) and the shades, split while the Iron rule acts; the info box with the game's `MineralMark.gd` and the parts of its scene it reads, its `PopIn` among them; the
  minerals switched off when their storage is full and back on with room, the hold counted (chunks entering through
  the game's `processEnteringCargoBay`), the Iron rule and *Bypass mode*, on such ships; the alarm with the game's
  `ProcessedCargoManifest.gd` on a stub ship; the start of a dive on such ships, built as `Game.gd` builds the
  player's, the station's, the simulator's and a teleport's copy; the tab with the game's `Hud.gd`, `OMS.gd`,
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
