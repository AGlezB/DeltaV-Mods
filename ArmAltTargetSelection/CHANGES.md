# ArmAltTargetSelection - Changes

## 1.5.0
- The arm takes a ship the *OME Maintenance drones* are repairing, such as a derelict set to *Friendly*. Until now it
  ignored that ship, even well inside its reach, until the repair was done. The drones go on repairing it while the arm
  holds it.
- It's a workaround for a bug in the game, to be removed once the game fixes it: the repair drones held the ship they
  repaired in the ship's target list, which keeps every other system off it, though they never need that hold. New
  `DronePlant.gd`, a second script extension (of `weapons/drone-plant.gd`), turns `sanbus` off on repair plants
  (`REPAIR_FUNCTION`).
- README: the Warning, a new section 5 and For modders say so.

## 1.4.0
- The buffer area is gone: the arm's area is the half of its reach circle around the arm base, in the direction the
  arm faces, so the arm no longer takes a target beyond its reach straight ahead, which it couldn't bring in while the
  ship was still or slow. The constant `BUFFER_AREA_FACTOR` is removed.
- README: the picture without the buffer area and its caption, the Warning, section 1 (What, Why) and For modders say
  so.

## 1.3.3
- README: the Warning and Switching off and on say "the arm" where an "it" beside "on" or "off" could be read as the
  arm's target.

## 1.3.2
- README: the picture's caption is plain text instead of italics, which in the repository's docs now mark only text the
  game shows.

## 1.3.1
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.3.0
- The arm takes targets by kind first: derelicts, then other ships, then every other object (lifepods, containers,
  drones, AI cores, frozen bodies, ...), then chunks, then roids. The strip next to the arm base and the score
  (`BALANCE`) now decide only among targets of one kind. This fixes the arm passing over a derelict in reach for
  chunks: a ship's centre is far from its hull, and judged by it a derelict alongside, its centre often in the strip,
  lost to any chunk, while the game goes for it as soon as the arm is free.
- New `_targetKind` (a target's kind, one of the enum `KIND_DERELICT`, `KIND_SHIP`, `KIND_OTHER`, `KIND_CHUNK`,
  `KIND_ROID`), and the constants of how the game marks each kind: `SHIP_GROUP`, `DRONE_MODEL` (ATLAS, the racing
  drone, the locust drones and the mines count as other objects), `DERELICT_FACTION` (also any ship out of remass or
  power),
  `CHUNK_SCRIPT`, `ROID_SCRIPT`.
- The manifest's description and the README (the picture's caption and its legend, *Warning*, sections 2 and 3, *For
  modders*) say so.

## 1.2.8
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.

## 1.2.7
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.2.6
- An excavator's claws are found once per excavator instead of on every choice of target, which the game asks for on
  every physics frame while the arm has none (`_targetingClawsOf`, `_targetingClaws`).
- The README says Godot, not the mod loader, runs `_ready` and `_physics_process` at every level of the script chain,
  and that the mod is tested in the repository's harness.

## 1.2.5
- The description in `Mod.manifest` is worded for players, as the root README's summary.

## 1.2.4
- The README's *Disclaimer* no longer names the author.

## 1.2.3
- The README's image moved out of the mod into the repository's users' wiki
  (`_wiki/images/ArmAltTargetSelection-area.png`, was `TargetSelection.png`), which the README now links: the zip
  no longer carries it.
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.2.2
- The script extension is now `ArmAltTargetSelection/Code.gd` (was `DockingArmTargetSelection.gd`): edit the
  constants there. No change in behaviour.
- Adds this CHANGES.md.
- The README no longer states the version (it is in `Mod.manifest` and here), and its Install step says to remove
  any other version of the mod from the `mods` folder.
- The README starts with a *Warning*: what the mod changes compared to vanilla, and to check a bug without the mod
  before reporting it to the game's developers.
- The mod's id is now `AGlezB.ArmAltTargetSelection`, and its author is capitalized the same way (both were lowercase).

## 1.2.1
- When the arm is switched off, the mod drops the target itself again, as up to 1.1.2. Keeping the queue empty
  while the arm is off now comes on top of that instead of replacing it. Both wait for the game to release its hold
  on the target, which it does in the same frame.
- The README names the constants without quoting their values.

## 1.2.0
- While the arm is off, its queue is kept empty, from the frame after it is switched off.
- The mod's own release of the target on switch-off was removed, leaving the drop to the game (restored in 1.2.1).
- The number of segments of the area's shape is a constant, `AREA_SEGMENTS`, raised so the shape follows the circle
  more closely.
- The README and the image are updated.

## 1.1.2
- Fix: the buffer area points the way the arm faces, not towards the ship's front. Only turned mounts change: on the
  OCP-209 it now points out of the side opening instead of towards the nose.

## 1.1.1
- The constant `FRONT_EXTENSION` is renamed `BUFFER_AREA_FACTOR`: what the code and the README called the front
  extension is now the buffer area, and the README explains it in its own item. No change in behaviour.
- The image shows the buffer area in orange; the strip is now purple.

## 1.1.0
- New target area: instead of shrinking the game's rectangle, the mod gives the area a new shape, the arm's reach
  circle moved forward by `FRONT_EXTENSION` of the reach and cut at the arm base.
- The strip next to the arm base, outside the game's own area, is now inside it, and a target there is taken only
  when no other valid target exists. Its edge is read from the game's own area.
- The mod no longer checks the reach itself: the game's checks follow the new area, so targets out of reach never
  enter the queue, and a held target that drifts out of reach is dropped.
- A chunk counts as in reach once its edge touches the area, about 1 m more at the edge. If the arm grabs a target
  in the strip because nothing else was there, it doesn't switch when a better one appears.
- The README and the image are updated.

## 1.0.5
- README only: it no longer says ArmAltPullBehavior uses the same entry point on every ship, which stopped being
  true when that mod left ships without a grinder or excavator to the game.

## 1.0.4
- All logging is removed (the area-resize line and the "left shape alone" line), and so are the log notes in the
  README. No change in behaviour.

## 1.0.3
- Renamed from ArmAlternativeTargeting: the folder, the mod ID (`aglezb.ArmAltTargetSelection`), the manifest, the
  README and the log prefixes. The script is now `DockingArmTargetSelection.gd` and the image `TargetSelection.png`.
  The game sees a new mod, so remove the old zip. No change in behaviour.

## 1.0.1
- The intake centerline follows the direction the arm faces, instead of the arm's tilted `feedVelocity`.
- On ships with no grinder or excavator (the OCP-209), the entry point is the ship's centre instead of the dock
  slot, as in ArmAltPullBehavior (then ArmAlternativePhysics). Ships with a grinder or excavator score targets as
  before.
