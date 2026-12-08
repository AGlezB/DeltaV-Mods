Your geologist judges chunks by how much of a mineral they hold, instead of by what they are worth, and so do your arm
and your drones.

## What changes

In a dive, your geologist puts an info box next to each chunk of ore they identify, with the kg of each mineral in it
and its value. The *Geologist* tab of the Onboard Maintenance System (press **J**) has a row for your HUD, and one for
each piece of equipment that picks chunks: your AR-1500 Manipulator (the arm), your MPI Tug drones and MLF Haul Drones,
and your NT Mining Companion. Each row has its own mineral switches and its own *Minimum value*. In the game, a chunk
passes a row when it is worth at least that row's *Minimum value* and holds a mineral switched on in it. The HUD's row
decides which info boxes stay full: the game shrinks the others, hiding the list and the value. The arm's row decides
which chunks the arm takes, and each drone row which chunks those drones work on.

With the mod, a new tab, **GBM** (short for GeologyByMass), sits right after the *Geologist* tab, with a switch and a
mass for each mineral. Switch the mod on, and a chunk passes every row when it holds at least the mass of a mineral
switched on in the **GBM** tab, whatever the chunk is worth: the rows' own mineral switches and *Minimum value* no
longer count. So the same switches and masses decide which info boxes stay full, and which chunks your arm and your
drones go for. Use it when you are after one mineral: how much of it a chunk holds tells you more than its price,
which mixes every mineral in it and changes with the market.

The kg are the ones the info box shows, as your geologist estimates them: a better geologist gets them closer. A chunk
your geologist hasn't identified yet is judged as in the normal game.

With the switch on, a new info box shows the chunk's value along with its kg, instead of a few seconds later: the kg
decide, so there's nothing to wait for. A box that doesn't pass shrinks sooner too. The *Geologist* tab's mineral map
then gets each chunk once, where the game counts it twice, once for its kg and once for its value, so the map
remembers more chunks before it forgets the oldest.

**Refueling mode** brings back some of the chunks the masses hide: those worth taking for their water. Your MPU (the
Mineral Processing Unit, which turns the chunks you take in into ore) first turns a chunk's water into remass, your
ship's propellant: the tank takes what fits, and the rest is lost. It always leaves a little water in a chunk. Then it
keeps the chunk's ore, as much as there is room for, and loses the rest. With Refueling mode on, the masses still
decide, but chunks with water also count as fuel while your tank, with the water of the chunks in your hold, is below
the target you set. A chunk your arm holds counts only once it is in your hold, since your arm can still lose it. The
chunks rich in the ore you want are left for later, to bring back to the station.

Every fuel chunk keeps a full info box, coloured by how much of it would be wasted for the water it gives: green when
nothing would, through yellow, to red when nearly all of it would. Wasted is the ore your MPU would lose, its storage
full, and every mineral you switched off in the **GBM** tab. Getting to a chunk costs remass too, so a yellow chunk
right ahead of you can be a better pick than a green one behind you: fly to the one you want, and your arm takes it.
The colours are dimmer than the normal info boxes, so the chunks with the masses you want still stand out. With the
game's *Colorblind mode* on, they change along with the rest of the screen, just like the game's own colours.

Your drones and your NT Mining Companion fly out on their own, so they go only for the best fuel chunks, as many as it
takes to reach the target:

- only chunks you can see on the screen. A chunk your arm is holding, or your arm or your drones are going for, stays
  picked, even off screen, so they don't drop it halfway;
- first, chunks whose minerals are all switched on: those that would lose the least ore for each kg of water (the MPU
  loses the ore it has no room for), then those with the most water, for the fewest trips, then those with the most
  ore;
- then, if those aren't enough, chunks with a mineral you switched off: those with the least of it for each kg of water
  first, then those with the most water;
- last, if those still aren't enough, chunks with iron the **Iron rule** has switched off (see below), the same way.

