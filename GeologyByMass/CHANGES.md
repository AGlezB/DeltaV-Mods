# GeologyByMass - Changes

## 3.5.1
- Fix: on the *Eon Interstellar Model E*, the mod didn't find the *NDMPU*, the *Mitsudaya-Starbus MSU* or the
  *Voyager RSLS Fabrication Plant*, which that ship carries on its claws: Refueling mode showed *Refueling mode (ERROR:
  No MPU)*, and *Count chunks in the cargo hold* counted none of the hold's chunks. The mod now looks for the MPU among
  the ship's pieces where the game looks for its systems: its children, and those it keeps in `externalSystems`.
- The wide rows (the HUD's and the arm's) are looked for among those same pieces. Nothing changes on any ship today:
  the one hardpoint kept there, the *ND-LIS Kitsune*'s on its front, can't take the arm.
- `Settings.gd`: new `pieces()`, which `mpu()` and `Code.gd`'s `_geologyByMassRows()` read.
- README: the ship's pieces, `mpu()` and the wide rows.

## 3.5.0
- The *Iron rule*'s iron to keep can now be set to none (`IRON_TARGET`'s min lowered): the rule then keeps iron's
  switch off, for a ship that wants no iron at all.
- README: the *Iron rule* at none.

## 3.4.0
- With the switch on, an info box shows its chunk's value along with its kg, instead of seconds later: the mod judges
  by the masses, so there is nothing to wait for. A box that the rows don't let through shrinks that much sooner, and
  the *Geologist* tab's mineral map gets each chunk once instead of twice (once with its kg, once with its value), so
  it keeps more chunks before it forgets the oldest. A box made while the switch is off, or *Bypass mode* on, shows the
  game's wait.
- Refueling mode: the arm now takes every fuel chunk within its reach, as 3.2.0 meant: the mod looked for the arm
  among the ship's own children, but the arm is the piece on a hardpoint, so it got only the best chunks on screen,
  those picked for the drones and the NT Mining Companion.
- `InfoBox.gd`: new `_GEOLOGY_BY_MASS_POP_IN`, `_ready()` and `_geologyByMassQuickened()`, the box's own copy of the
  game's `PopIn`.
- `Code.gd`: `_geologyByMassRows()` reads the piece each hardpoint holds (its `system`), as the *Geologist* tab does.
- README: the value with the kg, the info box's copy of `PopIn`, the wide rows, the members, the tests.

## 3.3.0
- Refueling mode: while the *Iron rule* acts and has switched iron off, a fuel chunk's iron is worse to take than ore
  to vent, since the ship already holds the iron wanted. The drones and the NT Mining Companion take a chunk with that
  iron only after every chunk without it, those with a mineral switched off by hand included: the least of that iron
  per kg of water first, then the most water. The info boxes split their scale: those of the chunks without that iron
  go from green to yellow, and those with it from yellow to red, each by how much of it would be wasted, so every box
  with unneeded iron is redder than every box without. With the rule off, or iron switched on, nothing changes.
- Refueling mode no longer counts the remass of the chunks the arm holds that pass the masses: the arm can still lose
  them. Only the tank and the chunks in the hold count against the target.
- `Code.gd`: new `_GEOLOGY_BY_MASS_IRON_SHADE`; `_geologyByMassHeld()` removed; `_geologyByMassFuel` and
  `_geologyByMassShade()` hold and give each candidate's shade, its place on the info box's scale, which is the waste
  share while the Iron rule doesn't act.
- `InfoBox.gd`: paints the shade the ship gives (`_geologyByMassPaint()` and `_geologyByMassColour()` take `shade`).
- README: what counts as fuel, the colours and the order with the Iron rule, the new constant, *Colorblind mode*, the
  members.

