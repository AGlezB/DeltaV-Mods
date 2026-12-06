# AstrogationConditionalAutopilot - ΔV: Rings of Saturn

The Astrogator tab's *Use autopilot* switch turns on when *Enceladus Prime station* is the destination picked, and off
when any other is.

## Warning
This mod changes how the game plays. Compared to vanilla:
- with a destination in the rings picked, *Use autopilot* is off, so *PLOT A COURSE* leaves the flying to you: the
  autopilot no longer brings the ship up to the travel velocity with its nose towards the destination, and the trip
  goes ahead once you fly that velocity yourself, whichever way the ship faces;
- the switch follows every destination the tab picks, so a change you make by hand lasts only until the tab picks one
  again.

Before reporting a bug with astrogation or the autopilot to the game's developers, check that it also happens without
the mod.

## What it does and why
- **What:** in the Astrogator tab of the Onboard Maintenance System (OMS, `J` by default), *Use autopilot* turns on
  whenever the tab picks *Enceladus Prime station* as the destination, and off whenever it picks any other: when you
  pick one in the list, when the tab shows (it picks the one picked before again), when the list refreshes, and when
  the destination picked is gone and the tab falls back to *Enceladus Prime station*. You can still flip the switch by
  hand before *PLOT A COURSE*; that lasts until the tab picks a destination again. Moving the velocity slider leaves
  it alone.
- **Why:** with the switch on, *PLOT A COURSE* has the autopilot bring the ship up to the travel velocity with its nose
  towards the destination, so the ship has to face where it goes; a player who flies tail first wants it off. The trip
  back to the station goes ahead only from a standstill with the nose pointed out of the rings, which the autopilot
  does by itself, so there the switch is worth having on.
- Nothing is remembered: the switch is set again at every pick, and the game turns it on in every new dive.

## For modders
- Script extension of `res://hud/AstrogatorPanel.gd` (`installScriptExtension` in `ModMain.gd`), the Astrogator tab's
  destination list, velocity slider and switches. The tag `group = Astrogation` in `Mod.manifest` names the part of
  the game it changes.
- What the switch does: *Use autopilot* (`HUD_ASTROGATION_AUTOPILOT_MATCH`, the tab's `matchVelocityNode`) writes the
  ship's `astrogationVelocityMatch` from its `toggled` (`_matchVelocityChanged`), which `Game.gd` `initiateFastTravel`
  reads at *PLOT A COURSE*: on, it switches `autopilot` on and gives it a velocity (`autopilotDesiredVelocity` and
  `aiImperativeDirection`: the travel velocity towards the destination, or none for *Enceladus Prime station*, a hot
  burn) and a heading (`autopilotDesiredRotation`, towards the destination). `ship-ctrl.gd` `handleTrajectoryProgress`
  moves the trip on while the ship's velocity is close to that one, and for the station only while its nose points out
  of the rings. The switch isn't saved: `astrogationVelocityMatch` is on in every new ship (`ship-ctrl.gd`), so in
  every dive, and the tab takes it in its `_ready`.
- Where the tab picks a destination: `_destinationPicked(idx)`, which sets `currentDestination`. The game calls it from
  the list's `item_selected` (connected by name in `_ready`, so the override gets it), and from `fillDestinations`,
  which runs when the tab shows (`visibility_changed`) and when the list refreshes (`employmentChanged`,
  `poiDiscovered`) and picks the destination picked before again, or the first one, the station, when it is gone
  (`CurrentGame.gd` `getCourseDestinations` lists the station first, `DESTINATION_ENCELADUS`). The velocity slider's
  handler, `_travelVelocityChanged`, calls it too while another destination is picked, only to check again whether that
  one is too close (`HINT_POI_TOO_CLOSE`): that isn't a pick.
- Overrides, each calling the parent's first:
  - `_destinationPicked`: then sets the switch's `pressed` to whether `currentDestination` is `_ACA_ENCELADUS`, unless
    the slider called it. Setting `pressed` emits `toggled` when the value changes (Godot 3), so the game's handler
    writes the ship.
  - `_travelVelocityChanged`: with `_acaSliding` set around the parent's call.
- Constant `_ACA_ENCELADUS`; member `_acaSliding`. No tunables. Other mods may extend `AstrogatorPanel.gd` too: this
  one overrides only the two functions above.
- Tested in the harness (`_tests\`, suite `astrogation`): a headless Godot 3.6 with the game's `AstrogatorPanel.gd` and
  stubs. The real check is playing the game.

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
