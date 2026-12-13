# ArmAltPullBehavior - ΔV: Rings of Saturn

Changes how the AR-1500 salvage arm (`SYSTEM_SALVAGE_ARM` on a ship) brings a target in and holds it: while feeding,
along a path into the grinder or excavator that keeps clear of the rotors, claws and hull, without stopping at the
opening, and never so fast near the hull that a hit on it damages the ship; while not feeding, at the dock slot, steady
against the ship's thrust and turns. From the moment the arm locks on a target, the player's ship turns no faster than
the arm can hold it through and keep its lock on it. Station dock arms are left alone.

**Only ships with a grinder or an excavator are covered.** On any other ship (the OCP-209, for one) the mod
does nothing at all and the game's own arm handling applies.

![While feeding, shown on the Eagle-Prospector-VP](../_wiki/images/ArmAltPullBehavior-feeding.png)

![While not feeding, shown on the Eagle-Prospector-VP](../_wiki/images/ArmAltPullBehavior-not-feeding.png)

Eagle-Prospector-VP, facing up, worked out in the test harness with the mod's own code: paths of a 3 t chunk, the ship
still, coloured by speed. Red: the red line. Yellow: the grinder's rotors; grey: the hull; black dot: the arm base;
square: the dock slot; light grey: what the arm can reach. First picture, feeding (excavator key held), with the
grinder open as feeding opens it: crosses, the gate points; shaded, the straight zone; dark lines, the steepest straight
ways in, and circles, where they cross the red line; orange, the front thrusters; on the right, a close-up of the
grinder and the front of the hold, where every path turns in towards its middle. Second picture, not
feeding: blue, how far in the mod holds a light chunk while the ship turns or brakes; on the right, a close-up of the
grinder. On an excavator (the EIME) the opening is the gap between the claw tips.

## Warning
This mod changes how the game plays. Compared to vanilla, on ships with a grinder or an excavator, the AR-1500 arm:
- while feeding, brings a chunk in along a curved path that keeps it off the outer side of the rotors / claws, without
  stopping it at the opening, faster than the game does, pulling as hard as the arm can hold it on that path, but slows
  it down before the rotors / claws to a speed at which a hit on the hull damages nothing;
- while not feeding, holds the chunk at the dock slot itself, making up for the ship's thrust and turns as far as the
  arm's strength allows, and holds a light one closer to the ship while the ship turns or brakes;
- measures a chunk's speed against the hull, so turning the ship doesn't fling it away or push it into the rotors /
  claws;
- from the moment it locks on a target, slows the ship's turns to what it can hold the target through and keep its lock
  on it: the flight computer turns the ship no faster than that, with the mouse, the fly-by-wire turn keys and the
  autopilot.

On other ships (the OCP-209, for one) nothing changes. Before reporting a bug with the arm to the game's developers,
check that it also happens without the mod.

## What it does and why

### 1. The way in while feeding
- **How the game pulls:** the game always pulls a target towards the arm's dock slot (33.75 m ahead of the arm base on
  the AR-1500), and only while the player holds the excavator key does it also push it straight back, along the
  direction the arm faces (the feed, `feedVelocity`, 28 m/s). A target that is not in line with the opening is pushed
  into the rotors / claws or the hull, and one that is in line is pulled back towards the dock slot as it nears the
  ship, so it comes in slowly.
- **What has to be kept clear (why):** only the outer half of each rotor / claw, the side away from the opening. Between
  them is where chunks go in: touching their inner sides is the grinder or the beak taking the chunk. A chunk keeps off
  the near one's outer half if its centre passes at or inside the **gate point**: a chunk's radius ahead of that
  rotor's / claw's front point. So a chunk coming in at an angle aims past the near one, towards the opposite one,
  but no farther than the opposite one's front point, or it would reach that one's outer half. The paths keep a margin
  inside both (a chunk's radius, or half the opening's half-width if that is less): the arm turns a chunk slowly, and
  a ship turning under its pull moves the opening sideways.