## 3.2.0
- Refueling mode: the info boxes and the arm now let through every chunk Refueling mode counts as fuel, wherever it is,
  and each such info box shows, on its border and its text, how much of its chunk would be wasted against its water:
  green for nothing, through yellow, to red for nearly all of it. Wasted is the ore the MPU would vent, its storage
  full, and the minerals switched off in the tab (iron too, once the *Iron rule* has switched it off). The colours are
  dimmer than the game's boxes, so the chunks that pass on mass stand out. Reaching a chunk costs remass, which the mod
  can't weigh, so you pick among them by flying. The drones and the NT Mining Companion, which fly out for their
  chunks, still take only the best ones until their remass covers what is wanted.
- Refueling mode stops when the tank reaches the target, and starts again only once more than one step of *Target
  remass %* is wanted: before, it stopped and started over and over at the target, and the info boxes shrank and grew
  back one by one.
- Refueling mode counts the remass more closely: only the water the MPU will strip (it leaves the last of a chunk's
  water, `_GEOLOGY_BY_MASS_WATER_LEFT` of it, and a chunk of `_GEOLOGY_BY_MASS_MASS_LEFT` or less), for the chunks in
  the hold and the candidates alike, and the chunks the arm holds that the masses pass give their remass with the
  hold's.
- Refueling mode's pick: among the chunks with every mineral switched on, the most water now comes before the most
  mineral, for the fewest trips; the chunks with a mineral switched off now make up what the others don't cover,
  instead of waiting until none of the others is left.
- *Auto-disable ores when full* now switches a mineral off whenever its ore comes into its full storage, not only the
  moment it fills: a mineral switched back on by hand while full goes off again with its next ore, and a storage that
  filled while the mod didn't apply switches its mineral off with its next ore.
- New switch *Count chunks in the cargo hold*, on the right of *Auto-disable ores when full*, off at first: the ore the
  chunks in the hold will still give the MPU counts as stored, so a mineral goes off as a chunk of it comes into the
  hold and fills its storage, and back on only with the free space set beyond that ore. Dimmed and disabled with
  *Free space to re-enable*.
- New switch *Iron rule*, under *Free space to re-enable*, off at first, with the iron to keep on its right
  (`IRON_TARGET`), at most what the ship's iron storage holds: with *Auto-disable ores when full*, Fe's switch is the
  mod's, on while the ship holds less iron than that (the hold's included, with *Count chunks in the cargo hold*) and
  off from it on, so that the Fabrication Plant always has iron for nanodrone parts and slugs. A change by hand is set
  back at the next check; switched off, the rule leaves Fe's switch as it is. Dimmed and disabled with *Free space to
  re-enable*, the iron to keep also while the rule is off.
- New switch *At least the Transit reserve*, on the right of *Target remass %*, off at first: Refueling mode's target is
  then the HUD's *Transit reserve*, the remass the trip back burns on the main drives, where that is more than the
  target, never more than the tank. Disabled with the target.
- With a gamepad, the D-pad goes right from a switch or slider at the bottom to the second control on its row, and back
  left.
- New `InfoBox.gd`, a script extension of `res://hud/MineralMark.gd` (the info box), with `_GEOLOGY_BY_MASS_SHADES`,
  `_GEOLOGY_BY_MASS_SHADE_BRIGHTNESS`, `_GEOLOGY_BY_MASS_BORDER` and `_GEOLOGY_BY_MASS_SHADE_INTERVAL`.
- `Code.gd`: new override `processEnteringCargoBay()`, which always calls the parent's; `addProcessedCargo()` now calls
  the parent's first; new `_GEOLOGY_BY_MASS_MASS_LEFT`, `_geologyByMassFuel`, `_geologyByMassWideRows`,
  `_geologyByMassFueling`, `_geologyByMassHoldOre()`, `_geologyByMassIronRule()`, `_geologyByMassShade()`,
  `_geologyByMassRefresh()`, `_geologyByMassRows()`, `_geologyByMassStripped()` and `_geologyByMassHeld()`;
  `_geologyByMassRefuels()` takes the row, `_geologyByMassHold()` the chunks, and `_geologyByMassTakeOn()` gives the
  remass covered.
