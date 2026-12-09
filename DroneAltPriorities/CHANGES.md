# DroneAltPriorities - Changes

## 1.2.1
- README: its links to the repository's docs point to `_docs\`, where the docs moved.

## 1.2.0
- The mod's OMS tab shows only on a ship with MPI Tug drones or MLF Haul Drones, the plants its settings apply to; a
  ship with none of them, or with only OME Maintenance drones, has no tab. Where the HUD builds the OMS before the ship
  has listed its equipment (the simulator, a preheated ship), the tab comes as soon as it does.
- On a ship with tug drones but no haul drones, *Intake*, which counts only for haul drones, is disabled and dimmed: it
  stays on the tab, and the D-pad still reaches it and shows its description.
- The line on what the mod does under the switch is gone (the wiki explains it), and each description is one short
  line; *Intake*'s says it counts for haul drones.
- The tab goes after the Geologist tab and after the tabs other mods add there, so it keeps its place whichever is
  added first.
- `Settings.gd`: new `DRONE_FUNCTIONS`, the plants the settings apply to, which `Code.gd` also reads; a weight may name
  the plants it counts for in `functions`, as *Intake*'s entry in `WEIGHTS` does. `SettingsUI.gd`: `HINT` removed;
  `setup()` takes the ship's plants; each row is dimmed on its own. `OmsScreen.gd`: new `_droneAltPrioritiesFitted()`
  and `_droneAltPrioritiesPlace()`; the tab is tried again on the ship's `systemsChanged` and `setup`.
- README: when the tab shows, *Intake* on a ship without haul drones, the tab's place, the new constants and members.

## 1.1.4
- README: the sections of the repository's docs it points to are links instead of italics, which in those docs now mark
  only text the game shows.

## 1.1.3
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.1.2
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.

## 1.1.1
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.1.0
- With a gamepad, the D-pad goes down from the switch at the top of the mod's OMS tab through each slider to *Reset to
  defaults*, and back up, and no longer leaves the tab (`SettingsUI.gd` `_linkFocus()`).
- A slider's description shows when its value is selected with the D-pad, and when the mouse is on its value, not
  only on its bar.
- *Reset to defaults* shows its description (`DRONEALTPRIORITIES_RESET_DESC`) on hover and when selected: the released
  game draws only the tooltips of its own tooltip node, which the button's row now has.
- `SettingsUI.gd`: new `GAME_SLIDER_VALUE`, `GAME_SLIDER_BAR`, `GAME_TOOLTIPS` and `DESCRIPTION_SUFFIX`, for the paths
  and the suffix that were written inline.
- `Code.gd`: new `WORLD_UNITS_PER_METRE`, for the figure that was written inline. `_dapCriteria()` takes the plant's
  range from `scanForTarget`, and gives a chunk's figures by the key of their weight (`value`, `mass`, `intake`), which
  `_dapChoose()` reads by key instead of by position.
- README: the D-pad and the descriptions on the tab, the new constants, `_dapCriteria()`'s figures by key; the list of
  scripts leaves out `ModMain.gd`.
- Adds this CHANGES.md.