- **The straight zone (what):** where a straight path into the opening passes inside the gate point, at most as steep as
  the steepest one (from inside the gate point to the opposite side's line; about 57° from the centre line on the
  Vulture, with the grinder open as feeding opens it), the chunk comes straight in: towards the middle, or past the gate
  point when it comes in steeper.
- **From anywhere else (what):** the chunk heads for the **join point**, where the steepest straight way in crosses the
  red line, turned aside by `TURN_FACTOR` times the angle it still has to come round, seen from there. The path has the
  same shape at every distance, like a logarithmic spiral: nearly straight far away, bending more near the join
  point, and arriving in line with the steepest straight way in, which it then follows. Close to the join point
  (`JOIN_DISTANCE_FACTOR` chunk radii), within the margin of that way in, the chunk goes straight in if it can pass
  inside the gate point.
- **Why curves, and why that one:** a chunk that comes in from the side can't turn instantly, the arm being weak; going
  first to the opening and stopping there (what this mod did up to 1.5.4) wastes the speed it has. A curve that bends
  late keeps it moving, and `TURN_FACTOR` was chosen from a path simulation: lower makes the last bend too tight for
  the arm, and chunks touched a rotor's outer half.
- **The red line:** the front of the rotors / claws moved forward by `CHUNK_RADIUS_CLEARENCE_FACTOR` times the largest
  mineral chunk's radius. Chunks from the side or at a steep angle are on a straight way in from there on. The radius
  (10.4 units, 1.04 m) is read from the game's mineral scene: every mineral chunk has the same collision circle and
  none is scaled above 1.0. If the scene cannot be read (the game changed), `CHUNK_RADIUS_FALLBACK` (the radius in the
  game files when the mod was made) is used.
- **Speed:** the feed's (`feedVelocity` times the feed, plus the game's own pull where that points in too, ahead of the
  dock slot), but on a bend and while the ship turns no faster than the arm's strength on the chunk allows:
  `FEED_STRENGTH_SHARE` of what it has at the speed the chunk is about to move at (see 3), less what holding the chunk
  against the ship's motion takes. The bend's pull towards its centre is the speed squared times the curvature, and a
  bend tightens towards its end, so the tightest part the chunk reaches while the arm slows it down to the speed that
  allows counts. Near the hull, no faster than a hit on it may be (below).
- **Why that strength:** the arm pulls a moving fed chunk far harder than one at rest, as the game's formula grows with
  the speed difference, and the feed adds to it: its strength at rest, without the feed, is less than half of it.
  Planned with the strength at rest, a chunk crawled round every bend, and nearly stopped while the ship turned, as
  holding it against the turn took almost all of that strength.
- **Hits on the hull (why):** the game counts every contact of the ship with a body that isn't cargo yet as a hit, of
  energy the speed relative to the hull at the contact, squared, times the lighter of the two masses, over
  `IMPACT_ENERGY_DIVISOR`; above `IMPACT_ENERGY_LIMIT` it is an impact, which damages the systems near it: thrusters,
  the arm, reactors (`ships/ship-ctrl.gd` `_integrate_forces`). A chunk counts as cargo only a moment after it enters
  the hold (`cargoBodyGraceTime`, `processCargoBodyEntry`), and the rotors and the cargo baffles knock it about on the
  way in. On the Vulture the front thrusters sit just outside the hold's walls, so an impact there damages them, and at
  the feed's speed a chunk of about 2.5 t or more hits hard enough (the game's own feed is far slower, as its pull back
  towards the dock slot takes most of it).