- `Settings.gd`: new `COUNT_HOLD`, `IRON_RULE`, `IRON_TARGET`, `IRON`, `REFUEL_TRANSIT`, `isCountHold()` /
  `setCountHold()`, `countsHold()`, `isIronRule()` / `setIronRule()`, `getIronTarget()` / `setIronTarget()`,
  `ironTargetMax()`, `ironTargetKg()`, `ironRuling()`, `setIronByRule()` and `isRefuelTransit()` /
  `setRefuelTransit()`; `autoReenabling()` leaves iron out while the Iron rule acts. `FORMAT_VERSION` bumped: the saved
  entry holds `countHold`, `ironRule`, `ironTarget` and `refuelTransit` too, which a format-6 entry reads as their
  defaults.
- `SettingsUI.gd`: new `GAME_TRANSIT_RESERVE`, `SWITCH_PAIR_SPACING`, `_countHold`, `_countHoldRow`, `_ironRule`,
  `_ironRuleRow`, `_ironTarget`, `_refuelTransit`, `_refuelTransitRow`, `_onCountHoldToggled()`,
  `_onIronRuleToggled()`, `_onIronTargetChanged()` and `_onRefuelTransitToggled()`.
- New texts `GEOLOGYBYMASS_COUNT_HOLD`, `GEOLOGYBYMASS_IRON_RULE` and `GEOLOGYBYMASS_REFUEL_TRANSIT`.
- README: the info boxes' colours, the rows that take every fuel chunk, the restart gap, the new switches and the
  slider, the *Warning*, the new script, overrides, members and saved keys.

## 3.1.0
- New switch at the bottom, *Auto-disable ores when full*, off at first, between the switch for the start of a dive and
  the alarm's: while the mod applies, on a ship whose minerals each have a storage of their own, a mineral's switch on
  the tab goes off the moment its processed storage fills, so the arm and the drones stop taking ore the MPU would
  vent. It happens in the same step that fills the storage, so the full cargo alarm follows *Skip full cargo alarm for
  disabled ores*. Only that moment counts: a storage already full, or a mineral switched back on by hand while full, is
  left alone. A mineral it switched off goes back on once its storage has the free space set under it, checked every
  `_GEOLOGY_BY_MASS_REENABLE_INTERVAL`; one switched off by hand is never switched back on, and *Start every dive with
  the mineral switches at their defaults* clears what it switched off. On a ship whose minerals share one storage, the
  switch and its slider are dimmed and disabled, and it does nothing.
- New slider under it, *Free space to re-enable*: the free storage, in kg, a mineral it switched off needs to go back
  on, in powers of ten (`REENABLE_FREE`), disabled while the switch is off.
- While *Auto-disable ores when full* is on, a mineral switched off by hand says *MANUAL* after its worth.
- New switch, *Bypass mode*, the last at the bottom, under *Target remass %*: off at the start of every dive and never
  saved. While it is on, the mod acts as with its switch at the top off: the game's rule judges every row, the
  Geologist tab's controls work again, and there are no Refueling mode picks, no skipped alarms and no minerals
  switched off or back on. The tab dims as with the switch at the top off, every control still adjustable; *Bypass
  mode* itself is dimmed only while the switch at the top is off.
- The least mass sliders go up to less (`MIN_MASS`): a least mass saved above their most reads as the most. Their bars
  are narrower (`SLIDER_WIDTH`).
- While it shows, the tab follows the switches the mod changes by itself.
- `Code.gd`: new overrides `addProcessedCargo()`, which always calls the parent's, and `_physics_process()`; new
  `_GEOLOGY_BY_MASS_REENABLE_INTERVAL` and `_geologyByMassReenableIn`.
