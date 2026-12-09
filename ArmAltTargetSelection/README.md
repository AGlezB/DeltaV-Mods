# ArmAltTargetSelection - ΔV: Rings of Saturn

Changes how the AR-1500 salvage arm (`SYSTEM_SALVAGE_ARM` on a ship) chooses its
target. Station dock arms are left alone.

![What the mod changes, shown on the Eagle-Prospector-VP](../_wiki/images/ArmAltTargetSelection-area.png)

Eagle-Prospector-VP, arm base at the white dot, ship facing right. Cyan: the area the mod gives the arm, the arm's
45 m reach ahead of its base, a polygon of `AREA_SEGMENTS` straight segments (the dots). Purple: the first 7 m ahead
of the arm base, whose targets are taken last among targets of their kind. Dashed rectangle: the game's own area.

## Warning
This mod changes how the game plays. Compared to vanilla, the AR-1500 arm on your ship:
- only takes targets it can reach, not from the game's much larger area;
- also takes targets right next to its base, but only when no other target of their kind is in reach;
- takes derelicts first, then other ships, then every other object, then chunks, then roids, and among targets of
  one kind the one best lined up with the intake, not the one that came into range first;
- drops its target and empties its queue as soon as the arm is switched off, and picks a fresh target when the arm is
  switched on again;
- takes a ship your *OME Maintenance drones* are repairing, which the game keeps from it until the repair is done: a
  workaround for a bug in the game, to be removed once the game fixes it.

Before reporting a bug with the arm to the game's developers, check that it also happens without the mod.

## What it does and why

### 1. Target area
- **What:** the shape of the arm's dock area (`areaDockArea`) is replaced with the area the arm can reach:
  the half of a circle around the arm base, with the arm's reach as its radius, in the direction the arm faces, cut
  by a line through the arm base across that direction. On most ships the arm faces forward; on the OCP-209, whose
  arm mounts are turned, it points out of the side opening. Since this is the area itself, the game's own checks
  follow it: only targets in it enter the arm's queue, and a target that leaves it is dropped.
- **Why:** the game's area is much bigger than what the arm can reach (it extends 78.5 m ahead of the arm base,
  the arm reaches 45 m), so the arm would pick targets it cannot bring in. The area ends at the reach even straight
  ahead, where the intake sits in front of the arm base: a target beyond it can only be brought in once the ship has
  closed in on it, so with the ship still or slow the arm would pick, and keep, a target it can't bring in.
- **Shape:** a polygon of `AREA_SEGMENTS` straight segments along the arc, plus the line at the arm base.
  A straight segment cuts slightly inside the circle, most in the middle of the segment. A mineral chunk's radius
  is about 1 m and a chunk counts as in the area as soon as its edge touches it, so the difference only shows as a
  slightly later detection right at the edge.
- **Reach:** `2 * scale * arm scale * armLength`, read from the arm itself (45 m for the AR-1500; the game
  shows 10 units as 1 m).

### 2. The strip next to the arm base
- **What:** the game's own area starts some way ahead of the arm base (7 m for the AR-1500), so the strip
  between the two was never targetable. The new area covers it, but a target there is taken only if no other
  target of its kind (see 3) is valid. The edge is read from the game's own area before it is replaced.
- **Why:** a target there is close but awkward to bring in, right next to the ship. It is better than nothing,
  but any other target of its kind in reach comes first. A kind that comes earlier still comes first: a derelict
  alongside the ship, its centre often in the strip, comes before any chunk.

### 3. Target choice
- **What:** the kind of target comes first: derelicts, then other ships, then every other object (lifepods,
  containers, drones, AI cores, frozen bodies, ...), then chunks, then roids. Among targets of one kind, the best
  (among those outside the strip, see 2) has the lowest weighted sum of the distance to the intake's centerline and
  the distance to the entry point. `BALANCE` sets the weight: `1.0` = only the centerline counts, `0.5` = both equal,
  `0.0` = only the entry point. The game still keeps the current target until it is lost or taken in, so a derelict
  that comes into reach waits until the target the arm already has is in.
- **Why:** the game takes the first target in its queue, the one that entered the area first, wherever it is. A
  derelict is never taken in, so it works its way to the front of the queue as the targets ahead of it are taken in
  or leave the area, and the game goes for it as soon as the arm is free: here it comes first by its kind, since a
  ship's centre is too far from its hull to judge it by where its centre is. Among the rest, every other object comes
  before chunks (an oddity brings a reward of its own), and chunks, the ore the ship mines, before roids. Among
  targets of one kind, the one lined up with the intake is the easiest and quickest to bring in.
- **Kinds:** read from what the game gives each object (`_targetKind`). A ship is in the group every ship model's
  scene puts it in (`SHIP_GROUP`), but ATLAS, the racing drone, the locust drones and the mines, in that group too,
  have the model `DRONE_MODEL` and count as other objects; lifepods, containers, the NT Mining Companion and the B8
  Claim Beacon aren't in the group. A derelict is a ship whose faction reads `DERELICT_FACTION`, as the game's
  `ship-ctrl.gd` `_getFaction` gives for a derelict and for any ship out of remass or power (`isHelpless`). Chunks
  and roids are told by their scripts (`CHUNK_SCRIPT`, `ROID_SCRIPT`), whose paths a mod extending them keeps.