Once your tank reaches the target, Refueling mode waits until it is more than 5 % of the tank below it (one step of the
target's slider) before it looks for fuel again, so that the info boxes don't flicker on and off at the target.

Refueling mode needs an MPU that makes remass, switched on in the *Mechanic* tab. With the *Antonoff Ore Purifier*,
which keeps no ore and leaves the chunks whole, no chunk loses anything.

The **GBM** tab can also keep your ship's alarm quiet when a mineral you switched off fills its storage: you want no
more of it, so that's no news. Its row in the cargo list still blinks.

Once a mineral's storage is full, your MPU loses any more of it, so the chunks your arm and your drones bring in for it
are wasted trips. With **Auto-disable ores when full** on, the mod switches a mineral off in the **GBM** tab whenever
more of it comes in while its storage is full, and switches it back on once its storage has room again: as much as you
set, so that a mineral the *Voyager RSLS Fabrication Plant* uses up a little at a time doesn't come back on for one
missing kg. A mineral you switch off yourself stays off: the mod never switches it back on, and the tab marks it
*MANUAL*, so you can tell the two apart. This works only on ships where each mineral has a storage of its own; where all
the minerals share one, it can't tell which one is full.

The chunks already in your hold will fill the storage too, once your MPU gets to them, and by then your arm and your
drones may have brought in many more. With **Count chunks in the cargo hold** on too, the ore of the chunks in your hold
counts as stored: a mineral goes off as soon as the chunks of it in your hold will fill its storage.

Iron weighs your ship down for little money, but the *Voyager RSLS Fabrication Plant* prints nanodrone parts and mass
driver slugs from it. The **Iron rule** keeps the iron you set aboard, and no more: with it on, Fe's switch is the
mod's, on while your ship holds less iron than you set, and off once it holds that much. Set it to 0 kg, and Fe stays
off, for a ship that wants no iron at all. Once it has switched Fe off, iron is the worst thing a fuel chunk can bring,
worse than ore your MPU would lose: you already have the iron you want. Then the info boxes of the fuel chunks without
iron go from green to yellow, and those with iron from yellow to red, so every chunk with iron shows redder than every
chunk without, and your drones go for one only when the others aren't enough.

**Bypass mode** lets the game judge the chunks again for the rest of the dive, as if the mod were switched off, without
touching your settings. Every dive starts with it off, so you can't forget it on.

While the switch is on, the *Geologist* tab dims the mineral switches and the *Minimum value* of those rows, and you
can't change them, since they no longer count. The rows of your cargo containers, which pick the ore they carry
instead, stay as they are. Switch the mod off, and they work again, with the values you set.

**Without the mod:**

![The Geologist tab's row for the HUD, with its mineral switches and the Minimum value slider at the end](images/GeologyByMass-geologist-without.png)

**With the mod, switched on:**

![The same row, with its mineral switches and Minimum value dimmed](images/GeologyByMass-geologist-with.png)

With the switch off, the game works as normal.

## Settings

In the **GBM** tab:

- The switch at the top, *Judge ore by mineral mass instead of the Geologist tab's switches and minimum value*: off at
  first.
- One row for each mineral (water, H2O, has none):
  - its switch: on, the mineral counts for every row. They start as the game's own do: every mineral on;
  - its mass, the least kg of it a chunk needs, from 0 kg to 2,000 kg, starting at 0;
  - what that mass is worth at today's price, so you can compare it with a *Minimum value*;
  - *MANUAL*, while *Auto-disable ores when full* is on, if you switched the mineral off yourself.
- Under the rows, a line on your geologist. With none in your dive crew, it gives a warning: no chunk gets an info box
  then, so the masses have no effect. Otherwise it shows your crew's *Price prediction accuracy*, the same figure as on
  the *Your Crew* tab of the station's *Crew* screen: from 10 % to 90 %, higher with a better educated geologist, and
  with a happier one. The kg on the info boxes can be off by up to 100 % less that figure: at 60 %, by up to 40 %. Set
  the masses a bit lower or higher to allow for it.
- *Start every dive with the mineral switches at their defaults*: on, every mineral's switch goes back to how it
  started, each time you launch a dive: every mineral on. If you switch minerals off as your hold fills, to keep your
  arm and your drones on the ones still worth the space, the next dive starts with them on again. The switch at the top
  and the masses stay as you set them. Off at first: then the switches stay as you left them, from one dive to the
  next. The simulator doesn't count as a dive.
- *Auto-disable ores when full*: on, a mineral's switch goes off whenever more of it comes in while its storage is
  full, and back on once the storage has room again (see above). If you switch a mineral back on while its storage is
  full, it goes off again with the next chunk of it your MPU finishes. When its storage fills, the alarm sounds unless
  *Skip full cargo alarm for disabled ores* is on. Off at first. On ships whose minerals all share one storage, it is
  dimmed and you can't switch it on, nor the three settings that go with it, below.
- *Count chunks in the cargo hold*, on its right: on, the ore the chunks in your hold will give counts as stored, so a
  mineral goes off as a chunk of it comes into the hold and fills its storage, and back on only with the free space set
  beyond that ore. Off at first. You can switch it only while *Auto-disable ores when full* is on.
- *Free space to re-enable*: how much room, in kg, a mineral's storage needs before the mod switches it back on: 1, 10,
  100 or 1,000 kg, starting at 100 kg. You can change it only while *Auto-disable ores when full* is on.
- *Iron rule*, with the iron to keep on its right: on, Fe's switch is the mod's, on while your ship holds less iron
  than that amount (with the iron of the chunks in your hold, while *Count chunks in the cargo hold* is on), and off
  from that amount on. If you switch Fe yourself, the mod sets it back within a second. Switched off, it leaves Fe's
  switch as it is, yours again. Off at first. The iron to keep goes from 0 kg to 5,000 kg, in steps of 1,000 kg,
  starting at 2,000 kg, and no higher than your ship's iron storage holds; at 0 kg, Fe stays off. You can switch it
  only while *Auto-disable ores when full* is on, and change the amount only while the rule is on too.
- *Skip full cargo alarm for disabled ores*: on, your ship's alarm stays quiet when the storage of a mineral you
  switched off fills up. Switch the mineral back on, or this off, and the alarm sounds then if its storage is still
  full. Off at first.
- *Refueling mode*: on, chunks with water count as fuel until your tank reaches the target: every one keeps a coloured
  info box and your arm takes it, and your drones go for the best ones (see above). Off at first.
- *Target remass %*: how full Refueling mode fills your tank, from 0 % to 100 %, starting at 100 %. You can change it
  only while Refueling mode is on.
- *At least the Transit reserve*, on its right: on, the target is at least your HUD's *Transit reserve*, the remass the
  trip back to the station burns on your main drives with your ship and cargo as they are now (without it, the slower
  xenon drive flies the rest); never more than a full tank. Off at first. You can switch it only while Refueling mode is
  on.
- *Bypass mode*: on, the mod does nothing for now, as if the switch at the top were off: the *Geologist* tab's rows
  judge the chunks again, with their own switches and *Minimum value*, and no mineral is switched off or back on. Your
  settings stay as they are. It's never saved: every dive starts with it off.
- Last, only while something stops Refueling mode, a line that says what: *Refueling mode (ERROR: No MPU)*, *Refueling
  mode (ERROR: MPU makes no remass)*, or *Refueling mode (ERROR: MPU not active)* when it is switched off in the
  *Mechanic* tab.

The sliders work like the ones in the *Geologist* tab. While the switch at the top is off, or *Bypass mode* is on,
everything but those two switches is dimmed, but you can still set it; *Bypass mode* is dimmed too while the switch at
the top is off, and *Refueling mode* and its target while something stops it. Point at a mineral's switch or a slider
to read what it does. Each ship keeps its own settings, saved with your game. If you set
masses before the tab had a switch for each mineral, each mineral keeps the mass it needed then. If you switched H2O
on, back when it had a row, that's forgotten.

In a small window, where the tab is taller than the Onboard Maintenance System, the tab scrolls, with the mouse wheel.

With a gamepad, the D-pad moves down from the switch at the top into the mineral switches, up and down either column,
left and right between a mineral's switch and its slider, down from the last mineral through the switches and the
sliders at the bottom to *Bypass mode*, and right to the second setting on a row and back, and the description of what
you select shows under it. The tab scrolls to what you select, and with the right stick. Press A on a slider to change
it with left and right, then A or B when you are done.

In the picture, Refueling mode is on, and a chunk needs less of a dear mineral than of a cheap one: 200 kg of Be, the
dearest, and 200 kg more for each step down in price, to Fe, the cheapest. *Auto-disable ores when full* is on too, and
Fe was switched off by hand, so it says *MANUAL*. The *Iron rule* is off, so its amount is dimmed.

![The GBM tab, switched on, with each mineral's switch, mass and worth, the line on the geologist, and the switches and sliders at the bottom](images/GeologyByMass-settings.png)

## Changes how the game plays

Compared to the normal game, while the mod's switch is on, which chunks keep a full info box, and which ones your arm and
your drones go for, depends on how many kg they hold of the minerals you switch on in its tab, not on what they are
worth or on the minerals switched on in each row, and an info box shows a chunk's value along with its kg, without the
game's wait. With Refueling mode on too, chunks also count as fuel to refill your
tank: every one keeps an info box, coloured by how much of it would be wasted, and your arm takes it, while your drones
and your NT Mining Companion go for the best ones. With *Auto-disable ores when full* on, the mod also switches a
mineral off in its tab when more of it comes into its full storage, and back on once it has room again, and with the
*Iron rule* on too, it sets Fe's switch to keep the iron you set aboard, and no more. With the switch off, or
*Bypass mode* on, nothing changes.

If the info boxes, the arm, the drones, the full cargo alarm or the *Geologist* tab do something wrong, try again
without the mod before you report a bug to the game's developers.

## Works with other mods

[DroneAltPriorities](DroneAltPriorities) also adds a tab right after the *Geologist* tab: both show, this mod's **GBM**
tab first. With this mod's switch on, DroneAltPriorities ranks only the identified chunks the masses or Refueling mode
let through, then the ones not identified yet, and [ArmAltTargetSelection](ArmAltTargetSelection) picks the arm's
target only among those.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
GeologyByMass/i18n/en.po GEOLOGYBYMASS_TAB = "GBM" | images/GeologyByMass-settings.png, images/GeologyByMass-geologist-with.png
GeologyByMass/Settings.gd ENABLED.default = false -> off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_ENABLED = "Judge ore by mineral mass instead of the Geologist tab's switches and minimum value" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd RESET_AT_DIVE.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_RESET_AT_DIVE = "Start every dive with the mineral switches at their defaults" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd AUTO_DISABLE.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_AUTO_DISABLE = "Auto-disable ores when full" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd COUNT_HOLD.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_COUNT_HOLD = "Count chunks in the cargo hold" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REENABLE_FREE.default = 2 -> 100 kg | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REENABLE_FREE.min = 0 -> 1
GeologyByMass/Settings.gd REENABLE_FREE.max = 3 -> 1,000 kg
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REENABLE_FREE = "Free space to re-enable" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd IRON_RULE.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_IRON_RULE = "Iron rule" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd IRON_TARGET.default = 2000 -> 2,000 kg | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd IRON_TARGET.min = 0 -> 0 kg
GeologyByMass/Settings.gd IRON_TARGET.max = 5000 -> 5,000 kg
GeologyByMass/Settings.gd IRON_TARGET.step = 1000 -> 1,000 kg
GeologyByMass/Code.gd _GEOLOGY_BY_MASS_REENABLE_INTERVAL = 1.0 -> within a second
GeologyByMass/i18n/en.po GEOLOGYBYMASS_MANUAL_OFF = "MANUAL" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd BYPASS.default = false -> starts with it off
GeologyByMass/i18n/en.po GEOLOGYBYMASS_BYPASS = "Bypass mode" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd SKIP_FULL_ALARM.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_SKIP_FULL_ALARM = "Skip full cargo alarm for disabled ores" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REFUELING.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUELING = "Refueling mode" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REFUEL_TARGET.default = 100 -> 100 % | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REFUEL_TARGET.min = 0 -> 0 %
GeologyByMass/Settings.gd REFUEL_TARGET.max = 100 -> 100 %
GeologyByMass/Settings.gd REFUEL_TARGET.step = 5 -> 5 %
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUEL_TARGET = "Target remass %" | images/GeologyByMass-settings.png
GeologyByMass/Settings.gd REFUEL_TRANSIT.default = false -> Off at first
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUEL_TRANSIT = "At least the %s" -> At least the | images/GeologyByMass-settings.png
game: Transit reserve, the HUD's name for the remass the trip back burns on the main drives (i18n/en.po HUD_RETURN_FUEL; ships/ship-ctrl.gd sensorGet return.fuel), in the switch's label in the settings picture
GeologyByMass/InfoBox.gd _GEOLOGY_BY_MASS_SHADES[0] = Color(0.2, 1, 0.2) -> green
GeologyByMass/InfoBox.gd _GEOLOGY_BY_MASS_SHADES[1] = Color(1, 1, 0.2) -> yellow
GeologyByMass/InfoBox.gd _GEOLOGY_BY_MASS_SHADES[2] = Color(1, 0.184314, 0.160784) -> red
GeologyByMass/InfoBox.gd _GEOLOGY_BY_MASS_SHADE_BRIGHTNESS = 0.7 -> dimmer
GeologyByMass/Code.gd _GEOLOGY_BY_MASS_IRON_SHADE = 0.5 -> yellow
game: Colorblind mode, the setting's name on the Accessibility tab of the game's Settings (i18n/en.po SETTINGS_COLORBLIND_MODE), which recolours the whole screen, the HUD included (accessability/ColorblindCorrection.tscn, a CanvasLayer at layer 30 above the HUD's 6)
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUELING_NO_MPU = "Refueling mode (ERROR: No MPU)"
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUELING_NO_REMASS = "Refueling mode (ERROR: MPU makes no remass)"
GeologyByMass/i18n/en.po GEOLOGYBYMASS_REFUELING_MPU_OFF = "Refueling mode (ERROR: MPU not active)"
GeologyByMass/i18n/en.po GEOLOGYBYMASS_MINERAL_SWITCH = "Count this mineral: a chunk with at least its mass passes every row of the Geologist tab." -> counts for every row
GeologyByMass/Settings.gd MIN_MASS.default = 0
GeologyByMass/Settings.gd MIN_MASS.min = 0 -> 0 kg
GeologyByMass/Settings.gd MIN_MASS.max = 2000 -> 2,000 kg
GeologyByMass/i18n/en.po GEOLOGYBYMASS_MIN_MASS = "Least mass of this mineral, as your geologist estimates it, for a chunk to pass while its switch is on." -> as your geologist estimates
GeologyByMass/SettingsUI.gd SLIDER_FORMAT = "%s " | images/GeologyByMass-settings.png
GeologyByMass/SettingsUI.gd VALUE_FORMAT = "%s E$" | images/GeologyByMass-settings.png
GeologyByMass/SettingsUI.gd STAT_FORMAT = "%s: %s" | images/GeologyByMass-settings.png
GeologyByMass/SettingsUI.gd PREDICTION_FORMAT = "%.0f%%" | images/GeologyByMass-settings.png
GeologyByMass/i18n/en.po GEOLOGYBYMASS_NO_GEOLOGIST = "WARNING: No Geologist on board. The values above will have no effect." -> a warning
game: Price prediction accuracy, the crew stat's name, as the Your Crew tab shows it (i18n/en.po CREW_STATS_GEOLOGIST_PREDICTION; enceladus/Crew.tscn GeologistPredictionLabel), in the settings picture
game: 10 % to 90 %, the crew's Price prediction accuracy from the least talented geologist to the most, the talent raised by good morale and lowered by bad (CurrentGame.gd deriveStats CREW_STATS_GEOLOGIST_PREDICTION, getCrewStats)
game: 100 %, the info boxes' kg off by up to 100 % less the Price prediction accuracy (hud/MineralMark.gd _ready, CurrentGame.gd getGeologistAccurancy)
note: 60 % and 40 %, an example of that rule: change it with it
note: 10, the free space between 1 and 100 kg: REENABLE_FREE's values are powers of ten, so the slider shows 10 to each (Settings.gd reenableFreeKg): change it with those
note: 200 kg, the least mass of Be and the step of the example in the settings picture (its steps in _shots/shots.psd1, by the game's base prices, CurrentGame.mineralPrices): change it with that
-->