- `Settings.gd`: new `AUTO_DISABLE`, `REENABLE_FREE`, `BYPASS`, `BYPASS_META`, `isAutoDisable()` /
  `setAutoDisable()`, `getReenableFree()` / `setReenableFree()`, `reenableFreeKg()`, `hasSharedStorage()`,
  `isBypassMode()` / `setBypassMode()`, `applies()`, `switchStates()`, `cargoFilled()`, `autoReenabling()` and
  `autoReenable()`; `massRule()`, `alarmSkipped()` and `isRefueling()` follow `applies()`; `setMineralOn()` forgets
  that the mod switched the mineral off, and `diveStarted()` forgets it for every mineral. `FORMAT_VERSION` bumped:
  the saved entry holds `autoDisable`, `reenableFree` and `autoOff` too, which a format-5 entry reads as their
  defaults. *Bypass mode* is kept as a meta of the ship, never in the entry.
- `SettingsUI.gd`: new `MANUAL_OFF`, `TAG_SPACING`, `_tags`, `_autoDisable`, `_autoDisableRow`, `_reenableFree`,
  `_reenableFreeRow`, `_bypass`, `_bypassRow`, `_sliderRow()`, `_process()`, `_followSwitches()`,
  `_showReenableFree()`, `_onAutoDisableToggled()`, `_onReenableFreeChanged()` and `_onBypassToggled()`; the grid has
  a fifth column, the tags. With a gamepad, the D-pad goes down from the last row through the new controls too, to
  *Bypass mode*.
- `GeologistTab.gd` disables the overridden controls while the mod applies (`Settings.gd` `applies()`): its switch on
  and *Bypass mode* off.
- New texts `GEOLOGYBYMASS_AUTO_DISABLE`, `GEOLOGYBYMASS_REENABLE_FREE`, `GEOLOGYBYMASS_MANUAL_OFF` and
  `GEOLOGYBYMASS_BYPASS`.
- README: the new switches, the slider and the tags, the *Warning*, the new overrides, members and saved keys.

## 3.0.0
- H2O (water) is no longer one of the minerals on the mod's OMS tab: its switch and its least mass are gone, and water
  never makes a chunk pass a row any more. Chunks worth taking for their water are what the new Refueling mode is for.
  A ship's saved H2O switch and least mass are ignored, and dropped at the next change.
- *Start every dive with the mineral switches at their defaults* moved to the bottom of the tab, under the line on the
  geologist.
- The line on what the mod does, under the switch at the top, is gone, so that the tab fits the OMS in more windows:
  the mod's page in the users' wiki explains it. Where the OMS is still shorter than the tab, in a small window, the
  tab scrolls: to the control the D-pad selects, with the mouse wheel and with the right stick.
- New switch at the bottom, *Skip full cargo alarm for disabled ores*, off at first: while the mod's switch is on too,
  the ship's alarm doesn't sound when a mineral switched off on the tab fills its storage; its row in the processed
  cargo list still blinks. Switched back on, or with the switch off, the alarm sounds then if the storage is still full.