- **Entry point:** the middle between the grinder's two rotors (`grinder1node`, `grinder2node`), or between the
  excavator's two claws (`Claw Left`, `Claw Right`). Ships with neither (the OCP-209, which takes targets
  in through a side opening) use the ship's centre, which is the middle of that opening.
- **Intake centerline:** the line through the entry point along the direction the arm faces (the arm's local
  up). For a grinder or excavator at the front that is the ship's centerline; for the OCP-209, whose arm
  mounts are turned, it runs straight out through the side opening. (The arm's tilted `feedVelocity`
  is not used.)
- All of these are taken from the ship's own nodes, so any ship that mounts an arm works without a list of models.

### 4. Switching off and on
- **What:** when the arm is switched off, its target is dropped as soon as it is released (the game releases
  it in the same frame) and its queue is kept empty while the arm is off, so nothing is selected and nothing stale
  is kept. When the arm is switched on
  again, the queue is rebuilt from the bodies in the area at that moment, and a fresh target is chosen.
- **Why:** the game keeps the target until the arm is fully retracted (up to a second), and keeps the old queue
  when the arm is switched on, so the arm can hold on to something it was told to let go, or pick up a target
  that is long gone.

### 5. A ship the repair drones are working on (a workaround)
- **What:** the *OME Maintenance drones* no longer hold the ship they repair in the ship's target list, so the arm
  takes it as it takes any other ship. The drones go on repairing it while the arm holds it.
- **Why:** this works around a bug in the game, and goes once the game fixes it.
  - The game gives each target to one system of the ship only (`ship-ctrl.gd` `isValidSystemTarget`). The repair
    drones hold the ship they repair there in every frame (`drone-plant.gd` `_physics_process`, `addSystemTarget` while
    `sanbus` is on). So the arm ignored that ship, even well inside its reach, until the repair was done
    (`DockingArm.gd` `isValidTarget`). The ship can be a derelict set to *Friendly* in the OMS *Pilot* tab, which the
    drones repair as they repair any ship the player's ship supports.
  - The drones never need that hold. Their search (`scanForTarget`, unlike the haul and tug drones' search) never asks
    whether a ship is held, and they repair a ship whether they hold it or not.
  - So repair plants get `sanbus` off. Switching the arm off and on never cleared that hold.

## For modders
- Script extension of `res://ships/modules/DockingArm.gd` (`installScriptExtension` in `ModMain.gd`).
  The tag `group = DockingArm` in `Mod.manifest` names that game script.
- **A second script extension, a workaround:** `DronePlant.gd` extends `res://weapons/drone-plant.gd`. It's the
  workaround in section 5: delete it, and its line in `ModMain.gd`, once the game fixes the bug.
  - It overrides `_ready` only, without calling the parent's (Godot runs every level, the base first), and turns
    `sanbus` off on a plant whose `droneFunction` is `REPAIR_FUNCTION` (its constant).
  - Other mods may extend `drone-plant.gd` too: this one adds no member besides that constant, and changes no other
    kind of plant.
- Overrides: `_ready` (builds the area), `_physics_process` (switch off/on handling) and
  `switchTarget` (the target choice). `_ready` and `_physics_process` never call the parent's: Godot runs them at
  every level of the script chain, the base first for `_ready`, and the child first for `_physics_process`.
  `switchTarget` calls the parent's (`.switchTarget()`) for arms the mod does not apply to.
- Other functions are `_reach`, `_buildArea`, `_intakePosition`, `_targetingClawsOf` (an excavator's claws, found
  once per excavator: the game asks for a target every physics frame while the arm has none, and `find_node` searches
  the whole excavator) and `_targetKind` (a target's kind: `KIND_DERELICT`, `KIND_SHIP`, `KIND_OTHER`, `KIND_CHUNK`
  or `KIND_ROID`, an enum in the order the arm takes them); members are `_targeting`, `_wasEnabled`, `_rear` (how far
  ahead of the arm base the game's area started) and `_targetingClaws` (each excavator's claws, by its instance id).
  If you stack another mod on `DockingArm.gd`, keep your member and constant names different.
- The area's `CollisionShape2D` gets a new `ConvexPolygonShape2D` in place of the game's `RectangleShape2D`;
  nothing in the game reads that shape, only the area's overlaps.
- The mod only applies where `systemName == "SYSTEM_SALVAGE_ARM"` and the arm has a `ship`.
- Constants at the top of `ArmAltTargetSelection/Code.gd` inside the zip: `BALANCE`, `AREA_SEGMENTS`, `INTAKES`.
  Below them, the game's marks of each kind of target (`SHIP_GROUP`, `DRONE_MODEL`, `DERELICT_FACTION`,
  `CHUNK_SCRIPT`, `ROID_SCRIPT`) follow the game, not a choice of the mod's.
- Tested in the harness (`_tests\`, suite `units`; the workaround in suite `drones`): a headless Godot 3.6 with the
  game's scripts (`DockingArm.gd`, `drone-plant.gd`, `Tool.gd` ...) and stub scenes. The real check is playing the game.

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