- **Hits on the hull (what):** wherever the target can reach the hull (from the front of the rotors / claws on: the
  opening, the hold behind it, beside the hull), the mod moves it relative to the hull no faster than a hit with
  `HIT_ENERGY_SHARE` of an impact's energy, the lighter of the target and the ship counting, as in the game; ahead of
  that, no faster than the arm can slow it down to that speed by the front of the rotors / claws. While feeding, that
  braking is `FEED_STRENGTH_SHARE` of the arm's strength at the slower of the chunk's speed and that speed (see 3), less
  what holding the chunk against the ship's motion takes, and the speed is lower by that braking over `RESPONSE_RATE`:
  the chunk follows the speed the mod wants `RESPONSE_RATE` per second behind, so while it brakes it runs that much
  faster than wanted, and would reach the front of the rotors / claws faster than a hit may be. Otherwise the braking is
  `BRAKE_SHARE` of the arm's spare strength. That holds for the path while feeding, the pull straight forward beside the
  hull, and the hold at the dock slot (see 2). `HIT_ENERGY_SHARE` is below 1 for the target's spin (the rotors spin it)
  and the ship's turn at the point of contact. Tuned in the real game, on a Vulture Prospector at 165 and 60 physics
  steps a second: chunks of every mineral fed from ahead, from the side and from beside the nose, the ship still or
  turning. At 1.0 some chunks hit the hull hard enough to count as an impact, and at 0.8 the hardest hits came within a
  tenth of one; at `HIT_ENERGY_SHARE` the hardest hit stayed under three quarters of one, on every ship with a grinder
  or an excavator that can mount the arm (see For modders).
- **Next to the hull:** outside the opening, a circle as big as a chunk, swept along the way the chunk is about to go
  for the red line's clearance, is tested against the ship's own collision shapes. If it touches them, the chunk is
  pulled straight forward instead, in the direction the arm faces, at least to a chunk's radius past the red line.
- **In the opening (what):** between the rotors / claws, behind their front, the way in is the hold, never forward. A
  chunk already behind their tips heads in towards the middle of the hold, the red line's clearance deeper in.
- **In the opening (why):** a chunk that comes in at an angle runs on across the opening before the arm can turn it,
  towards the hull beside the hold: heading for the middle turns it in. Pulled straight forward there, as next to the
  hull, it would go back out of the opening and come round again.
- **Opening:** measured from tip to tip, between the points of the two rotors / claws that reach farthest ahead (from
  their collision shapes). For the EIME's beak that is the gap between the claws' tips, so it follows the beak as it
  opens and closes. It is measured every time, since the rotors and claws move. If it is narrower than a chunk (a closed
  beak), a fed chunk is pulled straight forward to a chunk's radius past the red line and held there until the beak
  opens.
- **The hold behind the opening:** feeding opens the Vulture's grinder wider than its hold, and behind the claws of the
  *K37 TNTRL* and its variants the hold is barely wider than a chunk. The paths still aim at the whole opening: a chunk
  that comes in off the middle touches the hold's walls on its way to the middle, no faster than a hit may be (above).
  Cutting the opening to what the hold lets a chunk into without touching its walls would narrow every path, and
  chunks from the side would come round much further and more slowly: on the Vulture the steepest straight way in
  would fall from about 57° to about 29° from the centre line, and on the K37 TNTRL the opening would be about 0.1 m
  either side of the middle.

### 2. Holding while not feeding
- **What:** the mod holds the target at the dock slot itself, where the game's pull would take it. It comes to the dock
  slot quickly and slows down near it without overshooting: `RESPONSE_RATE` sets how quickly. Behind the red line and
  outside the corridor (in line with the opening), where the straight line to the place it is held at would come too
  close to the hull (the room the red line keeps, swept as above), the target is pulled straight forward first, to a
  chunk's radius past the red line, until that line is clear.
- **Why:** the game's pull only acts once the target lags, and overshoots the dock slot by several metres; when the ship
  turns or thrusts, the target swings out, far enough for the arm to let go of it.

### 3. Holding against the ship's motion
- **What:** feeding and holding, the mod works out the force the target needs and has the game's formula give it, by
  choosing the speed difference that makes the formula give that force. The target needs:
  - what the point of the hull under it does: the ship's acceleration (measured from the change in the ship's velocity
    over a frame, leaving out what the mod's own push did to the ship, smoothed over `ACCEL_SMOOTHING`) and the pull
    towards the ship's centre as the ship turns (its turning speed squared times the distance);
  - the sideways throw a turning hull gives a target that moves relative to it (twice the turning speed times its
    speed);
  - and `RESPONSE_RATE` times the difference between the speed it should move at relative to the hull (along its path,
    or towards where it is held) and the speed it moves at.