- New switch at the bottom, *Refueling mode*, off at first, with its *Target remass %* slider under it, disabled while
  Refueling mode is off. While the mod's switch and Refueling mode are on, with an MPU that makes remass and is switched
  on, every row also lets through the chunks the masses refuse that would best refill the remass tank, until the tank
  and the water of the chunks already in the hold reach the target: they keep a full info box, and the arm and the
  drones go for them. Only chunks with water count, among those on screen and those the arm or the drones are already
  working on, which stay let through while the tank still wants remass. Chunks whose minerals are all switched on come
  first: those that would vent the least ore per kg of water (the MPU vents what its storage can't take), then the most
  mineral, then the most water, each one taken using up its storage. Chunks with a mineral switched off count only when
  none of those is left: the least of that mineral per kg of water first, then the most water. A line at the bottom
  says what stops Refueling mode: no MPU, an MPU that makes no remass, or the MPU switched off.
- New script extension `CargoManifest.gd`, of `hud/trtl/ProcessedCargoManifest.gd` (the processed cargo list), which
  records the skipped minerals as already alerted before the game's `_process` runs.
- `Settings.gd`: new `SKIP_FULL_ALARM`, `REFUELING`, `REFUEL_TARGET`, `REFUELING_NO_MPU`, `REFUELING_NO_REMASS`,
  `REFUELING_MPU_OFF`, `WATER`, `MPU_SLOT`, `isSkipFullAlarm()` / `setSkipFullAlarm()`, `isRefuelingMode()` /
  `setRefuelingMode()`, `getRefuelTarget()` / `setRefuelTarget()`, `alarmSkipped()`, `isRefueling()`, `mpu()` and
  `refuelingProblem()`; `minerals()` leaves out `WATER`. `FORMAT_VERSION` bumped: the saved entry holds
  `skipFullAlarm`, `refueling` and `refuelTarget` too, and no H2O; format 4's H2O is ignored, and the first change
  rewrites the entry.
- `Code.gd`: new `_GEOLOGY_BY_MASS_REFUEL_INTERVAL`, `_GEOLOGY_BY_MASS_WATER_LEFT`, `_geologyByMassChosen`,
  `_geologyByMassChosenAt`, `_geologyByMassPasses()`, `_geologyByMassRefuels()`, `_geologyByMassEfficiencies()`,
  `_geologyByMassHold()`, `_geologyByMassChoose()`, `_geologyByMassTake()`, `_geologyByMassTakeOn()`,
  `_geologyByMassLessWaste()`, `_geologyByMassWetter()`, `_geologyByMassOnScreen()`, `_geologyByMassUse()`,
  `_geologyByMassVented()` and `_geologyByMassFree()`.
- `SettingsUI.gd`: `HINT` removed; `MASS_FORMAT` renamed `SLIDER_FORMAT`, and `_slider()` no longer takes a format;
  new `GAME_SCROLL` (the game's `enceladus/ScrollWithAnalog.gd`, which the tab's parts are in), `_skipAlarm`,
  `_skipAlarmRow`, `_refueling`, `_refuelingRow`, `_refuelTargetRow`, `_refuelTarget`, `_refuelingError`, `_switch()`,
  `_press()`, `_move()`, `_onSkipAlarmToggled()`, `_onRefuelingToggled()` and `_onRefuelTargetChanged()`. With a
  gamepad, the D-pad goes down from the switch at the top into the mineral switches, and from the last row through the
  switches at the bottom to the target.
- Text `GEOLOGYBYMASS_HINT` removed; new texts `GEOLOGYBYMASS_SKIP_FULL_ALARM`, `GEOLOGYBYMASS_REFUELING`,
  `GEOLOGYBYMASS_REFUEL_TARGET`, `GEOLOGYBYMASS_REFUELING_NO_MPU`, `GEOLOGYBYMASS_REFUELING_NO_REMASS` and
  `GEOLOGYBYMASS_REFUELING_MPU_OFF`.
- README: H2O, the tab's layout and scrolling, the alarm, Refueling mode, the new extension, the saved entry and the
  members; the *Warning* says what Refueling mode lets through.

## 2.1.3
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 2.1.2
- The switch above the mineral rows now puts every mineral's switch back to its default when a dive starts, as it was
  meant to: every mineral on but H2O, as the switches start. It used to switch them all on, H2O too. It now reads
  *Start every dive with the mineral switches at their defaults* (was *Enable all minerals at the start of a dive*); a
  ship that had it on keeps it on.
- `Settings.gd`: `ALL_AT_DIVE` renamed `RESET_AT_DIVE`, and `isAllAtDive()` / `setAllAtDive()` renamed
  `isResetAtDive()` / `setResetAtDive()`; `diveStarted()` sets each switch to `mineralDefault()`. `FORMAT_VERSION`
  bumped: the saved entry holds the switch as `resetAtDive`; format 3's `allAtDive` is still read, and the first change
  rewrites the entry.
- `SettingsUI.gd`: `_allAtDive`, `_allAtDiveRow` and `_onAllAtDiveToggled()` renamed `_resetAtDive`, `_resetAtDiveRow`
  and `_onResetAtDiveToggled()`.
- Text `GEOLOGYBYMASS_ALL_AT_DIVE` renamed `GEOLOGYBYMASS_RESET_AT_DIVE`, and reworded.
- README: the switch, its members and the saved entry.

## 2.1.1
- The README no longer names other mods: where the mod meets another one, it says what it does there in general
  terms.

## 2.1.0
- New switch on the mod's OMS tab, *Enable all minerals at the start of a dive*, between the line on what the tab does
  and the mineral rows, off at first. On, every mineral's switch on the tab turns on when a dive starts, H2O too, so the
  set narrowed during a dive doesn't carry over to the next; the switch at the top and the least masses stay as they
  are. It is kept with the ship, as the other settings are, and dimmed with the rows while the switch at the top is
  off. With a gamepad, the D-pad goes down from the switch at the top to it, then into the mineral switches.
- `Settings.gd`: new `ALL_AT_DIVE`, `isAllAtDive()` / `setAllAtDive()` and `diveStarted()`; the saved entry holds
  `allAtDive` too, read as its default where it is missing, so `FORMAT_VERSION` is unchanged.
- `Code.gd`: new `_ready()`, which calls `diveStarted()` for the player's ship built for a dive.
- The tab's parts stand closer together, so that with the new switch they still fit the OMS, the line on the geologist
  included: new `SettingsUI.gd` `SECTION_SPACING`.
- `SettingsUI.gd`: new `_allAtDive`, `_allAtDiveRow` and `_onAllAtDiveToggled()`.
- New text `GEOLOGYBYMASS_ALL_AT_DIVE`.
- README: the new switch, when a dive starts, the members.

## 2.0.3
- The line at the bottom of the mod's OMS tab shows the crew's Price prediction accuracy, the figure the Your Crew
  screen shows (morale included), with the game's own text for its name, so it comes in the game's language. It used to
  show the best geologist's Education and the most error the game's estimates have at that level, without morale. The
  info boxes' mass error comes from that same figure.
- `SettingsUI.gd`: `GEOLOGIST` and `PERCENT_FORMAT` removed; new `GAME_PREDICTION`, `PREDICTION_FORMAT` and
  `STAT_FORMAT`; `_geologistLine()` asks the game's `getCrewNumberWithRole` and `getCrewStats`.
- Text `GEOLOGYBYMASS_GEOLOGIST` removed.
- README: the line on the geologist.

## 2.0.2
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 2.0.1
- The line on the geologist aboard reads "You have a Geologist with Basic education. …" instead of "You have a Basic
  Geologist. …", so that the level reads as their Education's (text `GEOLOGYBYMASS_GEOLOGIST`).

## 2.0.0
- The mod's OMS tab has a switch in front of each mineral's name. With the mod's switch on, an identified chunk passes
  every row of the Geologist tab when it holds at least the least mass of a mineral switched on there: the rows' own
  mineral switches no longer count. So with H2O switched on, chunks with enough water keep a full info box too, though
  the HUD's row can't switch H2O on. The switches start as the game's own for a new row: every mineral on but H2O.
- The *Base* slider is gone: each mineral's slider is now its least mass. Saved settings keep every threshold: a
  mineral's base plus its extra mass becomes its least mass, up to the slider's most.
- After each mineral's least mass, what that mass is worth at the day's price.
- At the bottom of the tab, a line on the geologist aboard: a warning when there is none (no info boxes, so no masses),
  else the best one's Education and the most error the game's estimates have at that level.
- While the switch is on, the Geologist tab no longer hides the *Minimum value* of the rows the mod judges, nor its
  column's title: those rows' mineral switches and *Minimum value* stay in place, with their values, disabled and
  dimmed. The cargo containers' rows are left alone, as before.
- `Settings.gd`: `BASE_MASS`, `getBaseMass` / `setBaseMass`, `getExtraMass` / `setExtraMass` and `extraMassIn`
  removed; `EXTRA_MASS` renamed `MIN_MASS`, with a new `setMinMass`; `getMinMass` gives the least mass as stored; new
  `MINERAL_SWITCH`, `mineralDefault`, `isMineralOn` / `setMineralOn`; `massRule()` gives the least mass of each mineral
  switched on. `FORMAT_VERSION` bumped: the saved entry holds `minMass` and `mineralOn` for every mineral; format 2's
  `baseMass` and `extraMass` and format 1's `minMass` are still read, and the first change rewrites the entry.
- `SettingsUI.gd`: a grid of four columns (switch, name, least mass, worth); `EXTRA_FORMAT`, `TOTAL_FORMAT`,
  `DESCRIPTION_SUFFIX`, `_baseSlider`, `_totals`, `_showTotals()`, `_showTotal()` and `_onBaseMassChanged()` removed;
  `_onExtraMassChanged()` renamed `_onMinMassChanged()`; new `GAME_TOOLTIP`, `GAME_GEOLOGIST`, `GEOLOGIST`,
  `NO_GEOLOGIST`, `MASS_FORMAT`, `VALUE_FORMAT`, `PERCENT_FORMAT`, `_switches`, `_values`, `_geologist`, `_link()`,
  `_showValues()`, `_showValue()`, `_geologistLine()` and `_onMineralToggled()`. With a gamepad, the D-pad goes down
  from the switch at the top into the mineral switches, up and down either column, and left and right between a row's
  switch and its slider's value.
- `GeologistTab.gd`: `_GEOLOGY_BY_MASS_GAME_DISABLED`, `_GEOLOGY_BY_MASS_HEADER`, `_GEOLOGY_BY_MASS_GAME_HEADER`,
  `_geologyByMassHidden`, `_geologyByMassPrices()`, `_geologyByMassHeader()` and `_geologyByMassPriceBoxes()` replaced
  by `_GEOLOGY_BY_MASS_VALUE`, `_GEOLOGY_BY_MASS_BAR`, `_GEOLOGY_BY_MASS_GAME`, `_geologyByMassOverridden`,
  `_geologyByMassOverride()` and `_geologyByMassControls()`.
- Texts: `GEOLOGYBYMASS_BASE_MASS` and `GEOLOGYBYMASS_BASE_MASS_DESC` removed; `GEOLOGYBYMASS_EXTRA_MASS` renamed
  `GEOLOGYBYMASS_MIN_MASS`; new `GEOLOGYBYMASS_MINERAL_SWITCH`, `GEOLOGYBYMASS_GEOLOGIST` and
  `GEOLOGYBYMASS_NO_GEOLOGIST`; `GEOLOGYBYMASS_ENABLED` and `GEOLOGYBYMASS_HINT` reworded.
- README: the mineral switches, the least masses and their worth, the line on the geologist, the disabled controls,
  the members; the *Warning* names the NT Mining Companion's row too.

## 1.4.0
- With a gamepad, the D-pad goes down from the switch at the top of the mod's OMS tab through the *Base* slider and
  each mineral's, and back up, and no longer leaves the tab (`SettingsUI.gd` `_linkFocus()`).
- A slider's description shows when its value is selected with the D-pad, and when the mouse is on its value, not
  only on its bar.
- The rule reads the mod's saved entry once per question instead of once per mass it needs (new `Settings.gd`
  `massRule()` and `extraMassIn()`): the arm and the drones ask about every chunk they look at, and every read of the
  ship's config takes its lock.
