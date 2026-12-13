# ArmAltPullBehavior - Changes

## 1.9.0
- Feeding is faster, still without impacts. Measured in the real game, from the grab until the chunk is cargo: with the
  ship still, about a sixth sooner on the *Vulture Prospector* and the *Eon Interstellar Model E*, and over 40 % sooner
  on the *K37 TNTRL* and its variants; with a 90° turn right after the grab, about twice as fast on all of them, or
  more.
- The opening is measured from tip to tip again, no longer cut to what the hold lets a chunk into: the cut narrowed
  every path, so chunks from the side came round further and more slowly. A chunk that comes in off the middle touches
  the hold's walls on its way in, no faster than a hit may be.
- In the opening (between the rotors / claws, behind their front), a fed chunk heads in towards the middle of the hold,
  and is never pulled forward there: one that came in at an angle went back out of the opening and round again.
- While feeding, the bend's pull, the turn's sideways throw and the braking before the rotors / claws use
  `FEED_STRENGTH_SHARE` of the arm's strength on the chunk at its speed, within `maxThrust` and the power limit,
  instead of `BRAKE_SHARE` of its strength at rest, without the feed, which is less than half of it: chunks crawled
  round bends and nearly stopped while the ship turned. The arm wears more per chunk, as it pulls harder: about twice as
  much as with 1.8.4.
- The braking before the rotors / claws allows for the pull's lag behind the speed the mod wants, so a fed chunk
  reaches their front at the speed of a hit that damages nothing, not faster.
- `HIT_ENERGY_SHARE` keeps its value, checked again in the real game with this feeding.
- `Code.gd`: new constant `FEED_STRENGTH_SHARE`, functions `_strengthAt` and `_hitSpeedBare`; `_hitSpeed` takes the
  braking to use and whether to allow for the lag; `_mouthHalf` removed, and `_entry` returns four elements again.
- The README says so: the pictures' caption, the Warning, sections 1, 3 and 6, and For modders; the feeding picture
  shows the opening from tip to tip and the paths turning in towards the middle of the hold.

## 1.8.4
- README: For modders says where the shares were tuned (the real game, on a Vulture Prospector), without how the game
  was run for it.

## 1.8.3
- README: its links to the repository's docs point to `_docs\`, where the docs moved.

## 1.8.2
- A fed chunk goes into the excavator of the *K37 TNTRL*, the *Antonoff-Titan K225* and the *Cothon-212*, and of their
  variants, again: since 1.8.0 the arm held it a chunk's radius past the red line, as behind a closed beak, with the
  beak open. The hold behind their claws is barely wider than a chunk, so the opening, cut to what the hold lets a chunk
  into, is less than a chunk's radius; but that cut gives how far from the middle a chunk's centre may pass, not how
  wide the opening is. The beak now counts as closed only when the gap from tip to tip, before the cut, is narrower
  than a chunk.
- `Code.gd`: `_entry` returns a fifth element, half the gap from tip to tip before the cut to the hold, which `_outside`
  uses to tell a closed beak.
- The README says so: section 1 and For modders.

## 1.8.1
- Turning away at once from a target locked on far from the dock slot no longer makes the arm let go of it: the turn
  limit from the lock also keeps the target from drifting more than `maxDist` from the dock slot, where the game lets
  go. The target moves away from the dock slot no faster than `RESPONSE_RATE` / 4 times how far it is from `maxDist`,
  before the arm reaches it and after, while it is farther from the dock slot than the opening. Right after locking on
  a target near that distance, the ship barely turns, either way, until the arm has pulled it in a little.
- The turn limit starts in the physics frame the game locks on, not one frame later, when a full-speed turn could
  already have carried a target locked on at the edge out of the lock.
- `Code.gd`: `_lockTurnLimit` takes the opening's distance from the dock slot as a second argument; new function
  `_locksOn`; the mod reads the arm's `engagement`.
- The README says so: section 5 and For modders.

## 1.8.0
- Wherever a target can reach the hull, the mod never moves it relative to the hull faster than a hit the game would
  count as an impact, which damages the ship's systems near the hit: a heavy chunk fed into the Vulture Prospector no
  longer damages its front thrusters by hitting the inside of the hold before it counts as cargo. From the front of the
  rotors / claws on, a hit at the target's speed has `HIT_ENERGY_SHARE` of the energy the game counts as an impact, the
  lighter of the target and the ship counting; ahead of that, the target slows down to that speed by the front of the
  rotors / claws. It holds while feeding, for the pull straight forward beside the hull, and for the hold at the dock
  slot. `HIT_ENERGY_SHARE` was tuned in the real game, on the Vulture Prospector.
- The opening is never wider than the hold behind the rotors / claws lets a chunk into without touching the hull:
  feeding opens the Vulture Prospector's grinder wider than its hold.
- The ship's turn is limited from the moment the arm locks on a target, not only once the arm reaches it, and also to
  what keeps the game's lock on the target: the game lets go of a target that moves too fast relative to the dock slot
  for how near it is, and a turn swings the dock slot, far ahead of the ship's centre. A turn started right at the lock
  no longer makes the arm let go, unless the ship turns away from a target locked on far from the dock slot.
  `LOCK_TURN_SHARE` was tuned in the real game, on the Vulture Prospector.