- **The arm's strength:** the force is never more than the game's own pull could give at the target's speed relative to
  the hull: what its formula gives at a speed difference of that speed plus maxVelocity (plus the feed while feeding).
  At rest relative to the hull, on the Vulture's AR-1500, that holds any chunk over 1.25 t through about 16 m/s² of
  acceleration along the arm and a steady turn of about 35°/s at the dock slot. Beyond that the target falls behind
  until the ship's motion eases; the target's own speed relative to the hull is cut, while the ship turns, so its
  sideways throw stays within `BRAKE_SHARE` of the strength left.
- **While feeding:** the chunk's own movement relative to the hull (the bend's pull, the turn's sideways throw, the
  braking before the rotors / claws) may use `FEED_STRENGTH_SHARE` of the arm's strength on it at its speed
  (`_strengthAt`): what the formula gives at a speed difference of that speed plus maxVelocity plus the feed, no more
  than `maxThrust` and the arm's power limit allow at that speed (see 6), weakened as a worn or overheated arm is,
  less what holding it against the ship's motion takes. `FEED_STRENGTH_SHARE` is below 1 as the arm's pull falls short
  of the formula when the ship's energy runs short.
- **Overloaded:** while not feeding, the pull back towards the arm base gets the arm's strength first: the game lets go
  of a target more than two arm lengths (45 m) from the arm base (`DockingArm.gd` `_physics_process`). While feeding,
  the push across the path does, so the chunk slows down on its path instead of drifting off it near the rotors.
- **Left out on purpose:** the ship's turning acceleration, and the way the ship turns when the arm pushes it back at the
  target. The ship's own control holds its heading against the arm, so a measured turning acceleration is mostly that
  tug of war, and allowing for it pushed targets the wrong way in the harness. The turning speed is read as it is.
- **Why measured without its own push:** counting its own push as the ship's acceleration, the mod would push harder
  for every push it gave. 1.3.0 did that, and flung chunks away in the game: on the Vulture the ship's nose gives way
  more easily, sideways at the dock slot, than a chunk does.
- **Speed measured against the hull:** the game measures the target's speed against its dock slot, which moves much
  faster than the ship's nose when the ship turns. The mod measures it against the hull at the target's position.

### 4. Closer while the ship turns or brakes
- **What:** a target lighter than `CLOSER_MASS_LIMIT` (every mineral chunk, lifepod, AI core, drone and frozen body; no
  ship) is held closer to the ship than the dock slot while the ship turns or accelerates backwards: on the way from
  the dock slot to the middle of the opening a chunk's radius past the red line, in proportion to the turning speed
  and to the backward acceleration, all the way in at `CLOSER_FULL_SHARE` of the arm's limits (the turn it can hold the
  target through at the dock slot, the acceleration it can make up for). Once the ship stops, it goes back out over
  `CLOSER_RELEASE_TIME`. A heavier target stays at the dock slot.