- `SettingsUI.gd`: new `GAME_SLIDER_VALUE`, `GAME_SLIDER_BAR` and `DESCRIPTION_SUFFIX`, for the paths and the suffix
  that were written inline.
- `OmsScreen.gd`: `_GEOLOGIST_TAB` renamed `_GEOLOGY_BY_MASS_AFTER`, so that it starts with the mod's name, as
  DroneAltPriorities's extension of the same script names its own `_DRONE_ALT_PRIORITIES_AFTER`.
- README: the D-pad and the descriptions on the tab, `massRule()` and `extraMassIn()`, the renamed constant.

## 1.3.0
- With the switch on, the masses now decide for every row of the Geologist tab, not only the HUD's: the AR-1500 arm,
  the MPI Tug drones, the MLF Haul Drones and the NT Mining Companion go for a chunk your geologist has identified when
  it holds enough of a mineral switched on in their row, whatever it is worth. Each row keeps its own mineral
  switches; one set of masses serves them all.
- New H2O row on the mod's OMS tab, for the rows that can switch H2O on (the arm's and the drones').
- `Code.gd` now holds the rule, as a script extension of `ships/ship-ctrl.gd` (`isValidMineralTarget(object,
  config)`), which every system asks with its own row. The HUD extension, now only the tab, is renamed `OmsScreen.gd`,
  and no longer overrides `isValidMineralTarget(body)`; it adds the tab only to a HUD with mineral targeting.