- `Code.gd`: new constants `IMPACT_ENERGY_DIVISOR` and `IMPACT_ENERGY_LIMIT` (the game's values), `HIT_ENERGY_SHARE` and
  `LOCK_TURN_SHARE`, member `_toFront`, functions `_mouthHalf`, `_hitSpeed` and `_lockTurnLimit`.
- The README says so: the summary, the pictures' caption, the Warning, sections 1 and 5, and For modders; the feeding
  picture shows the grinder open, the front of the hold with the front thrusters, and the slower speed near the hull.

## 1.7.2
- README: the picture's caption is plain text, and the section of the repository's docs it points to is a link,
  instead of italics, which in those docs now mark only text the game shows.

## 1.7.1
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.7.0
- While the arm holds a target, the player's ship turns no faster than the arm can hold the target through, so a turn
  started right after a grab doesn't make the arm let go: the flight computer caps the turn at the speed whose pull
  outwards on the target (its turning speed squared times its distance from the ship's centre) takes `TURN_SHARE` of
  the arm's strength, less for a worn or overheated arm, the lowest of the ship's arms counting. The turn to a heading
  (mouse steering), the fly-by-wire turn keys and the turn rate the EIAA-1337 Autopilot asks for are capped; the turn
  keys without fly-by-wire, knocks, other ships and cutscenes aren't. `TURN_SHARE` was tuned in the real game, on the
  Vulture Prospector.
- New file `Ship.gd`, a script extension of `ships/ship-ctrl.gd` (every ship), installed after `Code.gd`: overrides
  `getMaxRotationVelocity`, `autopilotControl` and `aiControl`, each calling the parent's; new members `_apbArms` and
  `_apbTurnCap`.
- `Code.gd`: new constant `TURN_SHARE`, member `_turnLimit` and functions `_strength` (which `_updateCloser` now uses
  too) and `_updateTurnLimit`; each arm adds itself to its ship's `_apbArms` in `_ready`.
- The README says so: the summary, the *Warning*, a new section 5 (the ship's turn), *For modders*.

## 1.6.3
- The README no longer names other mods: where the mod meets another one, it says what it does there in general
  terms.

## 1.6.2
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.6.1
- The arm's entry in the OMS's Mechanic tab shows the power the mod's pull draws, as the game's formula would, instead
  of nothing while the mod pulls (`_showPower`, `_drawn`).
- An excavator's claws are found once per excavator instead of on every physics frame (`_clawsOf`, `_claws`).
- The description in `Mod.manifest` only says what the mod does; the details are in the README.
- The README says Godot, not the mod loader, runs `_ready` and `_physics_process` at every level of the script chain.

## 1.6.0
- While feeding, a target no longer stops at the opening: it follows a path into the grinder or excavator. Only the
  outer half of each rotor / claw is kept clear, so a target coming in at an angle aims past the near one's outer side,
  towards the opposite one. From in front it comes straight in; from the side or from behind the red line it curves
  round (`TURN_FACTOR`) to where the steepest straight way in crosses the red line (`JOIN_DISTANCE_FACTOR`), then comes
  straight in. Faster everywhere in the harness, from every start, ship still or moving.
- While not feeding, the mod holds the target at the dock slot itself instead of leaving it to the game's pull,
  straight forward first beside the hull as before.
- Feeding and holding allow for the ship's motion: its acceleration (measured, leaving out the mod's own push), the
  pull outwards of a turn and the sideways throw a turn gives a moving target, up to what the game's formula can give.
  Beyond that the target falls behind until the ship's motion eases. New constants `RESPONSE_RATE`, `ACCEL_SMOOTHING`
  and `BRAKE_SHARE`.
- While the ship turns or accelerates backwards, a target lighter than `CLOSER_MASS_LIMIT` (every chunk, lifepod, AI
  core, drone and frozen body; no ship) is held closer, up to the middle of the opening a chunk's radius past the red
  line, in proportion (`CLOSER_FULL_SHARE`), and goes back out over `CLOSER_RELEASE_TIME`. Heavier targets stay at the
  dock slot, so a held ship is never brought into the ship holding it.
- Overloaded, the arm pulls the target back towards the arm base first while not feeding (the game lets go at two arm
  lengths from it), and keeps it on its path first while feeding.
- `APPROACH_EASE_DISTANCE` is gone. `_gamePull` is replaced by `_parking`; new members `_way`, `_body`, `_parkAt`,
  `_closer`, `_shipSeen`, `_lastShipVelocity`, `_lastImpulse` and `_shipAccel`, and new functions `_pathAt`,
  `_inwardSpeed`, `_roomFor`, `_shorten`, `_parkVelocity`, `_forceFor`, `_measureShip` and `_updateCloser`. `_entry`
  also returns how far ahead of the tip the front of the rotors / claws is; `_hitsHull` takes the circle to sweep.
- The README is rewritten, with new pictures.

## 1.5.4
- The description in `Mod.manifest` is worded for players, as the root README's summary.

## 1.5.3
- The README's *Disclaimer* no longer names the author.

## 1.5.2
- The README's two images moved out of the mod into the repository's users' wiki
  (`_wiki/images/ArmAltPullBehavior-feeding.png` and `-not-feeding.png`, were `PullBehavior-feeding.png` and
  `PullBehavior-not-feeding.png`), which the README now links: the zip no longer carries them.
- The README has a new *Disclaimer*: the game belongs to Kodera Software, the author has no tie to it or to the
  company, and the mod is provided as is, for free, without warranty.

## 1.5.1
- The script extension is now `ArmAltPullBehavior/Code.gd` (was `DockingArmPullBehavior.gd`): edit the constants
  there. No change in behaviour.
- Adds this CHANGES.md.
- The README no longer states the version (it is in `Mod.manifest` and here), and its Install step says to remove
  any other version of the mod from the `mods` folder.
- The README starts with a *Warning*: what the mod changes compared to vanilla, and to check a bug without the mod
  before reporting it to the game's developers.
- The mod's id is now `AGlezB.ArmAltPullBehavior`, and its author is capitalized the same way (both were lowercase).

## 1.5.0
- While feeding, a target in the corridor is no longer handed back to the game: the mod pulls it straight in along
  the corridor's middle line at the feed's speed (`feedVelocity`), or faster where the game's pull would be faster,
  measuring its speed against the hull. This removes 1.4.0's limit, a heavy chunk touching a rotor while feeding
  and turning.
- Moving a target forward to clear the hull goes at the arm's full speed (`maxVelocity`), without braking at the
  point where it turns towards the opening.
- The approach to the opening starts slowing down at the new constant `APPROACH_EASE_DISTANCE` instead of the game's
  `easeDistance`. The force never exceeds what the game's formula gives.
- So while feeding, chunks come in faster. 1.4.0 worked in the game but was slow there: in the test harness, 4.4–4.8 s
  against 5.9–6.3 s with 1.4.0.
- The README names the constants without quoting their values.

## 1.4.0
- Fix: the push that made up for the ship's acceleration is gone. Each push also turned the ship a little, which
  made the next push bigger, until the chunk was flung away and let go, as 1.3.0 did in the game.
- The mod's pull measures the target's speed against the ship's hull at the target's position, not against the dock
  slot, which swings while the ship turns.
- The diagnostic `APB` log lines of 1.3.1 are gone.
- The README drops its "Ship acceleration" section and adds a known limit: while feeding and turning, a heavy chunk
  that the game takes in along the corridor can touch a rotor.

## 1.3.1
- Diagnostic build: behaves exactly like 1.3.0, and writes `APB` lines to the game's log while the arm holds a
  target (six a second, plus one at each grab and release).

## 1.3.0
- Fix for 1.2.0, which in the game pulled chunks towards the corridor and let go of them in the wrong direction.
  Feeding and not feeding are now handled separately, as the game does: its pull always goes to the dock slot, and
  a chunk only goes in between the rotors while feeding.
- While feeding: a target in the corridor is left to the game's feed. Any other target is pulled straight to the
  middle of the opening (forward first if that path is too close to the hull), stopped there, and handed back once
  it is in the corridor and no longer moving sideways.
- While not feeding: the game's pull to the dock slot is used. The mod only moves the target forward first, behind
  the red line, when its path to the dock slot passes too close to the hull.
- The mod's pull aims a moment ahead, so the target stops at the opening instead of overshooting.
- The README's first section is rewritten, with two images (`PullBehavior-feeding.png`,
  `PullBehavior-not-feeding.png`), and says the mod reads the arm's `feed` and dock slot.

## 1.2.0
- Ahead of the red line, the game's own pull is used again; before, the mod pulled sideways towards the opening
  there.
- Behind the red line and outside the corridor, a target goes straight to the nearest point of the opening, and
  forward first only when that path would come too close to the hull. The test sweeps a circle of
  `CHUNK_RADIUS_CLEARENCE_FACTOR` chunk radii along the path against the ship's own collision shapes, so it works
  on any hull.
- No back and forth: the game keeps control until the target is a chunk radius behind the red line and outside the
  corridor.
- Closed beak: the target is no longer held in place. With no corridor, the pull is forward only.
- New image, and the README's sections on the red line, the opening, the hull test, the edge and the closed beak
  are rewritten.

## 1.1.1
- README only: the image is drawn on the Eagle-Prospector-VP, like ArmAltTargetSelection's, and the caption is
  rewritten. Same code as 1.1.0.

## 1.1.0
- The mod's own pulls cost what the game's pull costs, with the game's formula: energy (capped by the arm's power
  limit), wear, and less force from a worn or overheated arm. Both the sideways pull and the push for the ship's
  acceleration were free before. An arm holding nothing still takes no wear.
- The README has a section on the cost and its two known limits: the push and the game's pull together can go over
  the power limit in a frame, and the arm's power reading shows 0 during the sideways pull.