- **Why:** held closer, a turn pulls the target outwards less (its turning speed squared times its distance from the
  ship's centre) and its changes swing it less, so the arm keeps it through faster turns; and it has more of the arm's
  reach to spare, two arm lengths from the arm base, before the game lets go of it. Backward acceleration leaves the
  target out in front of the ship, the way the turn pulls it, so the two add up. The point moves in before the arm is
  at its limit, since moving in while the ship turns takes a sideways push; it goes back out slowly, so a ship turning
  back and forth doesn't send the target out and in at every change. A ship brought closer would hit the ship holding
  it, hence the mass limit; accelerating forwards pushes the target towards the ship, where it needs room ahead of the
  intake, so that doesn't bring it in.

### 5. The ship's turn while the arm holds a target
- **What:** from the moment the arm locks on a target the mod covers (`locked`, from the physics frame the game locks
  on: see The lock), feeding or not, the player's ship turns no faster than the lower of two limits:
  - the turn the arm can hold the target through: the turning speed whose pull outwards on the target (that speed
    squared times the target's distance from the ship's centre) takes `TURN_SHARE` of the arm's strength at rest
    relative to the hull (see 3), less for a worn or overheated arm, whose pull is weaker (see 6);
  - `LOCK_TURN_SHARE` of the fastest turn, either way, that keeps the game's lock on the target (below).

  With two arms holding, the lowest limit counts. The ship's flight computer applies it (`ships/ship-ctrl.gd`
  `autopilotControl`) to:
  - the turn to a heading, such as the one mouse steering sets, which the game caps at the Tuning's Autopilot angular
    velocity limit (`getMaxRotationVelocity`, `TUNE_MAX_ROTATION`): the lower of the two caps counts;
  - the fly-by-wire turn keys (`fbwRotationVelocity`, which `manualControl` sets to a full turn a second, added to the
    turn to a heading with no cap of the game's);
  - the turn rate the EIAA-1337 Autopilot asks for (`autopilotDesiredAngularVelocity`, which `aiControl` sets and which
    replaces the turn to a heading).

  Not capped: the turn keys without fly-by-wire, which fire the thrusters directly (`manualControl`); a knock; other
  ships; cutscenes, where the game flies the ship. A light target held closer while the ship turns (see 4) is nearer the
  ship's centre, so the limit rises as it comes in.
- **The lock:** the game lets go of a target more than `maxDist` from the dock slot, or that moves relative to the dock
  slot faster than `maxVelocity` plus (`maxVelocityConsidered` − `maxVelocity`) for each (`conDist` − `maxDist`) it is
  nearer than `maxDist` to it (see For modders), and a turn swings the dock slot, about 44 m ahead of the Vulture's
  centre, faster than anything else on the ship. A turning speed w moves the dock slot past the target at w times its
  distance from where the turn is reckoned from: before the arm reaches the target (`nodeArm.hasGrab()`), the ship's
  centre, as nothing pulls the target and it keeps its own velocity; after, the target itself, as the mod moves it with
  the hull under it. The mod works out the turning speed each way at which the target's speed relative to the dock slot
  reaches what the game allows, and takes the slower. Just after the arm reaches the target, while it still moves fast
  relative to the hull, that keeps the turn slow; once it moves with the hull, the turn the arm can hold it through is
  the lower limit.

  The speed alone doesn't keep the lock: a turn that swings the dock slot away from a target the arm doesn't pull yet
  leaves the target behind, more than `maxDist` from it. So the turn also keeps the target moving away from the dock
  slot no faster than `RESPONSE_RATE` / 4 times how far it still is from `maxDist`, the way a held target slows down
  near where it is held (see 2): it nears that distance but doesn't reach it. That counts with the target keeping its
  own velocity through the turn, as before the arm reaches it, since once the arm pulls it, the pull takes a while to
  bring it up to the hull's speed. It holds before the arm reaches the target, and after, while the target is farther
  from the dock slot than the opening: nearer, a target moving away from the dock slot is the mod's own feed, and the
  opening is well within the lock. The cap is the same both ways, and where no turn keeps the target that slow, the
  ship doesn't turn: right after the arm locks on a target near `maxDist`, the ship barely turns until the arm has
  pulled it in a little.

  The limit starts in the physics frame the game locks on: the mod runs the game's test for the lock itself
  (`_locksOn`), as the game's `_physics_process`, which sets `locked`, runs right after the mod's. Waiting for `locked`
  started the limit a frame later, and a frame of a full-speed turn could carry a target locked on near `maxDist` out of
  the lock.
- **Why:** to grab a chunk and turn at once to line up on the next, without feeding (feeding while turning lets chunks
  escape the hold). Without a limit the ship turns as fast as its Tuning allows, which can be faster than the arm can
  hold the target, and the arm lets go of it. What loses a target is mostly the end of a turn: the flight computer stops
  the ship in a fraction of a second, far faster than the arm can slow the target, which slides on sideways, about
  `TURN_SHARE` times half its distance from the ship's centre, before the arm brings it back. The limit starts at the
  lock, not once the arm reaches the target (when the mod's pull starts, as the game's does): a turn started at the
  lock, at full speed while the arm still reached out, swung the dock slot away so fast that the game let go of the
  target, and then nothing limited the turn, so the target ended up out of reach.
- **The value:** tuned in the real game, on a Vulture Prospector with its arm at its lowest power limit and physics at
  165 and 60 steps a second: chunks grabbed while closing at 5 to 15 m/s, then turns of 45°, 90° and 180° with the
  mouse, and with the fly-by-wire key, started the moment the arm grabbed them. `TURN_SHARE` is the highest share that
  lost no chunk of beryllium, vanadium, tungsten, platinum or palladium (up to about 4.5 t); higher shares lost some.
  Iron chunks, about 7 t, can still be lost: the arm's power limit holds them weaker than the formula assumes. Held
  derelicts (the K37 TNTRL, the Vulture Prospector, the Cothon-212 and the EIME) were never lost; with one of them held,
  the ship's thrusters turn it more slowly than any limit would. `LOCK_TURN_SHARE` is below 1 because the flight
  computer runs over a limit at the start of a turn, by about 5 to 10°/s. It was tuned in the real game too, on a
  Vulture Prospector at both physics rates, with chunks of every mineral locked on from four places and turns of 90°
  either way with the mouse, started the moment the arm locked on: it is the share that lost the fewest chunks at both
  rates together, about a third of what the limit lost when it started only once the arm reached the target, before
  the distance counted. With the distance, none of those chunks was lost at either rate.

### 6. Cost of the mod's pull
- **What:** the mod's pull costs what the game's own pull costs, with the game's own formula: energy, capped by the arm's
  power limit; wear, which grows with the square of the power used (added on the game's random 1% of frames, scaled
  to the same average); and the weakening of a worn or overheated arm. An arm that holds nothing is not worn, as in
  the game.
- **Why:** the game wears the arm only through its own pull, which the mod switches off while it pulls a target.
  Without this, the mod's pull would be free and always at full strength.
- **Feeding:** to bring chunks in sooner, the mod pulls as hard as the arm can hold the chunk on its path (see 1 and 3),
  and the wear grows with the square of the power, so feeding wears the arm more per chunk than a gentler pull would.

### 7. Ships it does not cover
- **What:** a ship without a grinder or excavator (with their two rotors / claws) is left to the game: the arm's
  `maxThrust` is restored and nothing is added. The rotors / claws are looked up on every physics frame and nothing is
  remembered about a ship, so switching ships takes effect at once.
- **Why:** such ships have no rotors or claws to protect and no opening to measure. The OCP-209, for example, takes
  targets in through an opening in its side, not through a grinder or claws.

## For modders
- Script extension of `res://ships/modules/DockingArm.gd` (`Code.gd`), and of `res://ships/ship-ctrl.gd`, every ship's
  script (`Ship.gd`, for the cap on the ship's turn), installed in that order (`installScriptExtension` in
  `ModMain.gd`). The tag `group = DockingArm` in `Mod.manifest` names the first.
- `Code.gd` overrides `_ready` (reads the chunk radius, and adds the arm to its ship's `_apbArms`) and
  `_physics_process`. Neither calls the parent's: Godot runs them at every level of the script chain, the base first
  for `_ready`, and the child first for `_physics_process`, which switches the base pull off (`maxThrust = 0`) while
  the mod pulls the target, and works out the ship's turn limit (`_turnLimit`).
- `Ship.gd` overrides `getMaxRotationVelocity` (the cap on the turn to a heading), `autopilotControl` (which caps
  `fbwRotationVelocity` before the game's) and `aiControl` (which caps `autopilotDesiredAngularVelocity` after the
  game's), each calling the parent's; members `_apbArms` (the ship's arms, each of which adds itself) and `_apbTurnCap`
  (the lowest `_turnLimit` of those arms, on the player's ship outside cutscenes; `INF` otherwise). Other mods may
  extend `ship-ctrl.gd` for other functions: keep your member names different.
- Functions: `_readChunkRadius`; `_entry` (the measurements: the tip, half the opening, the red line and the front of
  the rotors / claws; null where the mod does not apply); `_clawsOf` (an excavator's claws, found once per excavator,
  since `find_node` searches the whole excavator and `_entry` runs every physics frame); `_frontPoint`; `_outside`
  (where the target must go; null where the mod does not apply); `_pathAt` (the path while feeding: in the opening, the
  straight zone and the turned aim); `_inwardSpeed` (the feed's speed); `_strengthAt` (the arm's strength on a fed
  target at a speed, as an acceleration relative to the hull); `_hitsHull` (the sweep test against the ship's collision
  shapes); `_pullTo` (the force the target needs, given through the game's formula); `_roomFor` (the speed a bend and a
  turn leave room for); `_shorten` (the overload priority); `_hitSpeed` (the fastest the target may move relative to
  the hull where it can hit it, with the braking given, and less the pull's lag behind it while feeding);
  `_hitSpeedBare` (the speed of a hit with `HIT_ENERGY_SHARE` of an impact's energy); `_parkVelocity`
  (the speed towards a place it is held at); `_forceFor` (the force for an acceleration relative to the hull, the ship's
  give included); `_updateCloser` (how far in a light target is held); `_strength` (the arm's strength on a target at
  rest relative to the hull, as an acceleration relative to it); `_updateTurnLimit` (the turn the arm can hold its
  target through); `_lockTurnLimit` (the turn that keeps the game's lock on it, by its speed relative to the dock slot
  and its distance from it, before and after the arm reaches it); `_locksOn` (whether the game locks on the target in
  this physics frame);
  `_measureShip` (the ship's acceleration without the mod's own push); `_cost` (the game's energy, power limit, wear
  and weakening for an impulse); `_shipVelocityAt` (the velocity of the ship's hull at a point) and `_showPower` (the
  arm's `power`, which its OMS entry shows: the game's `_physics_process`, which runs right after the mod's, sets it
  from what its own pull drew, nothing while the mod pulls; a deferred call sets it afterwards from what the mod's pull
  drew, as the game's formula would).
- Members: `_active`, `_radius`, `_clearance`, `_sweep`, `_body`, `_maxThrust`, `_parking` (not feeding: held at the dock
  slot rather than moved forward first), `_feedIn` (feeding, in line with the opening), `_passThrough` (straight forward
  without slowing down), `_way` (the path while feeding), `_lastTarget`, `_shipSeen`, `_lastShipVelocity`,
  `_lastImpulse`, `_shipAccel`, `_closer`, `_parkAt` (the place a target is held at), `_claws` (each excavator's claws,
  by its instance id), `_drawn` (the energy the mod's pull drew this physics frame), `_turnLimit` (the fastest turn
  the ship may make, in rad/s; `INF` while the arm isn't locked on a target the mod covers) and `_toFront` (how far
  ahead of the front of the rotors / claws the target is). If you stack another mod on `DockingArm.gd`, keep your
  member names different.
- The mod reads the arm's `feed` (the excavator command), `feedVelocity`, `areaDockSlot` (its dock slot), `maxVelocity`,
  `easeDistance`, `thrust`, `targetMassThrust`, `fullThrust`, `maxVelocityConsidered`, `maxDist`, `conDist`, `locked`,
  `engagement` (how far out the arm is, 1 when fully out), `nodeArm.hasGrab()` (the arm has reached its target),
  `powerDraw`, `stallDrawVelocityEquivalent` and `getPowerLimit()` (its power limit),
  `damageModel`, `wearCache` and `overheatCache`, the target's `mass` and `linear_velocity`, and the ship's `mass`,
  `linear_velocity`, `angular_velocity`, `cutscene` and `isPlayerControlled()`.
- Everything is taken from the game: the ship's `grinder1node` / `grinder2node` (grinder) or `Claw Left` / `Claw Right`
  (excavator) found through `ship.hasSystem`, their collision shapes, the ship's own collision shapes (its hull), and
  the arm's own values. No list of ship models is needed.
- The mod only applies where `systemName == "SYSTEM_SALVAGE_ARM"` and the arm has a `ship`.
- Constants at the top of `ArmAltPullBehavior/Code.gd` inside the zip: `ENTRY_SYSTEMS`,
  `CHUNK_RADIUS_CLEARENCE_FACTOR`, `CHUNK_SCENE`, `CHUNK_RADIUS_FALLBACK`, `RESPONSE_RATE`, `ACCEL_SMOOTHING`,
  `BRAKE_SHARE`, `CLOSER_MASS_LIMIT`, `CLOSER_FULL_SHARE`, `CLOSER_RELEASE_TIME`, `TURN_FACTOR`,
  `JOIN_DISTANCE_FACTOR`, `TURN_SHARE`, `LOCK_TURN_SHARE`, `FEED_STRENGTH_SHARE`, `HIT_ENERGY_SHARE`;
  `IMPACT_ENERGY_DIVISOR` and
  `IMPACT_ENERGY_LIMIT` are the game's own values (`ships/ship-ctrl.gd` `_integrate_forces`), which it keeps in no
  variable the mod could read. The game shows 10 units as 1 m.
- The game unlocks the arm (`locked`, so neither its pull nor the mod's acts) while a target is more than `maxDist`
  (35 m on the AR-1500) from the dock slot, nearer to that the faster it moves relative to it, or more than two arm
  lengths from the arm base (`DockingArm.gd` `_physics_process`; see GAME.md [Arm](../_docs/GAME.md#arm) in the
  repository). How the game counts a hit on the hull, and when a body becomes cargo: GAME.md [Cargo
  hold](../_docs/GAME.md#cargo-hold).
- Tested outside the game, in a headless Godot 3.6 with the game's scripts (`DockingArm.gd`, `Tool.gd` ...) and stub
  scenes, including a simulated Eagle-Prospector-VP with the arm's real placement and values, the real rotor positions
  and hull (and the turning inertia Godot works out from it), a 109 t and a 330 t ship, 2.8 t, 3 t, 5 t and 7 t chunks,
  feeding and not feeding, with the ship still, cruising at 10 to 40 m/s, turning, accelerating and braking: a fed
  chunk first touches the rotors on their inner side in every case within the arm's strength, and a held one stays
  near where it is held and comes back to the dock slot. Fed chunks reach the rotors within set times from every start,
  so a slow-down fails. With the grinder open, the opening stays tip to tip, and a fed chunk moves relative to the hull
  slower than an impact from the front of the rotors until it would count as cargo. Behind open claws, in a hold barely
  wider than a chunk, a fed chunk goes in, and one off the middle in the opening heads in towards the middle, never
  forward. The turn limit is checked there on that rig, before the arm reaches its target against the game's lock rule,
  with turns started at the lock, and the cap on ships of the game's `ship-ctrl.gd`. `TURN_SHARE`, `LOCK_TURN_SHARE`
  and `HIT_ENERGY_SHARE` were tuned in the real game, on a Vulture Prospector, with the mod (see 1 and 5);
  `FEED_STRENGTH_SHARE` in the test harness, against 0.5 and 1.0. With them, feeding was checked in the real game on
  every ship with a grinder or an excavator that can mount the arm (it needs a high-stress hardpoint): the
  *Vulture Prospector*, the *K37 TNTRL*, *Runasimi KR37 TNTRL*, *KTA24 TNTRL* and *KX37 TNTRL*, and the
  *Eon Interstellar Model E*. No chunk hit the hull hard enough to count as an impact, and none was lost.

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