- `Settings.gd` is made from the ship (it reads the ship's `hud.config`, new `HUD_CONFIG`) instead of the HUD;
  `minerals()` lists every mineral of the market. The saved entry is unchanged.
- Texts `GEOLOGYBYMASS_HINT`, `GEOLOGYBYMASS_BASE_MASS_DESC` and `GEOLOGYBYMASS_EXTRA_MASS` reworded for every row.
- While the switch is on, the Geologist tab hides the *Minimum value* of the rows the masses replace it in (the HUD,
  the arm, the drones, the NT Mining Companion), as the game hides it for the cargo containers' rows, and the title of
  that column; switched off, the title and the sliders are back, with their values.
- New script extension `GeologistTab.gd`, of `hud/SystemMineralList.gd` (the Geologist tab's rows): overrides
  `updateSystems`, adds `_process`.
- README: the *Warning*, the rows, the callers of the rule, the hidden Minimum values and their title, the three
  extensions and their members.

## 1.2.1
- The README's *Disclaimer* no longer names the author.

## 1.2.0
- The mod's OMS tab is now titled *GBM* (was *Ore mass*): text `GEOLOGYBYMASS_TAB`.
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.1.1
- The mod's id is now `AGlezB.GeologyByMass`, and its author is capitalized the same way (both were lowercase).
  Settings saved under the old id are not read: they start from the defaults.

## 1.1.0
- New *Base* slider at the top of the mod's OMS tab: the least mass for every mineral. Each mineral's slider is now
  its extra mass on top of the base (shown with a `+`), and a new column shows each mineral's total, the least mass
  it needs.
- Masses saved by earlier versions keep their thresholds: they become the extra masses, over the default base.
- `Settings.gd`: new `BASE_MASS`; `MIN_MASS` renamed `EXTRA_MASS`; new `getBaseMass` / `setBaseMass` and
  `getExtraMass` / `setExtraMass`, replacing `setMinMass`; `getMinMass` now returns the base plus the extra.
  `FORMAT_VERSION` bumped: the saved entry holds `baseMass` and `extraMass` in place of `minMass`, which is still read
  where `extraMass` is missing.
- `SettingsUI.gd`: new `EXTRA_FORMAT` and `TOTAL_FORMAT`; the grid has three columns.
- New texts `GEOLOGYBYMASS_BASE_MASS` and `GEOLOGYBYMASS_BASE_MASS_DESC`; `GEOLOGYBYMASS_MIN_MASS` renamed
  `GEOLOGYBYMASS_EXTRA_MASS`; `GEOLOGYBYMASS_HINT` reworded.
- README: the base and extra masses, the tab's layout, the saved entry and its migration.
- The README starts with a *Warning*: what the mod changes compared to vanilla, and to check a bug without the mod
  before reporting it to the game's developers.
