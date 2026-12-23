# ΔV: Rings of Saturn mods - how the game works

How the base game works behind the terms of [GLOSSARY.md](GLOSSARY.md): formulas, figures, spawn rules and what decides
what, found in the decompiled game while making these mods. Each section is named as its term in GLOSSARY.md, which says
what the term is, its key and where it lives in the game, and holds every other game term too. Italics mark the game's
own text, and a reference to a section is a link (MODDING.md [Conventions](MODDING.md#conventions)). The random events
of the rings (when each one spawns, what it brings, how it ends) are in [EVENTS.md](EVENTS.md), the one place for them;
the sections here keep how a thing works once it is there. Like the rest of the docs, this file cites game behaviour
with the game file and function it comes from, checked in the newest decompiled game (MODDING.md [Folders outside the
repo](MODDING.md#folders-outside-the-repo)), and quotes only the base game's values, never a mod's constants (MODDING.md
[Conventions](MODDING.md#conventions)). A game update can change what it says.

## Adrenaline

Three things raise it: the *Adrenaline booster*; the smart camera (a display setting,
`Settings.cfg.display.smartCamera`; `ships/camera.gd`) when objects close in fast; and the pilot, when their
*Course anticipation* (`CREW_STATS_PILOT_ANTICIPATION`) foresees a collision (`ship-ctrl.gd` `handlePilotAdrenaline`).
How slow time gets at full adrenaline is the pilot's *Adrenal slowdown* (`CREW_STATS_PILOT_ADRENALINE`,
`CurrentGame.getAdrenalSlowdown`), set by their talent (see [Crew stats](#crew-stats)).

## Antonoff Ore Purifier

It strips each chunk's water into remass (`remassEfficiency`), extracts no ore (`mineralEfficiency` 0) and never
removes a chunk (`removeChunks` false): chunks taken in stay in the hold. Its walls line the hold (the scene's root
polygon, part of the ship's collision).

## Arm

Values are the AR-1500's (`ships/modules/SalvageArm.tscn` over `DockingArm.tscn` and `DockingArm.gd`'s defaults); all
of it is `DockingArm.gd`, `_physics_process` but where named.

- Which ships carry it: only a high-stress hardpoint takes it (see [Hardpoint](#hardpoint)): `slot` `main`, or the
  *OCP-209*'s `mainLeft` and `mainRight`. Of the ships with a grinder or an excavator (see
  [Cargo hold](#cargo-hold)), the *Vulture Prospector*, the *K37 TNTRL*, *Runasimi KR37 TNTRL*, *KTA24 TNTRL* and
  *KX37 TNTRL* (`RA-TRTL.tscn` and the scenes over it), and the *Eon Interstellar Model E* (whose beak is its own,
  `ships/modules/Beak.gd`, with two claws) have one. The *K44 MHFTR Prototype* (`RA-TRTL-K44.tscn`) removes the one it
  gets from `RA-TRTL.tscn` (`remove = true` on its `WeaponSlot`), and the other Eagle Prospectors, the K225s and the
  Cothons have none.
- Which target: the arm's `queue` holds the bodies in its area (`areaDockArea`) in the order they came in (`addToQueue`,
  on the area's `body_entered`: rigid bodies beside the ship in its parent, not the ship itself, of at most `massLimit`,
  1500 t), and drops one that leaves the area. With no target, or one no longer valid, the arm takes the first valid
  body in that order (`switchTarget`), and keeps it while it stays valid (`isValidTarget`: still in the area, not in a
  cargo hold, not moving more than `maxVelocityConsidered` relative to the arm unless it is the target already, a target
  the ship allows, `isValidSystemTarget`: nothing else of the ship holds it on its target bus, such as the maintenance
  drones a ship they repair, see [Nanodrones](#nanodrones); and, as `pickupOnlyMineralTargets` is on, let through by
  the arm's row of the *Geologist* tab, `isValidMineralTarget`). Nothing ranks the targets by kind or place: a
  derelict, never taken in, gets to the front as the bodies ahead of it are taken in or leave the area, and is then the
  arm's next target.
  - The area (`DockArea`) sees a body only when the body's collision layer has bit 0, 6, 9 or 12 set: its
    `collision_mask` is 4673 (`SalvageArm.tscn`) and its own `collision_layer` 0, so the body's mask plays no part.
    Every ship a player can fly has its hull on bit 9 (`collision_layer` 530, the *ND-LIS Kitsune*'s 4626); the
    MAD-CERF's is on none of them (1042: bits 1, 4 and 10), so the arm never sees one (see [MAD-CERF](#mad-cerf)).

- The pull: the arm wants its target moving, relative to the dock slot (`areaDockSlot`, 33.75 m ahead of the arm base),
  towards the dock slot at `maxVelocity` (20 m/s), slowing down over the last `easeDistance` (10 m), plus, while the
  player feeds, `feed` times `feedVelocity` (28 m/s straight back along the direction the arm faces). The force is
  `max(thrust, mass × targetMassThrust)` (100 and 80) times the difference between that velocity and the target's, over
  `easeDistance`, at most `maxThrust`: about 0.8 per second of speed difference for any target over 1.25 t, a weak
  pull that acts only once the target lags, and overshoots the dock slot by several metres. Above `maxVelocity` of
  relative speed the force grows towards `fullThrust` (1000), reached at `maxVelocityConsidered` (100 m/s). Each frame's
  impulse is blended with the last (`response`, 0.8), costs energy (`powerDraw`, capped by the *Tuning* power limit) and
  wears the arm. The speeds are measured against the dock slot's own velocity, which a turning ship swings far faster
  than its nose.
- When it holds on: the arm is `locked`, and pulls, only while `dv` is 0. A target more than `maxDist` (35 m) from the
  dock slot makes it more than 0, sooner the faster the target moves relative to the dock slot (that speed's excess
  over `maxVelocity` adds to the distance's share of `conDist` − `maxDist`, 25 m), and so does one more than two arm
  lengths (45 m) from the arm base (`reachDv`), or an arm not fully out (`engagement` below 1: it rises at
  `engagementPerSecond` while the arm is switched on, and falls while it is off, dropping the target at 0; the dock
  slot moves out with it from `restDockSlot`). Then the arm lets go, and takes hold again once the target is back
  within both; a ship target's lock and release also play the lock sounds and set its AI. `hardLock` (off on the
  AR-1500) would pin a target within `distanceToHardLock` of the dock slot to it.
- Turning at the lock: the pull waits until the arm's sections have reached the target (`nodeArm.hasGrab()`; until
  then the force is 0), a fraction of a second after the lock. Meanwhile nothing pulls the target, and a turn swings
  the dock slot past it (on a *Vulture Prospector*, the dock slot is about 44 m ahead of the ship's centre): turning
  fast right at the lock, the target moves too fast relative to the dock slot, or ends up more than `maxDist` from it,
  and the arm lets go of it.

## Astrogation

- The trip: the ship first speeds up to the tab's travel velocity (`HUD_VELOCITY`), flown by the autopilot or by the
  player (*Use autopilot*, `HUD_ASTROGATION_AUTOPILOT_MATCH`, below). Then it jumps to the
  destination, in-game time advances by the distance divided by that velocity, and the autopilot brakes the ship
  (`ship-ctrl.gd` `fastTravelTo`). A faster trip takes less time and more remass, for speeding up and braking. A
  destination too close can't be picked (`HINT_POI_TOO_CLOSE`). Enceladus (`DESTINATION_ENCELADUS`) is always
  listed: picking it leaves the ring, through the exit cutscene and the transit back.
- *Use autopilot*, read at *PLOT A COURSE* (the ship's `astrogationVelocityMatch`, `Game.gd` `initiateFastTravel`): on,
  it switches the autopilot on with the travel velocity towards the destination as the velocity to fly (and the AI's,
  `aiImperativeDirection`) and the heading towards it, nose first; off, the autopilot is left as it is, and the player
  flies the ship up to that velocity, any way round. The trip moves on while the ship's velocity is within a dead zone of
  it, and falls back while it isn't (`ship-ctrl.gd` `handleTrajectoryProgress`, `getTrajectoryVelocityDeadzone`); the
  trip to Enceladus is a hot burn, from a standstill, and moves on only while the nose points out of the ring, at most
  at 30 × cos(angle off) − 29 of its rate, so not at all from about 15° off. The switch isn't saved: it is on in every
  new ship (`ship-ctrl.gd`), so at the start of every dive, and the tab takes it in its `_ready`.
- The tab picks a destination (`hud/AstrogatorPanel.gd` `_destinationPicked`) on a click or a key in the list, when it
  shows and when the list refreshes (`fillDestinations`: the one picked before again, or Enceladus, listed first, when
  that one is gone); the velocity slider runs it again while another destination is picked, only to check its distance.
  AstrogationConditionalAutopilot sets *Use autopilot* at every pick but the slider's: on for Enceladus, off for any
  other.
- The jump moves the world, not the ship (`ship-ctrl.gd` `teleportTo`): the global offset changes, and every other
  body in the scene is shifted back by the same vector, but the ship's cargo, what it holds and the small ships
  following it. The ship stays the same node: `Game.gd` `_respawn_ship` connects the ship's `teleport` signal to build
  a new one, but nothing in the game emits it. So the player's ship is built once per dive, at its start.
- Destinations: kept per save in `CurrentGame.state.astrogation`, each with a deadline (`time`). A trackable one
  stays usable until the crew's *Coordinate tracking time* (see [Crew stats](#crew-stats)) after its deadline
  (`getTimeLeftForDestination`, shown next to its name). Entering its spot again moves the deadline to that moment,
  plus the spot's own extra days (`story/Discovery.gd`, `discoverPoi`).
- Past that time a destination is lost: listed only with *Show lost destinations* (`HUD_ASTROGATION_SHOW_EXPIRED`),
  and a trip to it lands off target, by an error that grows to `expiredAstrogationPeakError` (18 km) over one more
  tracking time (`getDestinationUncertinty`). Destinations that aren't trackable (timed events) drop off the list
  at their deadline. Every in-game hour counts against them: transit, the dive itself, astrogation and the hours
  spent at the station.
- Near the ring's edges, a destination is read away from where it was found. Every read of one (`CurrentGame.gd`
  `poiVector`) moves a destination less than 10 map km deep (x below 100,000, see [Depth](#depth)) 2.5 to 5 km deeper,
  and one past 2990 map km as much shallower, by an amount its spot and the save's seed fix (`undriftPoi`). The list,
  the distance shown, the trip and the game's searches for destinations near a spot (`findEventInRadiusMatching`,
  `getEventInRadius`) all use the moved position; but a search measures from a spot that isn't moved, and its cache
  files each destination under the moved one. So there, a discovery meant to replace the destination of another within
  2 km (`story/Discovery.gd` `override`, `overrideRadius`) never finds it, and both stay listed: a
  [`Humongus`](EVENTS.md#humongus) 5.8 map km deep kept its *Moonlet* beside its *Uranium Caves*, their spots 2.8 m
  apart, the *Moonlet* read 4.4 km deeper and the *Uranium Caves* 3.1 km.

## ATLAS

- Spawn: a random event of the rings, [`AtlasRandom`](EVENTS.md#atlasrandom).
- The audit (`comms/conversation/AtlasConversation.tscn`): curious about the player's ship, it comes to talk once,
  asking for an AT audit (Artificial Threat, `DIALOG_ATLAS_WHATS_AT_SCAN_EXPLAIN`). Granting access ends it with a
  scan and one of three random closing lines, none of which has an effect ("Autopilot shackles upgraded",
  `DIALOG_ATLAS_SHACKLES_ADJUSTED`, changes nothing). Refusing, or not answering within the line's `timeout`
  (30 s), brings a threat (`DIALOG_ATLAS_AUTHORIZED_FORCE`). Refusing again, or not answering, makes it hostile
  (`DIALOG_ATLAS_PREPARE_FOR_AUDIT`, `changeHostility`): it closes in and fires its *MWG*s (`ship-ctrl.gd`, the AI's
  hunter mode). After the line's `noReplyTimeout` (20 s) it declares the scan complete and stops being hostile
  (`DIALOG_ATLAS_SCAN_COMPLETE`). An ATLAS that is already hostile when it starts talking skips straight to that
  forced audit.
- Crew agendas (see [EVA](#eva)): with the `AGENDA_CONSPIRACY_AI_THEORIST` crew member in the dive crew, the player
  can ask for a human in charge; the agent recognises them and authorizes deadly force. The `AGENDA_ANDROID` crew
  member can answer for the ship (`AGENDA_ANDROID_ATLAS_PROTECTED`), and ATLAS lets it go. After an audit, the
  `AGENDA_CONSPIRACY_AI_THEORIST` crew member complains (their morale drops by 0.2). If the `AGENDA_ANDROID` crew member
  is there too and replies, the game grants the *Short Circuit* achievement (`ACHIEVEMENT_CREW_SHORTCIRCUT`).
- Destroyed, it leaves an AI core, the game's own name for it in its files (`ships/drone/AICore.tscn`, the ship's
  `lifepod`); the player sees only its reward's name, *Quantum computer retrieval reward*. The core is an oddity: an
  object the station pays a fixed price for when it comes back as cargo (`CurrentGame.isOddity`, `specialPrice`), here
  250,000 E$ (`ODDITY_AICORE`). The drone itself has a transponder, so holding it with the arm never adds it to the fleet
  (`CurrentGame.isShipSalvageable`, see [Salvage claim](#salvage-claim)).

## Autopilot

All of it is `ships/ship-ctrl.gd`.

- Who flies: every physics frame, the player's ship outside cutscenes reads the controls (`manualControl`), then, while
  `autopilot` is on, the autopilot flies it (`autopilotControl`); with `autopilot` off, the thrusters fire as the
  controls left them (`executeThrusterFire`). An AI ship runs `aiControl`, then the autopilot. Mouse steering
  (`autopilot_orient_to_mouse`) switches `autopilot` on and points the heading to fly, `autopilotDesiredRotation`, at
  the mouse. A turn, thrust or strafe key switches it off; then the current heading and velocity are the ones to hold.
- The turn to a heading: the autopilot aims for a turning speed of √(max(0, angle left − *Autopilot leeway tolerance*) ×
  turning acceleration × (0.15 + *Autopilot sensor confidence*)) (`TUNE_ACCURANCY`, `TUNE_MAX_LEEWAY`; the turning
  acceleration is 1, or for the MA-337, EIAA-1337 and ER-42 half the one they have observed), at most
  `getMaxRotationVelocity`, the *Tuning*'s *Autopilot angular velocity limit* (`TUNE_MAX_ROTATION`; by default the
  ship's `autopilotMaxRotation`, π/2 rad/s in `ship-ctrl.gd`), lower for a damaged AI ship (`careFactor`). It fires the
  turning thrusters by how far the ship's turning speed is from that, so the speed drops as the heading nears and the
  turn ends abruptly (on a *Vulture Prospector*, in about 0.4 s, measured in the game).
- Fly-by-wire: with the *Fly-by-wire system* on (`TUNE_FBW`, on by default) and a powered autopilot that has it (the
  NDCI, EIAA-1337 and ER-42: `hasFbw`), the turn keys set `fbwRotationVelocity` to a full turn a second either way, and
  the thrust and strafe keys a velocity to fly, both flown by `autopilotControl(delta, true)`; that turn is added to
  the turn to a heading with no cap. Without it, each key fires its thrusters at full power (`fireMatching`).
- *Autopilot rotation priority* (`TUNE_ROTATION_PRIORITY`, 0 to 100 % in steps of 10, `getRotationPriority`; by
  default the ship's `autopilotRotationPriority`: 50 %, but 100 % on the *Eagle*, *Vulture*, *Peacock* and *Pelican
  Prospector*, the EIME, the ATLAS and the Habitat, 0 % on the MAD-CERF): while the turning thrusters fire at a power p
  from 0 to 1, the thrust towards the velocity to fly fires at 1 − p × priority of the power asked for (`fireVector`);
  the reaction wheels turn the ship uncut. At 100 % a full turn holds back all thrust, so the ship turns, then pushes;
  at 0 % it pushes while it turns, and a thruster that does both fires at most at full power. Fly-by-wire goes through
  it too: with turn and thrust keys held together, a high priority leaves little thrust while the ship turns. Measured
  in the game (the autopilot turning 45°, 90° and 180° at 20 m/s, with the ore storage empty and full, one run each):
  on a *Vulture Prospector* it doesn't change how fast the ship turns (about 2 s), and 100 % uses up to a quarter less
  remass for a turn and a push; on an *Antonoff-Titan K225* with its two *THI Cargo Container*s, 3 to 5 times slower
  to turn than an *Antonoff-Titan K225-BB*, 90 to 100 % is best: against 50 %, it settles up to 1.6 times as fast, on a
  third to half less remass; on the K225-BB, 60 to 70 % is best, as from 90 % a turn and a push overshoots more (14 to
  20° against 6 to 9°) and takes longer.
- The EIAA-1337 also flies the player's ship by the AI's rules: `autopilotControl` runs `aiControl` while the player
  neither steers nor uses fly-by-wire, and the turn rate that sets, `autopilotDesiredAngularVelocity`, replaces the turn
  to a heading. The velocity the AI flies is its own, `aiImperativeDirection` (`aiControl` takes it as
  `aiTargetVelocity`), so the game sets it with `autopilotDesiredVelocity` wherever it gives the autopilot a velocity to
  hold: the end of `fastTravelTo`, the `autopilot_stop` action, a chunk entering the cargo bay
  (`processEnteringCargoBay`).
- What each computes (`autopilotControl`): the MLF solves thrust only, the MA-337 also observes the ship's turning,
  the NDCI only computes the turn, the EIAA-1337 and the ER-42 all three. The *Autopilot dummy plug* does nothing
  outside cutscenes, and an autopilot without power (`isAutopilotPowered`) doesn't fly the ship.

## Cargo hold

All of it is `ships/ship-ctrl.gd` but where named.

- When a body becomes cargo: `cargoBodyGraceTime` (0.2 s) after it first overlaps the ship's `CargoHoldArea` (on the
  Eagle Prospectors, `CargoHoldAreaHull` too, with the same handler, `_on_CargoHoldArea_body_entered`), counted every
  physics frame (`processCargoBodyEntry`); one that leaves before then never counts. Then `processEnteringCargoBay`
  takes it, unless it is the ship itself, not beside the ship in its parent, equipment, or heavier than
  `maxMassAboard`: it goes into `cargo` and `cargoLut`, and out of the arm's queue (`removeFromQueue`).
- Hits on the hull: every contact of the ship with a body that has a mass, isn't cargo yet (not in `cargoLut`), isn't
  one of the ship's own jointed parts (`physicsExclude`) and isn't `fresh` counts (`_integrate_forces`). Its energy is
  `penetration` (1 unless the body sets it) × the speed of the hull relative to the body at the contact² × the lighter
  of the two masses (in t) ÷ 2000; a body with collision layer bit 2 set (gas) counts apart. Above 100, outside
  cutscenes, it is an impact (`addIntegratedDamage`, averaged over that body's contacts in the frame):
  `applyIntegratedDamage` signals `damageImpact`, with the energy and the place, to every system, unless the grace after
  a cutscene or `invunerability` holds (see [Cutscene](#cutscene)). A thruster bends by the energy × 10 ÷ max(15,
  distance in world units) less `damageBentThreshold` × the frame's length × 60, and wears with it, and chokes by the
  energy × 100 ÷ the distance² less `damageChokeThreshold` the same way (`sfx/thruster.gd` `_on_impact`; by default
  350 and 200, each piece its own); the arm bends the same way (`DockingArm.gd` `_on_impact`, 70 on the AR-1500), and a
  reactor leaks (see [Reactor leak](#reactor-leak)). The threshold is per frame, so a higher physics rate lets the same
  hit do more damage (see [Physics rate](#physics-rate)).
- On a *Vulture Prospector* (`ships/Eagle-Prospector-VP.tscn` over `Eagle-Prospector.tscn`): the hold's area starts
  16.7 m ahead of the ship's centre, 2.7 m to either side, and the hull's walls inside the hold run 2.4 m to either side
  of the middle, from its mouth (17.1 m ahead) back. The front thrusters (`thruster-tl`, `thruster-tr`, 3.5 m to either
  side and 12.7 m ahead) sit 1.1 m outside those walls, nearer than the 1.5 m the distance is floored at. The grinder's
  arms and the cargo baffles are bodies of their own, pinned to the hull and left out of its contacts, so hitting them
  counts nothing, but they knock a chunk on its way in against the walls. Feeding opens the grinder
  (`ships/modules/Grinder.gd`) wider than the hold: measured in the game, 2.8 to 2.9 m to either side of the middle.
- On the ships with the excavator `ships/modules/Excavator.tscn` (two claws on `Front Bumper.gd`): every *K37 TNTRL*,
  *Antonoff-Titan K225* and *Cothon-212* model, `Eagle-Prospector-Bald` and `Eagle-Prospector-Fat`. Behind the claws,
  the hull leaves a channel into the hold barely wider than a chunk (2.08 m across): a chunk moved straight back from
  the claws' front clears the hull only within 0.03 to 0.13 m of the middle on the K37 TNTRLs, 0.75 to 0.88 m on the
  K225s and Cothons, and 1.35 m on `Eagle-Prospector-Bald`. On the K37 TNTRLs, K225s and Cothons that is narrower than
  the gap between the claws' tips as soon as the claws open far enough to let a chunk between them.
  `Eagle-Prospector-Fat`'s hull leaves the whole gap between the tips. Worked out in the test harness from the ships'
  collision shapes, to 0.07 m.

## Chaos

Chaos decides where most random events of the rings can spawn ([EVENTS.md](EVENTS.md#reading-a-section)). The dive entry
point's *Environmental damages fee* (`MAP_FEE_ENVIRONMENT`) grows with chaos × density (`DiveTarget.gd` `getPrices`,
`chaosPricePerChaos`), less the geologist's cut (see [Crew stats](#crew-stats)), so of two spots of the same density the
dearer is the more chaotic. Chaos is low near the edge, higher from 600 km and highest at 2800 to 2990 km (see
[Depth](#depth), which has the figures).

Chaos also decides how pure the chunks are. A roid of the smallest class breaks into chunks of its vein's mineral (see
[Depth](#depth)), each one of seven scenes of rising purity (`asteroids/mineral-<mineral>-1.tscn` to `-7`: Fe 0.5 to
0.68, Pd 0.07 to 0.9, Pt and Be 0.55 to 0.97, V 0.7 to 0.94, W 0.05 to 0.95), picked at random, then moved by int((chaos
− 0.5) × 7) at the spot (`AsteroidSpawner.gd` `spawnAsteroidByClass`, `adjustedClass`, plus
`CurrentGame.richnessAdjust`, which only the tutorial sets). Under 0.357 the pick moves down, and one moved below the
first scene gives no chunk at all: 1 in 7 at 0.35, 3 in 7 at 0. Over 0.643 it moves up, towards the purest; in between,
it stays. A chunk's share of ore is about its purity cubed (`mineral.gd` `_ready`: (purity ± 0.1)³, at least 0.1³), the
rest water: a Pt chunk holds about 17 % to 91 % ore. Chaos also makes the roids spawned at a spot spin and drift a
little faster (chaos²; the chunks a roid breaks into get none of it), and over 0.65 (`westernThreshold`) the music
drifts to its western mood (`handleMood`).

## Colorblind mode

`accessability/ColorblindCorrection.tscn` (the game's spelling) applies it: a CanvasLayer at layer 30, above the HUD's
layer 6 (`hud/Hud.tscn`), holding a full-screen ColorRect (`accessability/ColorBlindCorrect.gd`) whose shader swaps the
colour channels of everything drawn under it (`SCREEN_TEXTURE`). As out = (r, g, b) from the pixel's: mode 1 gives
(g, b, r), 2 (b, r, g), 3 (b, g, r) (red and blue swapped), 4 (r, b, g) (green and blue swapped). The same shader
applies the *Gamma Correction* slider (`SETTINGS_GAMMA`, `Settings.cfg.display.gamma`, as 1 / gamma); the ColorRect is
hidden at mode 0 with gamma 1. It reads both again at every `settingsChanged`. `Game.tscn`, `enceladus/Enceladus.tscn`,
`TitleScreen.tscn`, `Credits.tscn`, `Screensaver.tscn` and `demo/DemoEnds.tscn` instance it. So a colour a mod draws on
the HUD or a screen is recoloured with the game's own: a mod reads no setting for it, or the swap would be applied twice
(GeologyByMass's info boxes: green, yellow and red become, by mode, red, magenta and blue; blue, cyan and green; green,
cyan and blue; blue, magenta and red).

## Combat capacity

`getCombatCapacity` is the lowest status of the ship's systems, doubled and capped at 100 % (so 1 while every system
is at 50 % or more), less the share of its systems switched off, never below 0 (`getRealStatus`, cached and read again
about one call in ten). It is the status the ship's sensors report (`getStatus`, times 100), weights the AI's hate and
fear (`aiControl`) and how fast its fear fades (`erodeDispositions`), makes a damaged ship's autopilot careful
(`autopilotControl`), fills the bars of the HUD's ship marks (`hud/ShipMark.gd`), brings the station's EVA workers
(`faces/EVA.gd`, see [EVA](#eva)), and gates some combat events of the rings
([EVENTS.md](EVENTS.md#reading-a-section)).

## Comms line

Every conversation line goes out on `CurrentGame`'s `broadcast(from, to, msg, replies)`, which every ship's HUD hears
(`hud/Hud.gd` `gotMessage`). Only the player's ship's HUD shows it, and only a line to that ship with a message: the
HUD's comms line (the display's `dialogDisplay` node) frees the line it showed and adds the new one, which fades
(`comms/MessageLine.gd`, its `incoming-fade` animation), and the OMS's *Comms* log (`hud/OMS.gd` `dialogNode`) keeps a
copy, with the reply buttons when there are any. A line shows the speaker's face and, in brackets, the sender's
transponder, or "Name, Occupation" for a crew member's line (a `Conversation` with `agendaNPC`, whose
`getAgendaMember` gives the member; `MessageLine.gd` `_ready`). Its text is the translation of the line's key, formatted
with the dictionary `Tool.getTranslationDictionary` builds. A broadcast also cancels the reply buttons of an open
conversation (`comms/PlayerReply.gd` `_heardBroadcast`).

## Control scheme

`Settings.controlScheme` reads the setting (`cfg.ui.controller`: 1 *Keyboard + Mouse*, 2 *Gamepad*), or with *Auto* (0)
the scheme `menu/Mouse.gd` last set: the gamepad when a stick or trigger of the gamepad in use is past 0.2 of its travel
or a gamepad is connected, keyboard and mouse when the mouse moves or the gamepad is disconnected. Buttons and keys
alone don't switch it. Every change emits `controlSchemeChaged`, and the control hints follow
(`hud/components/ContextSensitiveControlDisplay.gd`). With a gamepad (`project.godot`): the D-pad moves the focus, A
presses, B and Start close a screen (`ui_cancel`, `pause`), LB and RB switch tabs (`ui_page_up` / `ui_page_down`,
`menu/TabsWithGamepadControl.gd`), the right stick scrolls a list (`ui_scroll_up2` / `ui_scroll_down2`,
`enceladus/ScrollWithAnalog.gd`) and Back is the simulator's key (`jury_rig`). LT (`ship_excavator`) and X
(`ship_strafe_left`) are flight actions, with no use at the station. The game's tooltip node
(`menu/sfx/PlaySoundsOnTheseButtons.gd`) shows a control's tooltip on focus as on hover, so the D-pad shows what the
mouse does.

## Crew stats

Each occupation's two stats, one from talent (shown as *Education*, `CREW_EDUCATION`) and one from experience
(`CREW_EXPERIENCE`), as `CurrentGame.skillMatrix` pairs them:

| Occupation | From Education (talent) | From Experience |
|---|---|---|
| Pilot | Adrenal slowdown (`CREW_STATS_PILOT_ADRENALINE`) | Course anticipation (`CREW_STATS_PILOT_ANTICIPATION`) |
| Mechanic | Jury-rig efficiency (`CREW_STATS_MECHANIC_JURYRIG`) | Repair limit (`CREW_STATS_MECHANIC_FIX`) |
| Geologist | Price prediction accuracy (`CREW_STATS_GEOLOGIST_PREDICTION`), also the info boxes' estimation error | Mineral discovery range (`CREW_STATS_GEOLOGIST_RANGE`) |
| Astrogator | Tactical awareness range (`CREW_STATS_ASTROGATOR_RANGE`) | Coordinate tracking time (`CREW_STATS_ASTROGATOR_TIME`) |

A crew entry shows each of the two as one of four levels, by quarters of its value from 0 to 1 (`translateLevel`,
`talentLevels`, `experienceLevels`): below 0.25 *Self-taught* / *No experience*, below 0.5 *Basic* / *Beginner*, below
0.75 *High* / *Journeyman*, else *Master* / *Expert* (`CREW_EDUCATION_NO`, `_BASIC`, `_HIGH`, `_MASTER`;
`CREW_EXPERIENCE_NO`, `_BEGINNER`, `_JOURNEYMAN`, `_EXPERT`). The levels go by the member's own value, morale left out.

- The crew's value for an occupation is the best among the dive crew in it, not counting those on leave, raised by
  that member's good morale and lowered by bad (see [Morale](#morale); `CurrentGame.getCrewStats`).
- Each occupation's talent and experience give one stat each, shown on *Your Crew* (`deriveStats`, `skillMatrix`).
  With no one of an occupation in the dive crew, its values are 0, and its stats still apply where 0 gives them a
  value.
  - *Pilot*. *Adrenal slowdown* (`CREW_STATS_PILOT_ADRENALINE`, from talent; see [Adrenaline](#adrenaline)): game time
    at full adrenaline runs at 0.7 − 0.5 × talent of its normal speed, from 0.7 with no pilot to 0.2
    (`getAdrenalSlowdown`, `BulletTimer.gd`); *Your Crew* shows it as the gain in the pilot's perception of time, 43 %
    to 400 %. Course anticipation (`CREW_STATS_PILOT_ANTICIPATION`, from experience): how far ahead, 4 s × experience,
    the pilot checks the ship's course for collisions; one foreseen raises adrenaline (`ship-ctrl.gd`
    `handlePilotAdrenaline`), so with no pilot only the other sources do.
  - *Mechanic*. *Jury-rig efficiency* (`CREW_STATS_MECHANIC_JURYRIG`, from talent; 25 % + 75 % × talent). Jury-rigging
    is the OMS *Mechanic* tab's slider on each kind of damage a piece of equipment can take, from -1 to 1; moving one
    moves the piece's others the opposite way by as much in total (`ship-ctrl.gd` `setSystemJuryRig`). A slider
    multiplies that kind's damage capacity by 1 + slider × efficiency, at least 0.1
    (`getCrewAdjustedJuryRigFactorForSystem`), and the damage counts against that capacity: at full efficiency the
    same damage counts half at 1 and ten times at -1. *Repair limit* (`CREW_STATS_MECHANIC_FIX`, from experience;
    71 % + 29 % × experience, at most 99.5 %; `getRepairLimit`): the *Repairs* screen offers *Fix* only for a piece
    whose condition is below it, and fixes it only up to it; past it, only *Replace*
    (`enceladus/SystemShipRepairUI.gd`). It counts the whole crew not on leave, not only the dive crew. How long a
    *Fix* takes depends on the number of mechanics, not on their stats (`getMechanicMultiplier`).
  - *Geologist*. *Price prediction accuracy* (`CREW_STATS_GEOLOGIST_PREDICTION`, from talent; 10 % + 80 % × talent). At
    the *Mineral Market*, the price forecast's error is (time ahead / 40 days)² / accuracy, and at 1 the forecast is
    noise (`getMineralPricePredictionError`, `enceladus/MineralPriceChart.gd`): about 13 days ahead at 10 %, 38 days
    at 90 %. In a dive, each chunk's info box (`hud/MineralMark.gd`: the box the HUD shows by a chunk, with the mass
    of each mineral in it and its value) gets one random error within ±(1 − accuracy), from ±90 % to ±10 %, on both
    the masses and the value, and the ship records the chunk with those figures (`addIdentifiedObject`); the hold
    counts the chunk at its real value (see [Info box](#info-box)). Mineral discovery range
    (`CREW_STATS_GEOLOGIST_RANGE`, from experience; 100 m + 1000 m × experience, 0 with no geologist in the dive
    crew): only chunks within it get an info box (`hud/AutopilotOverlay.gd` `geologistMineralMarkers`).
    It also sets how many past finds of each mineral the *Geologist* tab's mineral map keeps
    (`getMineralHistoryLength`, `hud/components/MineralMap.gd`; see [Geologist](#geologist)).
  - *Astrogator*. *Tactical awareness range* (`CREW_STATS_ASTROGATOR_RANGE`, from talent; 500 m + 5000 m × talent, 0
    with no astrogator in the dive crew): ships, stations and other tactical objects within it that the LIDAR has
    seen get a marker with their transponder and name, the more likely the closer they are (a chance of
    (1 − distance / range)² at each check; `hud/AutopilotOverlay.gd` `astrogatorTacticalMarkers`,
    `hud/ShipMark.gd`). *Coordinate tracking time* (`CREW_STATS_ASTROGATOR_TIME`, from experience): how long trackable
    destinations stay usable, see [Astrogation](#astrogation); the longer of 12 h and 90 days × experience.
  - Launch fees, on the dive entry point screen (`DiveTarget.gd` `getPrices`): the dive crew's astrogator talent
    cuts the *Xaser pathway burn fee* (`MAP_FEE_DEPTH`), and its geologist experience the *Environmental damages fee*
    (`MAP_FEE_ENVIRONMENT`), each by 99 % × the value.
- Salary: the occupation's base (`CurrentGame.baseSalary`: *Pilot* 1700, *Mechanic* 1500, *Geologist* 2400, *Astrogator*
  2100 E\$) × (1 + bias + experience + 3 × talent)², the bias a random -0.5 to 0.5 per person (`getExpectedSalaryFrom`),
  so talent counts three times as much as experience. It is fixed when the person is offered, rounded up to 100 E$, and
  doesn't follow their growth; a raise request compares it with this figure (see [Morale](#morale)). Each candidate on
  the *Hire* screen gets talent and experience as a uniform random number squared (`randomizeAvailableCrewMember`), so
  most are low.
- Growth (`giveXp`): a step of size x first pulls a value towards the best member of the occupation by
  `mentorXpGain` (0.5 %) × x of the difference, then closes `normalXpGain` (0.25 %) × x of what is left to 1.
  - Talent: one step per in-game day, wherever the ship is, for the whole crew, aboard, at the station or on leave
    (`daysPassed` → `grantXpAtStation`, despite its name). Alone, a member's gap to 1 halves in about 277 days.
    Below the best, the gap between a member and the best shrinks by the same share every day, whatever its size:
    (1 − `mentorXpGain`) × (1 − `normalXpGain`) of it is left, so it halves in about 92 days, and never closes, since
    the best's own Education grows too. With the best gone, the next best leads the others in their place, so each of
    them ends up below where the best would have taken them by the same amount, at most about 0.39 of the best's lead
    over the next best, about 219 days later, and less after, as everyone nears 1. From 0.2 to 0.6, for example, a
    member takes about 117 days with a best of 0.8, 133 with one of 0.7, and 277 with nobody better; from 0.7 to 0.8,
    104 days with a best of 0.8, and 162 with one of 0.7 or alone.
  - Experience, from events: everyone aboard, a step of 0.5 about once a minute while the ship flies faster than
    5 m/s outside a cutscene (`ship-ctrl.gd` `handleExperience`); the pilot, the more the longer the ship has flown
    on through foreseen collisions without hitting anything (`leafOnTheWind`, reset by every impact); the
    geologist, for each chunk identified, more for a valuable one (`hud/MineralMark.gd`); the astrogator, for each
    ship identified (`hud/ShipMark.gd`) and each destination revisited after its deadline, more the later
    (`discoverPoi`); every mechanic hired, for each repair at the station, by its hours (`SystemShipRepairUI.gd`).

## Cutscene

Each plays a title card on `Game.tscn`'s `TitleAnimPlayer`; the arrival's, `intro`, shows `CUTSCENE_RINGS_OF_SATURN`,
the transponder, the date and the transit tip (`codex/TransitTip.gd`). Holding `cutscene_ff` runs a cutscene at up to
3x speed (`Game.gd` `_process`, through `CurrentGame.targetTimeScale`), with VHS stripes over the screen while
`Engine.time_scale` is above 1 and post-processing is on (`FastForward.gd`). In the arrival, the ship comes in fast
towards the dive entry point and brakes to a crawl, turned to face into the rings (`Game.gd` `_ready` and `_process`:
`initialSpeed` from `desiredAcceleration` and `initialCutsceneTime`, braking for `totalCutsceneTime`; `Game.tscn` sets
the two times, `totalCutsceneTime` 16 s in game 1.93.1). It spawns `initialPosition` short of the entry point, coming in
at `initialSpeed` (about 1.1 km and 126 m/s in game 1.93.1), tail first, with the autopilot on and holding that heading
(`_respawn_ship`, at −π/2); `_process` sets the autopilot's velocity along the braking every frame, turns the ship
once it is slow enough near the end, and hands it over with the autopilot holding 10 m/s into the rings. The arrival,
astrogation and the exit really fly the ship: its thrusters and its reactor's turbine burn remass, and in-game time
passes.

When a cutscene of the player's ship ends, the ship has a grace of `cutscenePreventDamage` (3 s in game 1.93.1): while
`cutsceneDamagePrevention` is above 0, a contact plays no impact sound (`ship-ctrl.gd` `avFeedback`, which plays none
during the cutscene either) and does no impact damage (`applyIntegratedDamage`), and no system takes damage
(`changeSystemDamage`). `_physics_process` sets it on every frame of the cutscene and runs it down after (as
`handleEscapeCondition` sets it while the forced return counts down), but only once the ship is set up: until then
`_physics_process` returns at once, and setup takes several frames (`_ready` defers `initializePlaceholders`, and the
systems load one after another before `setupShip`), so a cutscene that ends sooner leaves no grace. The arrival needs
it: `_respawn_ship` gives `initialSpeed` to the hull alone, not to the ship's own jointed parts (an
*Eagle Prospector*'s cargo baffles and grinder arms, bodies pinned to it), which start at rest and strike the hull as
the joints pull them up to its speed. Until `setupShip` leaves them out of the ship's contacts (`fillInPhysicsExclude`),
each strike counts as an impact (`_integrate_forces`: its energy is `penetration` × the relative speed² × the lighter
mass ÷ 2000), at the arrival's speed enough to play the impact sound (an accumulated energy above 20), and to do damage
where one strike is above 100; the cutscene and its grace keep them silent and harmless.

## Dealer

- The stock is stored nowhere: `CurrentGame.getShipsAvailableForSale` builds it anew on every call from the in-game
  day, the week and the save's `state.seed`. It holds a few models new every week (named in its code), one used ship a
  day kept 10 days (its model drawn from `CurrentGame.usedShipsPool`, by weight), and the ships the player sold
  (`state.soldShips`), for 10 days; ships the player owns are left out. The weekly models are TRTL, PROSPECTOR, EIME
  and AT225; all but the EIME are in the pool too, so the same model can be for sale new and used (game 1.93.1).
- An entry marks its ship NEW, a green ribbon on its picture (`SystemBuyUI.gd` `checkPrice`, the `NewMark` sprite,
  `enceladus/Dealer/new-marker.png`), when the ship isn't owned, is pristine (every system at 99 % or more) and is
  younger than a year (the in-game time less `madeTimestamp`). A ship under ten years old is always pristine
  (`CurrentGame.gd` `ageToDamageWithSeed` gives it no damage), so the age alone decides. The weekly ships are made at
  most a week old (`createShipInstanceWithCache`, kept for the week); a used one gets a random share of its pool entry's
  age (15 to 200 years; `Shipyard.gd` `createShipByConfig`, `madeTimestamp` never before the model's
  `startProductionYear`), so it is NEW only in the rare case that falls under a year. Its systems write their age
  damage into its config as they enter the tree, ahead of its setup, so the price its entry shows includes it
  (measured in game 1.93.1), and the damage stays with the ship once bought.
- Only `Dealer.gd` `doAddShips` asks for it: when the station loads, every in-game hour (`hourPassed`) and when the
  screen opens; a dive doesn't, and nothing signals a change.
- A ship's transponder is the same from one refresh, visit or save to the next (`getNewTransponder` is seeded), so it
  tells ships apart; `shipHashFromConfig` doesn't (it holds the moment the ship was instanced, `madeIn`).

## Density

The ring map's blue channel (`ring/ring-map.png`) is the mass to share out and its green channel the bias towards big
or small roids; `TheRing.gd` `getTargetDensityAt` turns them into a target per size class, capped by `maxDensity`, and
`AsteroidSpawner.gd` `spawnProperThings` fills each 1 km cell with ceil(target / `cellDensity`) roids of each class,
1.5 to 3 km ahead of the ship. A typical spot holds about 10 roids per km², the densest 28 (game 1.93.1), nearly all
small. Chunks come only from roids breaking (`asteroid.gd`): a roid of the smallest class gives one chunk, the bigger
classes 2, 6, 24 and 96 (`splitsTo` over the classes below it), fewer when a hit makes one skip a class
(`obliterating`), and none beyond 1.2 km of the player's ship (`CurrentGame.isInSimulatiorRange`). How density
changes with depth: see [Depth](#depth).

## Depth

The HUD's depth is the ship's x coordinate (10 world units are 1 m) ÷ 10,000 − 1, in km (`ship-ctrl.gd` sensor
`diveDepth`, dashes at 0 or less). The ring map, the events and the achievements read x ÷ 10,000 without the − 1 (map km
below), so a spot's map km is its HUD depth plus 1; conversation lines read the HUD's figure. The HUDs of the K37, the
K225 and the *OCP-209*, among others, colour the readout as a warning past 1000 km and as an error past 2000 km, with no
other effect. What depth decides:

- **The forced return.** Past 3006 map km (`isInEscapeCondition`), as beyond the ring's near edge (x below 0) and at
  any speed over 200 m/s, the player's ship sounds its alarm, and after 4 s still there (`escapeTime`) the exit starts
  (`escapeTheRing`), as a course plotted to Enceladus does. Astrogation keeps destinations between 2 and 3000 map km
  (`CurrentGame.gd`).
- **The launch fee.** The dive entry point's *Xaser pathway burn fee* (`MAP_FEE_DEPTH`, `DiveTarget.gd` `getPrices`) is
  50,000 E$ × (log₁₀(d + 10) − 1) × the precision multiplier, less the astrogator's cut (see [Crew stats](#crew-stats)),
  d being the entry point's depth in km on the dive map (`currentTarget.x`): free at 0, 50,000 E$ at 90 km, 100,000 E$
  at 990 km. The *ΔV for trajectory*, and with it the transit (see [Transit](#transit)), doesn't depend on depth: 4000 +
  4000 × the entry point's offset along the ring ÷ 2000 km (`dvValue`).
- **Random events**: the edge limit, short of which only diggers come, and the depths each event spawns at, in
  [EVENTS.md](EVENTS.md).
- **AI greed.** An AI ship's greed for roids and chunks is cut to 20 % up to 5 km, rising to full at 9 km
  (`ship-ctrl.gd` `aiControl`, `aiGreedDepthLimit`, `aiGreedMin`), so the miners near the edge leave more of them
  alone. The *NT Mining Companion* and the *B8 Claim Beacon* have no such cut (`aiGreedDepthLimit` 0).
- **Lines and achievements.** Some conversation lines depend on depth (`comms/ConversationPlayer.gd` `minDepth`,
  `maxDepth`): besides the racer's, a miner's at 2 and 10 km and the claim beacon's at 10 and 2990 km. Achievements
  (`ship-ctrl.gd` `handleAchivements`): *Diver* at 10 km, *Deep Diver* at 50 km, *Lost in Space* from 254 to 299 km (the
  gap), *Big Emptiness* at 2999 km, *Here, there be dragons* at 3005 km, where the forced return starts.

Through the ring map (`ring/ring-map.png`, one pixel per km), depth also sets what chaos and density a spot is likely
to have (see [Chaos](#chaos), [Density](#density)). Over every spot of each band, on the 1.93.1 map:

| Map km | Average chaos | Chaos 0.5 or more | 0.643 or more (purer chunks) | 0.357 or less (poorer chunks) | Average density |
|---|---|---|---|---|---|
| 0–10 | 0.15 | 0 % | 0 % | 100 % | 0.15 |
| 10–100 | 0.36 | 3 % | 0.3 % | 53 % | 0.52 |
| 100–200 | 0.38 | 4 % | 0.5 % | 38 % | 0.43 |
| 200–300 (the gap) | 0.39 | 3 % | 0.2 % | 29 % | 0.26 |
| 300–600 | 0.39–0.42 | 6–10 % | 0.3–0.4 % | 15–34 % | 0.43–0.47 |
| 600–1000 | 0.44–0.48 | 20–37 % | 1–1.5 % | 1–12 % | 0.36–0.39 |
| 1000–2800 | 0.45–0.49 | 25–40 % | 1–6 % | 2–9 % | 0.26–0.33 |
| 2800–2900 | 0.50 | 51 % | 7 % | 3 % | 0.29 |
| 2900–2990 | 0.51–0.54 | 43–56 % | 16–20 % | 4–5 % | 0.20–0.30 |
| 2990–3000 | 0.48 | 36 % | 7 % | 6 % | 0.05 |

So chaos steps up at 600 km and stays about level to 2800 km, then is highest at 2800 to 2990 km; density is highest in
the first 100 km, lower from 600 km, lower still from 1000 km, and nearly nothing past 2990 km. Within a band, chaos
and density vary from spot to spot around the ring, so the spot picked matters as well as its depth. Which mineral a
chunk holds doesn't follow depth: it comes from `ring/ring-veins.png`, read at two scales (one pixel per 186 m and per
253 m) that repeat across the ring, the dearer minerals the rarer (`TheRing.gd` `getVeinAt`).

## Derelict

Derelicts are abandoned ships with their reactor off, in the `helpless` faction, which random events of the rings bring:
which models, where, how often and with what, in [EVENTS.md](EVENTS.md#derelicts). A derelict can't be hailed. It opens
its conversation (`comms/conversation/DerelictConversation.tscn`) by itself, once, when the player's ship comes within
its `aiCuriosityDisance` (150 m; `ship-ctrl.gd` `AI.examine`). Unless a rescue ship (faction `helper`) is in sight (then
it's taken: see [Salvage claim](#salvage-claim)), a random member of the dive crew reports it
(`DIALOG_DERELICT_RANDOM.tscn`), and the player can send them over to restart it (`DIALOG_DERELICT_GO_AND_BRING_IT`), an
EVA (see [EVA](#eva)), or pick another member of the dive crew to go. Those come as one reply each,
`DIALOG_DERELICT_SWITCH_CREW|0` to `|11` (agenda `CREW/<n>`, the n-th of `CurrentGame.getActiveMembers` through
`getSpecificMemberNr`), without the one reporting it, in the order the crew was hired: `getActiveMembers` walks
`state.crew`, a dictionary in insertion order, which the save's `to_json` and `parse_json` keep. The largest crew is 12
(the *Antonoff-Titan K225*), so the 12 replies always suffice. Who reports it comes from the same list, by a hash of
both ships' transponders (`getRandomMember`), so it is the same for a given derelict and ship. CrewPerfectSort lists the
replies as *Your Crew*. On board, they may get it running, and it joins the player's fleet (`getThisShip`). Or they come
back with nothing, or injured (leave days, `addAgendaLeaveTime`). What they find varies (the `DIALOG_DERELICT_*`
subtrees: brick, junk, solo dead, hole, ghost ship). The arm can also hold one until the dive ends at the station (see
[Salvage claim](#salvage-claim)).

The one sent answers in one of three ways, each as likely, picked by a hash of the reply that sent them, the spot, the
in-game week and both ships' transponders (`ConversationPlayer.gd` `locationTimeRandom`), so the same choice gets the
same answer. "Sure. Let's do this. Getting into EVA." (`DIALOG_DERELICT_GO_SURE`) and "Well... I guess I am now. I'll
get my EVA suit." (`DIALOG_DERELICT_GO_I_GUESS`) go on by themselves. "I have a bad feeling about this..."
(`DIALOG_DERELICT_GO_RECONSIDER`) waits for one of two replies: "It's too dangerous to board. This piece of junk has to
be towed.", which ends the conversation, or "Even damaged it's worth a lot. Let's do this.", which sends them. The
derelict waits 30 s for a reply (`ConversationPlayer.gd` `timeout`, its default), 3 s while the player's ship is
astrogating away (`ship-ctrl.gd` `aiImpatienceWhenAstrogatingAway`), and the replies show only in the OMS's *Comms* log,
never on the HUD (`hud/Hud.gd` `gotMessage`). At the first question, silence gets "Captain?"
(`DIALOG_DERELICT_IMPATIENT_CONTINUE`), then "Look, see the cracked reactor shielding? She won't fly."
(`DIALOG_DERELICT_IMPATIENT_ABORT`), which ends it. After "I have a bad feeling about this..." there is no such line:
both replies are the player's, so when the wait runs out the derelict has nothing to say (`ship-ctrl.gd`
`aiDialogSendMessage`) and the conversation ends without a word. A derelict talks only once (`aiEndDialog` puts the
player's ship in its `aiKnow`), so its EVA is lost, and only the arm can still bring it home.

While the talking ship's AI is off, the game cuts every wait of its conversation to `aiImpatienceWhenAstrogatingAway`
(3 s), the wait for a reply and the pause after a line that needs none, as it does while the player's ship astrogates
away (`ship-ctrl.gd` `aiHandleImpatience`). The *ND-LIS Kitsune* (`ships/kitsune.tscn`), the only model a derelict can
be that has one, carries `ships/modules/DisableAI.tscn`: an area of 30 m that turns the ship's AI off while any body is
in it, the player's ship among them, and back on once it is clear (`DisableAI.gd` `checkAI`). So at a Kitsune derelict
([EVENTS.md](EVENTS.md#derelictkitsune)), while the player's ship is within 30 m of it, as while the arm holds it, each
question waits 3 s for a reply instead of the line's `timeout` (30 s, `ConversationPlayer.gd`'s default).
DerelictPatientCrew asks a derelict's question again, with the same replies, when its wait runs out, and keeps the
whole wait while the derelict's AI is off; the cut while the player's ship astrogates away stays.

## Difficulty

The setting decides which combat events of the rings may spawn, and on *Balanced* only while the player has a minimum
of money and combat capacity (see [Combat capacity](#combat-capacity)): which events, and their minimums, in
[EVENTS.md](EVENTS.md#reading-a-section). The setting is copied into the save (`CurrentGame.storeDifficulty`, on
`settingsChanged`) and restored when it loads.
## Drones

A physics frame after the cradle enters the tree, it lets its drone go into the ship's parent (`ClaimOwner.gd`
`_ready`, unless the cradle has left the tree by then), so the drone outlives the ship's node: whoever takes a ship out
of a scene takes its drones out too (`Upgrades.gd`'s preview removes every rigid body; DealerNotifier frees each
picture's whole viewport). The drone's code is the cradle's `transponderFormat` filled with the ship's code and a
number from 10 to 98, drawn from a hash of the ship's code and the cradle's name (`consistentClaim`), so a ship's
drones get the same codes every time: `{ship}-CC{nr}` for the cargo containers, `-CS` for the *NT Mining Companion*,
`-CB` for the *B8 Claim Beacon*.

Every drone's scene, the player's and the NPC drones', sets `model = "DRONE"` or inherits it (`ships/drone/`, all but
the AI core's). The groups tell them apart: the NPC drones (ATLAS, the racing drone, the drones of *The Hive*
and the mines: `ATLAS.tscn`, `DroneMikeAI.tscn`, and `Drone.tscn` with the scenes built on it) are in `ships`, as every
ship model's scene puts its ship; the cargo containers, the *NT Mining Companion* and the *B8 Claim Beacon* are in
`drones` and `tactical`, which the game counts apart from the ships (`Game.gd`, `CurrentGame.gd`, `TheRing.gd`); a
lifepod is in `pickable` and `tactical`, the AI core in `pickable`.

## EMP

Sources: the *MWG microwave emitter* (`SYSTEM_MWG`, `weapons/emp.gd`; the *ONMWG-650* turret, `SYSTEM_PDMWG`, is built
on it), whose EMP is its draw × 0.9 × (1 − its *Water Resonance* tuning, `TUNE_EMP_RESONANCE`), up to about 61 MW; the
*SPC Gungnir* (`SYSTEM_SYNCHRO`, `weapons/synchrotron.gd`), a quarter of its charge in one frame, and the small storms
its shot leaves where it lands (see [Weapons](#weapons)); ring storms ([`RingStorm`](EVENTS.md#ringstorm)); the
Singularity Core, 5 MW on everything within 40 m (see [HYBRID](#hybrid)); and, in one go, some conversation lines
(`damageEmp`) and the derelicts of some random events as they spawn ([EVENTS.md](EVENTS.md#derelicts)).

- EMP shielding (in the *Dealer*'s specs, *EMP shielding: 100 MW*; no key of its own): the ship's `empShield`, the
  larger of its scene's value and its config's `shielding.emp`. It comes with the hull: no equipment changes it. Each
  hit loses the shielding's MW over that frame (`empShield × 1000 × delta`; 1000 per second is 1 MW, the scale the
  *MWG*'s *Tuning* shows), and only the rest gets through, so it stops continuous sources up to that power and barely
  touches one-frame ones. It applies per hit: two sources at once are each cut by the whole of it. HYBRID has
  500 MW (the config its event gives it, [EVENTS.md](EVENTS.md#hybridhunterhuntingplayer)); the *Runasimi KR37 TNTRL*
  200 MW; the *Cothon-212*, the *Cothon-211 "Chonker"*, the *Cothon-217 "Bender"* and the *Antonoff-Titan K225
  (modified)* (the derelict of the sibling agenda, see [EVA](#eva)) 100 MW; the *Cothon-213 "Triplet"* and every other
  ship model none.
- What gets through (the `damageEMP` signal): *Short Circuit* (`DAMAGE_SHORT_CIRCUIT`) on the HUD, which falsifies its
  readouts and may reboot it on each hit, the likelier the more damaged (`hud/Hud.gd` `_on_emp`); *Pump Failure*
  (`DAMAGE_LASER_PUMP`) on the lasers (`weapons/laser.gd`: the *CL-150*, the *CL-600P*, the laser turret); and, near a
  fission reactor, an emergency shutdown (`Reactor.gd` `_on_emp`, with the EMP falling off with the square of the
  distance from the reactor): the reactor disengages instead of engaging while the EMP lasts, so the ship loses
  power. The EIME's fusion reactor ignores EMP (`FusionReactor.gd`). The hull's sparks and their crackle (`empLevel`)
  are only effects.

## Enceladus

On every arrival the station fades in (`Enceladus.tscn`'s `AnimationPlayer`, `FadeInCRT`), and its menu stays disabled
until the animation calls `disable(false)` on it, a few seconds in.

## Equipment

The *Equipment* screen prices every piece against the one fitted in its slot on the player's ship
(`Upgrades.gd` `updatePricesAndAvailability`), and a purchase is paid from the cash alone (`buy`: `changeMoney(-price)`;
insurance doesn't count); a refund adds to it. *Buy* is disabled on a piece that costs more than the cash.

- **Slots of pieces**: the hardpoints, the thrusters and the LIDAR, whose systems' scripts name their slot as their
  `type` (`WeaponSlot.gd`, `ThrusterSlot.gd`, `LIDAR.gd`). A piece there is priced less what the fitted pieces are
  worth, by their condition (`ship-ctrl.gd` `getSlotValue`, the sum of their `getSystemPrice`, see [Repairs](#repairs)),
  so a damaged piece trades in for less than its price; buying clears their damage (`clearDamageInSlot`), so the new
  piece comes in full condition, and adds the replaced pieces' replacement hours to the maintenance if they were damaged
  (`getSlotTime`).
- **The other slots** (the reactor, the turbine, the MPU, the autopilot, the capacities, …) price a piece less the
  fitted piece's full price, whatever its condition, and their system keeps its damage through a purchase: the damage
  is kept in the ship's config by system (`damage`), so the new piece takes it on, its condition worked out against
  its own capacity and its repair priced at its own prices.
- After a purchase the station builds the player's ship anew from its config (`CurrentGame.recreatePlayerShip`); the
  *Repairs* screen's rows read the ship they were made for.

## EVA

In flight an EVA is only a suited sprite with a lamp (`ships/modules/EVAflight.tscn`, `EVAflight.gd`), which flies
between the player's ship and the ship the player is talking with when a conversation line sets `evaDirection`
(`comms/ConversationPlayer.gd` `execute`, over the line's `evaTime`; `ship-ctrl.gd` `handleEvaProgress`). -1 flies from
the player's ship to the other ship, 1 from the other ship to the player's. The sprite is decoration: the line's other
fields decide what happens. The player can't order an EVA. The base game shows one only in the cases below. The first
three are conversations during a dive, and in them the one who goes out is a member of the dive crew, so a captain
flying alone never gets them:

- **Derelicts** (see [Derelict](#derelict)): the crew member the player sends over to restart one.
- **Crew agendas**: an agenda is a crew member's personal story (`AGENDA_*`, followed in
  `CurrentGame.state.agenda`). The game shows no name for an agenda: the docs name a crew member by what their lines
  show (the singer, the ex-pirate), or else by the key (the `AGENDA_ANDROID` and `AGENDA_CONSPIRACY_AI_THEORIST` crew
  members, whose lines never say what they are). The member looking for their child (`AGENDA_LOOKING_FOR_CHILD`, a
  branch of the same derelict conversation) and the one looking for their sibling (`AGENDA_LOOKING_FOR_SIBLING`, a
  derelict spawned for it: [`DerelictSisterShip`](EVENTS.md#derelictsistership)) go over to the ship they were looking
  for.
- **Vilcy** (faction `vilcy`, bounty hunters): a Vilcy ship hails the player about an ex-pirate in the crew
  (`AGENDA_EX_PIRATE`, `comms/conversation/VilcyConversation.tscn`). Handing them over
  (`AGENDA_EX_PIRATE_TAKE_HIM`) fires them, with an EVA.
- **At the station**, outside any conversation: the dock in Enceladus's background shows up to five suited
  workers with flickering welding lights (`faces/EVA.tscn`, `faces/EVA.gd`; `EVA01`–`EVA05` in
  `enceladus/Enceladus.tscn`). Each one is there while the player's ship is in maintenance
  (`CurrentGame.isShipMaintained`: the in-game hours that fitting equipment and repairs take) or damaged past its
  `damageRequired` (`1 - getCombatCapacity()`). They are scenery, not crew.

## Excavator key

`project.godot` binds `ship_excavator` to Enter, the middle mouse button and the gamepad's LT (button 6); its tooltip is
`TOOLTIP_EXCAVATOR` ("Open excavator / Double-press to hold open", on two lines). `ship-ctrl.gd` sends it, and the LT
axis, as the command `x` to the systems that answer it (`fireMatching`); a double press holds it (`doubleTapCommand`,
`handleDoubleTap`). The excavators open (`Bay.gd`, `Beak.gd`, `SpringOperated.gd`, `Front Bumper.gd`); the grinder opens
its arms and spins its wheels (`Grinder.gd`; backwards for a negative power, which only the AI sends); docking clamps
answer it too, and so does the AR-1500 (`ships/modules/SalvageArm.tscn` `command`), which feeds its target in while the
key is held (`DockingArm.gd` `fire`, `feed`; see [Arm](#arm)). With the smart camera, holding it also changes the zoom
(`excavatorSpecialZoom`).
## Faction

A ship's `faction` reads `player` while the player flies it, `helpless` while it is helpless (out of remass or power,
`isHelpless`; derelicts are made in it) and no faction (`Factions.noFaction`) in a cargo hold (`_getFaction`);
`getRealFaction` gives `player` or the one stored.

- Dispositions: what one faction feels towards another, as five values, `fear`, `curiosity`, `hostility`, `greed`
  and `support` (`Factions.disposition` names sets of them: `hostile` is hostility 0.8 and curiosity 0.3; `curious`,
  `cautious`, `fear`, `want`, …). `defaultDispositionOf` gives each faction's: pirates are hostile towards the player
  and Vilcy, fear the military and want minerals; miners are curious about the player and fear pirates; the player
  is hostile towards pirates. A pair it doesn't list is `noInterest`, all 0.
- The save's adjustments (`factionDispositionAdjustment`, which is `CurrentGame.state.factions`, taken on every new game
  and load, `newGame`) add to the defaults, each value clamped to -1 to 1 (`getDispositionTowards`). A row a read
  doesn't find is created, all 0 (`getDispositionAdjustment`), so plain reads write into the save too. They come from
  hits (weapons and thruster exhaust call the hit ship's `ship-ctrl.gd` `applyHostility` with the attacker's faction:
  its faction gains hostility and fear towards the attacker's and loses support, by a share of the hit, `factor`, that
  shrinks with each further hit, `hostileDiminish`) and from taking a ship to the station with the arm
  (`hostilityHitWhenEncelading`); from a ship's own changes of disposition (`changeDisposition`, half of the change by
  default, `factionRation`), made by conversations (`changeFear`, `changeHostility`, `changeSupport` in
  `comms/ConversationPlayer.gd`) and trading at the habitats (`story/habitat/TradingHub.gd`); and from the *Services*
  screen's *Local Vilcy Branch*, *The Miner's Guild* and *Obonto Habitats* (`enceladus/ServiceUIFactionChange.gd`),
  which clear `vilcy`'s, `civilian`'s or `obonto`'s hostility and fear towards the player, for a price that grows with
  them. So the more pirates the player has hit, the more pirates fear them, and the sooner they flee. Every way the
  player moves a faction's adjustments, faction by faction and with the amounts: [FACTIONS.md](FACTIONS.md).
- Frozen factions (`frozenFactions`: `player`, `helpless`, `ai.berserk`) ignore the adjustments: their dispositions
  are always the defaults, as is every faction's towards itself.
- Each AI ship adds its own on top (`aiGetDispositionTowardsFaction`): a personal variation, kept in the save by
  transponder (`state.dispositions`, taken as the ship is set up, `setDummy`), each value first drawn within
  ±`dispositionRandomVariation` (0.2), moved by hits (`applyHostility`) and by the hostility it sees done to others
  (`seenHostileAction`), and moving back towards 0 by 1 every 600 s (`Factions.timeForDispositionErosion`), while fear
  also drops by 1 every 300 s (`timeForFearErosion`) times the ship's combat capacity (see [HYBRID](#hybrid)), down to
  -1 (`erodeDispositions`); a temporary disposition from conversations (`temporaryDisposition`); and, on the player's
  ship, the IFF the player sets for a target in the OMS *Pilot* tab (`setIff`, `iffWeight`).
- What an AI ship does (`ship-ctrl.gd` `aiControl`): every half second (`aiExamineEvery`) it weighs each object its
  AI sees (the `AI` node's `ShipArea`, 6.4 km unless the ship's scene sets another) and acts on the strongest urge.
  Hate is its own combat capacity × its hostility, fear is its fear × the other's combat capacity, and curiosity,
  greed and support follow their values; each is weighed by distance, hate by 1 to 2 as the object comes from 500 m
  (`aiNominalDistance`) to 250 m. Hate makes it fight when above `aiHostilityToFire` (0.9) and it has a working
  weapon (`hasWeapon`), watch (close in without firing) when below, and flee when it has no working weapon; fear makes
  it run or flee. A ship **playing dead** (`aiPlayDead`) holds still with its reactor off, acts only on an urge above
  that value, and stays awake for good once it watches, fights, flees or runs. At the pirates' default hostility, an
  undamaged ship whose play-dead value is 0.8 wakes when the player's ship comes within 500 m and fires within about
  444 m; one whose combat capacity is 0.5 or less never wakes for hate (`getCombatCapacity`).
- `factionIndependent` (`ship-ctrl.gd`): a ship whose hits don't change its faction's disposition
  (`applyHostility`, unless `includeIndependents`), which doesn't get to know a ship by overhearing it talk to one of
  its faction (`aiKnow`), and which, held as cargo, keeps its faction when a conversation converts the faction of
  what the ship holds (`convertFactionInCargo`). Set on the derelicts and the ring's diggers
  ([EVENTS.md](EVENTS.md)).

## Fleet

Each owned ship keeps its own config: equipment, *Tuning*, mineral targeting, damage, cargo (`CurrentGame.state.ship`,
the others in `state.garage`), and a crew list (`preferredCrew`), which the game writes only when the crew changes
while that ship is flown (hiring, firing, who dives) and puts aboard when the player switches to it (`CurrentGame.gd`
`validateEmployment`); a ship without one keeps whoever is aboard.

- **Selling** a stored ship (`GARAGE_SELL`, `Dealer.gd` `sell`) pays its value (`ship-ctrl.gd` `getShipValue`) times
  `CurrentGame.shipSellMarkdown` (0.9 in game 1.93.1): the price its entry and the confirmation show (`SystemBuyUI.gd`
  `checkPrice`). *Sell* is disabled on the current ship and on a ship in maintenance (`canBeSold`). The *Equipment*
  screen, by contrast, takes the whole value of the piece it replaces off the new one's price (`Upgrades.gd`
  `updatePricesAndAvailability`).
- **The value** is the hull's price (each scene's `hullPrice`) over an age factor, plus each system's value for its
  condition (see [Repairs](#repairs)), plus the slots the *Equipment* screen prices by their items (`Shipyard.gd`
  `getNumericValueOfConfig`).
- **Age** counts from the ship's build date (`madeTimestamp`). The age factor is 1 + log₂(1 + (age − 1) / 10), capped at
  2: a hull loses half its value by 11 years, and no more after. Inside `ship-ctrl.gd` the build date is read without
  its getter, which keeps it after the model's `startProductionYear` (Godot 3 calls a getter only from outside the
  script), so the year an entry shows can be later than the age priced. Besides the hull's value, age decides only the
  damage a ship gets when the game makes it, the year an entry shows, and the *Dealer*'s NEW ribbon (see
  [Dealer](#dealer)).
- **An entry's ship** is a dummy whose list of systems is made once, at its setup, and never refreshed (`ship-ctrl.gd`
  `getSystems` refreshes only the player's and AI ships), and *Sell* prices by that list. A stored ship's damage doesn't
  change while it is stored, and its parts work out their condition from the saved damage before the list is made
  (thrusters and weapons queue it in their `_ready`, ahead of the ship's `setupShip`; the reactor and the HUD read it
  on demand), so the price is right: in game 1.93.1, measured on used ships made and aged as the *Dealer* makes them
  (ShotRenderer's `used` and `appraise` steps, `_shots/README.md`).
- **The list** is made again (`Dealer.gd` `addShips`, in `Tool.gd`'s physics queue) when the screen opens, after a sale
  or a switch, and every in-game hour. It matches entries to ships by a hash of their config (`CurrentGame.gd`
  `shipHashFromConfig`): an entry whose ship's config is unchanged is put back in its place, and a ship whose config
  changed gets a new entry, made in the same step the old one is dropped. A new entry (`enceladus/SystemBuyUI.tscn`)
  starts transparent (its `modulate`) and appears once its ship is set up (`SystemBuyUI.gd` `checkPrice`): it plays
  `enceladus/Flicker.tscn`'s `show` from a random point of its first second (transparent until 1 s, a flash at 1.3 s,
  normal at 2 s), and at its end `stopUpdating` takes the entry's picture from its ship's viewport. Last, the first
  entry, the current ship, gets the focus (`focus`), which scrolls the list up to it: each button's
  `SmoothScrollTo.gd` asks the list to glide to its entry (`enceladus/ScrollWithAnalog.gd` `scrollTo`), and
  `menu/MoveScrollerToMatchThese.gd` jumps there, for the entries listed when the list last showed or hid (it hooks
  their buttons on its `visibility_changed`). The glide stops at its first frame when the scroll has moved since the
  previous glide, which it takes for the player's hand (`_process`): a sale near the bottom of the list moves it, as
  the list loses a row, so the list stays there; from higher up, the list goes to the top.

## Frozen bodies

Two random events of the rings bring them: groups around a talking beacon ([`DeadBody`](EVENTS.md#deadbody)), and
those around the destroyed habitat ([`DestroyedHabitat`](EVENTS.md#destroyedhabitat)). Each body is one of
`story/body1.tscn`–`body10.tscn`, on `story/body.gd`. A body's transponder is its group's (one random code,
which the beacon shows bare) plus its initials (`body.gd` `getTransponder`); its name is a random crew name. Picking
one up gives the achievement `DISCOVER_FROZEN_BODY`.

## Geologist

The *Geologist* tab's mineral targeting (`hud/SystemMineralList.gd` `updateSystems`) has one row per system of the ship
with `mineralTargetting` (a hardpoint's through its `system`), named as the system:

- Columns: *Minimum Albedo* (`CARGO_UNKNOWN_ALBEDO`, in %), a switch for each mineral of `CurrentGame.mineralPrices`
  (H2O first, as that dictionary lists them), and *Minimum value* (`HUD_MIN_PRICE`, in E$). A system with `onlyMinerals`
  can switch on only `CurrentGame.traceMinerals` (not H2O), and its *Minimum Albedo* is disabled; its *Minimum value* is
  disabled too unless it has `oreValueFilter` on. Both are the same control (`hud/components/PriceLabel.gd`; the
  *Minimum Albedo*'s scene, `PercentLabel.tscn`, only changes its format and range), which, disabled, hides its slider
  and its value, leaving the cell empty (`_setDisabled`).
- The list is a `GridContainer` (a container that lays its children out in a fixed number of columns, leaving out the
  hidden ones, so hiding a cell shifts every cell after it). Its first row is the header: an empty label, a
  `hud/components/MineralLabel.tscn` (a flat button that takes focus) for the *Minimum Albedo* and for each mineral,
  then one titled `HUD_MIN_PRICE`; each system's row follows, its name first. `updateSystems` builds every row anew,
  the old ones freed at the end of the frame (`queue_free`), on the ship's `systemsChanged` and `setup` signals.
- The rows: the HUD (`hud/Hud.gd`: `mineralTargetting`, `onlyMinerals` and `oreValueFilter` all on), the AR-1500 arm
  (`ships/modules/SalvageArm.tscn`: `mineralTargetting`, `pickupOnlyMineralTargets`), the MPI Tug and MLF Haul drone
  plants (`weapons/drone-plant.gd`; not the *OME Maintenance drones*, `weapons/drone-fix-plant.tscn`), the NT Mining
  Companion's cradle (`ships/modules/CargoScoopDock-R.tscn`, which `-L` instances) and the THI cargo containers' docks
  (`ships/modules/StorageContainerDock.tscn`, `StorageContainerDockMono.tscn`, with `onlyMinerals`).
- Each row is the system's `mineralConfig`, `{minerals, minValue, albedo}`, kept in the ship's config at
  `getSlotName("config")`: `hud.config` for the HUD, `weaponSlot.<slot>.config` for a hardpoint's system. A system
  without one makes it with every trace mineral switched on, 0 and 0 (`Hud.gd`, `DockingArm.gd` and `drone-plant.gd`
  `_ready`). So the game saves it with the ship, per row.
- The rule (`ships/ship-ctrl.gd` `isValidMineralTarget(object, config)`, which every system asks with its own row): a
  ship that isn't the player's passes only its AI target (anything, without AI); a row without `minerals` and
  `minValue` passes anything. An identified object (`identifiedObjects`, see below) is refused when its estimated
  value is below `minValue`, except that a value of 0 (the masses known, the value not yet) gets through when the
  object's LIDAR return reaches `albedo` (`lidarResponse` / 4, or 1/4 without one, against `albedo` / 100); then it
  passes when it holds a mineral switched on in `minerals`. An object not identified passes when its LIDAR return
  reaches `albedo`.
- Who asks: the HUD for its info boxes (`Hud.gd` `isValidMineralTarget`, which each `hud/MineralMark.gd` asks about once
  a second, `mineralConfigReexamine`; a "no" shrinks the box, `diminish`, hiding its kg list and price); the arm, for
  each body in its queue (`DockingArm.gd` `isValidTarget`, with `pickupOnlyMineralTargets`); the tug and haul plants,
  for each chunk in reach at each scan (`drone-plant.gd` `scanForTarget`; the USV-GOT recon drone's queue, `droneQueue`,
  comes first and isn't asked); the *NT Mining Companion*'s AI, which wants the chunks passing its cradle's row more the
  more they are worth (`ship-ctrl.gd`, `aiHomeCradle`); and a ship's AI catching a chunk with its haul drones
  (`AI.catch`). The cargo containers' docks don't ask: their row picks which processed ore they take from the ship
  (`DockingArm.gd` `hasMineralEnabled`, in the transfer).

The *Geologist* tab's mineral map (`MineralMapVoronoi`, `hud/components/MineralMap.tscn`; no text of its own), under the
tab's LIDAR picture at the same scale, shows where the mineral picked in the tab's list has been found around the ship,
in that mineral's colour.

- Finds: each chunk that gets an info box (see [Crew stats](#crew-stats), Mineral discovery range) is recorded by the
  ship (`hud/MineralMark.gd` → `ship-ctrl.gd` `addIdentifiedObject`) twice, when the box shows the masses
  (`identifyMinerals`) and when it shows the value (`identifyValue`; both in its `PopIn` animation). It is kept as a
  live object at the chunk's current position while the box lasts (`identifiedObjects`, dropped with the box,
  `AutopilotOverlay.gd` `removeMineralMarker`), and as one past find per mineral in it, at the spot where it was
  recorded (`addMineralHistory`, `mineralHistory`). Each mineral keeps its latest `getMineralHistoryLength` finds, 500
  plus the Mineral discovery range in metres, the oldest overwritten first. The finds live on the ship's node, so every
  dive starts with none; a chunk whose box is dropped can get another and add its finds again. A find's mass is stored
  but unused: every find counts the same.
- Drawing (`MineralMap.gd` `_draw`, every frame while the tab shows), on a viewport of its own: a near-black background
  (`colorBg`, with a trace of red), a blue square for the ship, a square for each live object, green if it holds the
  picked mineral and red if not, and a smaller one for each past find, green for the picked mineral's and red for
  every other mineral's (where squares overlap, the last drawn covers the others). Positions are offsets from the
  ship, not turned with it; the map's shorter side reaches 3.6 km each way (`distance`, `distanceScale`). With no
  mineral picked (`mineralFocus` empty), every square is red.
- Areas (`shader/voronoi.shader` on the `Voronoi` ColorRect over that canvas, with `shader/voronoi.material`): none of
  the squares shows. The shader reads the canvas blurred (its mipmap level `sample`, 2.6) and paints each pixel
  `colorNo` (black) where red outweighs green, `colorYes` (a dark grey, 0.086) where green is at least as strong, and
  `colorEdge` (4, overbright) where that result differs from the next pixel to the right or below. The background's
  trace of red makes empty space count as red. Despite the name it isn't a Voronoi diagram: it is a blurred majority
  of the nearby squares, which merges them into areas that look like cells.
- Colour: `recolor()` sets the ColorRect's `modulate` to the picked mineral's colour
  (`CurrentGame.specificMineralColors`), so the map is black, with a faint fill of that colour where the mineral makes
  up most of the finds nearby and a bright outline around each such area. A mineral is picked by focusing its entry in
  the tab's list (`hud/SystemMineralList.gd` `focusOnMineral` → `mineralFocusChanged` →
  `_on_SystemMineralList_mineralFocusChanged`).

## Hardpoint

An inline hardpoint may be nested (the *ND-LIS Kitsune*'s is `Front/WeaponSlot`, with `registerExternal`, so the game
finds it in the ship's `externalSystems`: see [MPU](#mpu)). A placeholder of `weapons/WeaponSlot.tscn` stores only
the values it overrides (RA-TRTL's and the *Vulture Prospector*'s main hardpoint leaves `slot` to the scene's own,
`main`). A hardpoint the config names nothing for gets its node's `default` when the ship enters the tree:
`SYSTEM_NONE`, nothing, on every model the dealer sells. The *Equipment* screen offers None on every hardpoint, free,
as its default (`enceladus/Upgrades/WeaponSlotUpgrade.tscn`).

## HYBRID

- Spawn and fit: a random event of the rings, [`HybridHunterHuntingPlayer`](EVENTS.md#hybridhunterhuntingplayer).
- Behaviour: its faction's disposition towards the player (`keepsecret` in `Factions.gd`) is mostly curious and partly
  hostile. It first comes close to look at the player's ship. A crew member with one of five agendas (see [EVA](#eva))
  may remark on it (`comms/conversation/HybridEnconters.tscn`: `AGENDA_EX_PIRATE`, `AGENDA_LOOKING_FOR_CHILD`,
  `AGENDA_ANDROID`, `AGENDA_HAS_CAT`, `AGENDA_SINGER`; the `AGENDA_ANDROID` crew member's line,
  `AGENDA_ANDROID_HYBRID_SHIP`, is "This doesn't match any signature I know of."). Once it has looked, it attacks
  with its *MWG* (`ship-ctrl.gd`, the AI's choice of action). It only fires while its hostility, scaled by its own
  combat capacity and by the distance, is above `aiHostilityToFire`, so a damaged one stops firing.
- Destroyed, it leaves its Singularity Core (`story/SingularityCore.tscn`, `story/SingularityCore.gd`; the ship's
  `lifepod`). The core is an oddity: an object the station pays a fixed price for when it comes back as cargo
  (`CurrentGame.isOddity`, `specialPrice`), here 1,000,000 E$ (`ODDITY_SINGULARITY_CORE`, *Research material*).
  While the core floats loose, two gravity areas (`Attractor`, `Repellant`) pull objects in from a few hundred
  metres and push back those that come within 50 to 90 m. The core also puts out 5 MW of EMP (`empPerSecond`) on
  everything within 40 m (`EmpArea`), and plays the game's mystery music. In a cargo hold the pull and push stop,
  but the EMP doesn't (`setInCargoHold`). Taking it in gives the achievement *A touch of Singularity*
  (`ACHIEVEMENT_TOUCH_SINGULARITY`).
- The same core also floats free in another random event of the rings, [`Singularity`](EVENTS.md#singularity).
- The ship has a transponder, so holding it with the arm never adds it to the fleet (`CurrentGame.isShipSalvageable`,
  see [Salvage claim](#salvage-claim)).

## IFF

The slider goes from *Friendly* to *Hostile* (`labels`: 1 *Friendly*, 0 *Auto*, -1 *Hostile*; the slider's value is
negated), one per identified object (`hud/ShipList.gd`). It calls `ship.setIff(target, value)`, which keeps the value in
the player's ship's `iffData`, by the object's hash, in memory only: it is forgotten when the object stops being
identified (`removeIdentifiedShip`). The ship's AI adds it, times `iffWeight` (3), to its support for the object and
takes it from its hostility and fear (`aiGetDispositionTowards`); a turret fires only at ships whose hostility reaches
its `iffRequired` (`ships/modules/PDT.gd`), and the maintenance drones repair only ships whose support is above 0.75,
so *Friendly* makes a damaged ship within their range one of theirs (see [Nanodrones](#nanodrones)). *Auto* changes
nothing.

What the ship makes of an object shows on the astrogator's mark (`hud/ShipMark.gd` `handleIff`, every frame), from h =
max(fear, hostility) − support of `aiGetDispositionTowards`: its hostile marker (`IFF`, filled by the object's combat
capacity) while h is above `iffMin` (0.5), its friendly one (`IFFF`) while h is below −`iffMin`, neither in between.
The slider's label on the *Pilot* tab is tinted from red to green by −h (`hud/components/IffSliderLabel.gd`
`showIff`). The slider at *Hostile* raises h by 6 (its weight taken from support and added to hostility and fear), and
at *Friendly* lowers it by 6: enough for the marker either way, unless the factions' disposition outweighs it.

## Info box

`hud/AutopilotOverlay.gd` `geologistMineralMarkers` makes them, one pass per geologist every half second, for the chunks
within the geologist's range (Mineral discovery range, see [Crew stats](#crew-stats)), at most 200. A box lists each
mineral of the chunk with its kg, from the chunk's composition with the geologist's error, and its value in E$
(`hud/MineralMark.gd`), revealed by its `PopIn` animation. It reads the chunk once, on its first physics frame
(`scanParent`), and keeps those figures. It hides while the chunk is in another ship's hold. It is reduced (`diminish`:
a 16 px square without the list and the value) while the HUD's row of the *Geologist* tab doesn't let the chunk through
(`Hud.gd` `isValidMineralTarget`, which asks `ship-ctrl.gd` `isValidMineralTarget`; see [Geologist](#geologist)), and
full again (`undiminish`) once it does.

Only the geologist's range decides where a box is added: each pass adds one for the ship's priority targets in range
(`getPriorityTargets`) and for one more chunk in range, taken in turn from those without a box (the `unidentified`
group). Nothing takes a box away for distance: it stays, with the chunk's masses in `identifiedObjects`, until the
chunk leaves the scene (`tree_exiting`), goes into the hold (`cargoAdded`), or the 200 boxes are full and the one with
the lowest value goes (`findMineralMarkerToRemove`, `removeMineralMarker`). So the chunks left behind beyond the
geologist's range keep their boxes wherever they drift, on screen or off.

The hold doesn't correct the estimate: going into the ship's hold drops the box and the ship's record of the chunk
(`removeMineralMarker` → `ship-ctrl.gd` `removeIdentifiedObject`) and puts the chunk back in the `unidentified` group,
so a chunk that leaves the hold can get a new box, with a new error. The hold counts each chunk at its real value
(`ship-ctrl.gd` `processEnteringCargoBay`: `CurrentGame.getMarketPrice`, from its composition, water included, into
`estimatedCargoValue`), and the cargo's E$ figure (sensor `cargo.value`), on the HUD's displays and under the processed
cargo list in the OMS's *Geologist* tab, shows that sum plus the stored ore (`getProcessedCargoValue`). The sum is
worked out anew (`evaluateCargoHold`) only when a chunk leaves the hold, so it keeps the value of the water the MPU
strips (see [MPU](#mpu)) until the MPU removes the chunk.

## Insurance

A new game starts with 100,000 E$ of it (`CurrentGame.gd` `initialState`), kept apart from the money
(`state.insurance`, `getInsurance`; `getMoney()` counts it only when asked, `includeInsurance`). *Repairs* pay from it
first: `enceladus/SystemShipRepairUI.gd` charges a fix or a replacement with `changeMoney(-price, true)`, which takes
what the insurance covers and the rest from the money. The *Repairs* screen's header shows it (*Insured for*,
`enceladus/Repairs.tscn`); the screens built on `enceladus/HeaderWithMoney.tscn` keep that row (`Insurence`) hidden.
*Jameson's Insurance*
(`SERVICE_JAMESON`, on `enceladus/ServiceUIInsurance.gd`) adds 100,000 E$ (`insuranceGain`) for 50,000 E$, at most
once every 720 hours (see [Services](#services)).

## Lifepod

Every ship model has one but the Tsukuyomi, the racing drone and the Obonto habitat. Others float alone in the rings,
or are a pirate's bait, in random events ([`LifepodIsFloating`](EVENTS.md#lifepodisfloating),
[`PirateTrap`](EVENTS.md#piratetrap)); a lone one gets a random transponder (`ships/LifepodFeedback.gd`). A pirate's
own lifepod (`ships/LifepodPirate.tscn`) is a bounty (`ODDITY_LIFEPOD_BOUNTY`), which broadcasts no code, as its ship
didn't, but names it when it talks (see [Transponder](#transponder)). It talks to the ship that picks it up
(`comms/conversation/LifepodConversation.tscn`, `DIALOG_LIFEPOD_*`). The ATLAS drone leaves an AI core instead
(`ships/drone/AICore.tscn`, `ODDITY_AICORE`, *Quantum computer retrieval reward*).

## MAD-CERF

Besides the rescue ship (see [Rescue](#rescue), [Salvage claim](#salvage-claim)), random events fly it as the pirates'
abductor, with a fit of their own ([`PirateAbductor`](EVENTS.md#pirateabductor),
[`RescueOperation`](EVENTS.md#rescueoperation)). Its six hardpoints are slots the *Equipment* screen has no entry for:
`left`, `right`, `left3`, `right3`, and two with the slot `right2`, none with `left2` (`ships/MAD-CERF.tscn`). So a fit
gets its `right2` weapon on both of those and its `left2` weapon nowhere: the abductor, which asks for four *ERFMD-17*
mass drivers (`left`, `left2`, `right`, `right2`) and two *MWG* (`left3`, `right3`), mounts four and two.

No player can own one: the Dealer never sells it, it is never a derelict, no conversation hands it over, and the arm
never sees it (see [Arm](#arm)), so a pirate one can't be captured, disabled or not (read in the code, not tried in the
game).

Its two reactors, near either side of the hull, take heat in full from a hit up to 25 m from each (`reactorRadius` 230,
where most ships' reactors have 80, plus `reactorMinRadius` 20: `ships/Reactor.gd` `_on_thermal`), which covers most of
the hull, so a ring storm's arcs readily melt them down ([Reactor](#reactor), [`RingStorm`](EVENTS.md#ringstorm)).

## Mineral Market

- **Prices**: a mineral's price per kg is its base price (`CurrentGame.mineralPrices`, in E$/kg: H2O 0.1, Be 20.5, Fe
  0.9, Pd 2.5, Pt 2.7, V 3.0, W 6.5) times an adjustment (`getMineralPriceAdjustmentAt`): 1, plus the average of 100
  sines (`priceTotals`) times 0.99 (`mineralPriceFluctuationsRange`), plus the player's influence (below). Each
  mineral's sines are drawn from the save's seed (`initializePrices`; `state.seed`, 0 in every new game, the one given
  on the *New Game Options* screen), with periods from about half a minute to a year and amplitudes that grow with the
  period: the slow ones make the price, the fast ones barely show. So the prices are the same in every game with the
  same seed, and set in advance for any date.
- **The day's price**: a slider row (`enceladus/MineralSellSlider.gd`) reads the price when the screen is built and on
  `dayPassed`, `employmentChanged` and `settingsChanged` (`updatePrices`), and every trade until then is at that
  price, buying or selling: there is no spread, and moving the slider doesn't change it. The player's influence is
  kept per day too (`playerInfluenceCache`, cleared on `dayPassed` by `invalidateFutureCache`).
- **Limits**: whole tonnes (`multiplier`, 1,000 kg); the kilograms after the dot stay. The station keeps no stock: the
  slider's maximum is the tonnes the money buys at the day's price plus the tonnes held, at most `maxOre` (10,000 t)
  per mineral (`_onMoneyUpdated`). A move trades the difference from the tonnes held, changes the money and logs the
  trade (`_on_HSlider_value_changed`, `LOG_EVENT_TRADE`).
- **The player's influence** (`getPlayerInfluenceMineralMarketAt`): the trades in the log over the last 180 days
  (`playerInfluenceLookbackDays`). The log merges a day's trades into one entry (`logEvent`), so a day's buying and
  selling of a mineral net out. An entry counts as its kilograms (bought positive, sold negative) times the base price
  over 2,000,000,000 (`playerInfluenceSaleDividor`), clamped to ±5, weighted by its age: nothing when new, the most at
  90 days, nothing again at 180 (1 − √|2 × age / 180 days − 1|). Their sum moves the adjustment, clamped from −1 to
  +0.1: buying raises the price months later, by up to a tenth of the base price, and selling lowers it. The sum of
  their sizes enlarges every sine (`playerMeddlingInfluenceFactor`), up to 81 times, those under an hour the most and
  those over 10 hours the least: the more ore traded, the jumpier the price for months.
- **The chart** (`enceladus/MineralPriceChart.gd`, as the slider row sets it): a point a day (`time`, 24 h), 672 points
  (`steps`), the last 4,608 hours of them (192 days, `lookAhead`) a forecast, the rest the past 480 days. A forecast
  point is the true price blended into the price at the mirrored time (−t, where every sine has the opposite sign) by
  the prediction error, `(Δt / 40 days)² / accuracy` (`CurrentGame.getMineralPricePredictionError`), where accuracy is
  the crew's *Price prediction accuracy* (see [Crew stats](#crew-stats)): 0.1 without a geologist, up to 0.9 at the
  highest talent. Where the error reaches 1 (about 13 days ahead without a geologist, 38 at 0.9), the forecast shows the
  mirrored price alone, which says nothing about the true one; the band drawn around it (`spread`) grows with the error.
- **Time at the station**: the clock runs while the player is there, an in-game second per second
  (`enceladus/Enceladus.gd` `_physics_process`), and jumps with the services that take hours (see [Services](#services):
  a night at a hotel). *Repairs* and new equipment don't move it: they keep the ship in maintenance until a time
  (`CurrentGame.addShipMaintanenceTime`), before which it can't dive (see [Repairs](#repairs)).

## Morale

The crew line-up at the station (`enceladus/CrewFaceOnEnceladus.gd`) shows a happy icon above `moraleLimit` (0.3) and a
sad one below minus that. The dive HUD's crew faces (`hud/CrewFaceOnDive.tscn`) hide both icons.

- Effect: the crew stats use the exponent `1 - morale` on the member's talent and experience (`getCrewStats`). At
  0.5 a talent of 0.5 counts as about 0.71, and at -0.5 as about 0.35. The *Hire* screen's comparison leaves morale
  out (`CrewBio.gd`). Some crew conversations need it inside a range (`maxAgendaMorale` / `minAgendaMorale`,
  `comms/ConversationPlayer.gd`). A crew member asks for a raise (`DIALOG_NEED_RAISE`) only when their morale is 0
  or less and their salary is below the market's (`getExpectedSalaryFrom`). If the player refuses and their morale
  is -0.4 or less, they quit and are fired on the spot (`DIALOG_RAISE_I_QUIT`).
- Drift: every in-game day, morale closes 5 % of the gap to a target (`erodeCrewMorale`, `moraleErodePerDay`), so it
  halves in about two weeks. For the dive crew, from launch to return (transits included), the target is the ship's
  `crewMoraleBonus`: the Eagle-Prospector-VP -0.3, the Eagle-Prospector-Lux 0.4, the *OCP-209* 0.3, other ships 0.
  Everywhere else the target is 0, except during a hotel stay.
- Changes: the station's *Services* screen (`Services.tscn`). A hotel stay sets the target to its `moraleStay` for the
  hours it lasts. Some services also add their `moraleChange` at the end to the crew not on leave: *The Twins* (a bar, 4
  h, once a day) adds 0.1. *Moonview Capsule Hotel* (24 h) sets the target to 0.2. *The Underside Inn* (168 h) sets it
  to 0.2, then adds 0.1. *SkyDome Resort* (72 h) sets it to 0.3, then adds 0.15. Conversations also change morale
  (`adjustGlobalMorale` for the crew aboard, `adjustAgendaMorale` for one member). A round of drinks at a space bar
  (`DIALOG_SPACE_BAR_ROUND_OF_DRINKS`) gives everyone 0.2. Agenda events (see the crew agendas under [EVA](#eva)) give
  or take up to 0.5 from that member, and a refused raise takes 0.2. When the player can't pay a member's wages, which
  are due every 30 days, that member loses 0.05 every in-game hour at the station (`payWages`, called from
  `Enceladus.gd`). At 45 days past due (`baseCrewPatience`) they are fired.

## MPU

All of it is `ships/modules/MineralProcessingUnit.gd`, `_physics_process` but where named: on every physics frame, while
the MPU is `enabled` (the OMS *Mechanic* tab's switch), it works on each chunk in its area (`processing`, kept by its
`body_entered` and `body_exited`; its polygon covers the hold).

- The ratio: its speed, the *Tuning* screen's *Processing speed* (`TUNE_MPU_SPEED`, `getKgps`, from half to one and a
  half times `kgps`), over `kgps`. The *Tuning* screen shows both efficiencies at that speed (`getParameters`): the
  *Remass processing efficiency*, `remassEfficiency`^(2 − ratio), and the *Mineral Processing Efficiency*,
  `mineralEfficiency`^ratio. So a faster MPU makes more remass and keeps less ore.
- Water first: while a chunk's share of water (`fillerContent`) is above 0.05 and it weighs more than 20 kg, the MPU
  strips its water at its speed, drawing power for it (`powerDrawPerKg` × `powerFromRatio`; on less than 90 % of the
  power asked, that frame strips nothing). The water becomes remass at the remass efficiency, of which the tank takes
  what fits (`reactiveMassMax`) and the rest is lost: stripping goes on with the tank full. The remass vent shows
  while less than half gets in. The chunk keeps its ore: its mass drops by the water stripped, and its
  `mineralContent` rises.
- Then the ore: an MPU with `removeChunks` stores the chunk's mass × `mineralContent` × the mineral efficiency of its
  mineral (`ship-ctrl.gd` `addProcessedCargo`), up to that mineral's room (`getProcessedCargoCapacity`) plus the MPU's
  `internalStorage`, vents the rest (the ore vent) and removes the chunk, with the water still in it.
  `addProcessedCargo` is the one way ore comes into a storage: the MPU's, the arm's when it hands over what it holds
  (`ships/modules/DockingArm.gd`) and a habitat's trade (`story/habitat/TradingHub.gd`) all go through it. The full
  cargo alarm's test is the processed cargo list's (`hud/trtl/ProcessedCargoManifest.gd`): a mineral blinks, and the
  alarm sounds once, while its stored ore is at least its room (`getProcessedCargoCapacity`).
- The room: on a ship whose `processedCargoStorageType` is `divided` (most), each mineral has `processedCargoCapacity`
  to itself; `amorphic` (the Cothon-V, the *ND-LIS Kitsune*, the *OCP-209*) shares that much among every mineral, a
  mineral's room being what is free plus what it holds; `mono`, which no ship the dealer sells has, takes one mineral
  at a time.
- The models (their scenes, `ships/modules/MineralProcessingUnit*.tscn`): the *NDMPU* (`SYSTEM_CARGO_MPU`; `kgps` 50,
  mineral 0.7, remass 0.3), the *Rusatom-Antonoff MPU* (`SYSTEM_CARGO_MPUFSO`; 20, 0.4, 0.4), the *Voyager RSLS
  Fabrication Plant* (`SYSTEM_CARGO_MPU_FAB`; 40, 0.5, 0.6, which also prints nanodrone parts and mass driver slugs from
  stored ore, `dronePrintTime`, `bulletPrintTime`), the *Mitsudaya-Starbus MSU* (`SYSTEM_CARGO_MPUSML`; 100, 0.9, and
  no remass: its water is lost) and the *Antonoff Ore Purifier* (see [Antonoff Ore Purifier](#antonoff-ore-purifier)).
- Where it sits: every model a ship can take is in its scene, and the ones its config's `cargo.equipment` doesn't name
  remove themselves (`_ready`). Most are children of the ship; the EIME's *NDMPU*, *Mitsudaya-Starbus MSU* and
  *Voyager RSLS Fabrication Plant* sit on its claws (`ships/EIME.tscn`, `Beak/Claw Right` and `Beak/Claw Left`), with
  `registerExternal`, which puts the one fitted in the ship's `externalSystems`: the game looks for a ship's systems
  there as well as among its children (`ship-ctrl.gd` `getSystemsFiredBy`, `fillInSystems`).
- Ice: an object that scans as H2O and takes energy damage (`getScan`, `applyEnergyDamage`) is melted into remass by
  the damage done to it.

## Nanodrones

- Picking (`scanForTarget`, every `scanEvery`: 1 s for tug, 2 s for haul, `weapons/WeaponSlot.tscn`): first the
  priority queue of the *Obonto USV-GOT* recon drone (`SYSTEM_RD_GUIDING`, the ship's `droneQueue`), then the
  pickable objects within the plant's reach (`DronePickupArea`, 400 m around it, and the *Tuning* range
  `TUNE_RANGE_MIN` / `TUNE_RANGE_MAX`) that pass the plant's own row of the *Geologist* tab (its `mineralConfig`,
  `weaponSlot.<slot>.config`; `ship-ctrl.gd` `isValidMineralTarget`) and that no other system of the ship has taken
  (the ship's target bus, `addSystemTarget` / `isValidSystemTarget`). Tug takes the one with the most
  `mass × speed²`, speed relative to the rings; haul the most `mass × |desired − velocity|² / distance`; both only
  above `minEnergyToTarget`. The bias meant to keep a plant on its target (`currentTargetBias`) never applies:
  `scanForTarget` clears `target` before reading it.
- Work (`_on_DroneLaunchManager_droneHit`): tug drones push the target against its velocity, to a stop relative to
  the rings. Haul drones push it towards the velocity `desiredVelicityFor` wants: towards a gathering spot ahead of
  the excavator (`haulGatherSpot`), slower inside the slow zone (`TUNE_SLOW_ZONE`), away from the hull inside the
  keep-away distance (`TUNE_RANGE_KEEP_AWAY`, from the ship's `haulMinDistance`), and into the excavator once lined
  up with it while it is open (`haulAccurancy`, `getPower() > 0.5`); a ship without an excavator (no "x" system)
  gets them pushing to a stop, as tug drones do. The push per second is `dronesPerSecond × droneTugPower`, so a
  light chunk changes speed faster.
- Flight (`weapons/drones/DroneLaunchManager.gd`): the drones reach the target about 2 × √(distance /
  `acceleration`) after launch, 1.4 s at 100 m and 2.8 s at 400 m, and a plant that changes target throws away the
  drones in flight (`_setTargetNode`).
- **Maintenance drones** (`weapons/drone-fix-plant.tscn`, `repairLimit` 0.65):
  - **Which ship** (`scanForTarget`, every `scanEvery`). They look at the player's ship and every ship within the
    *Tuning* range whose support from the ship's AI is above `suppportFixLimit`, 0.75 (`aiGetDispositionTowards`). IFF
    *Friendly* adds 3, so a damaged ship the player marks *Friendly* becomes one of theirs, a derelict too (see
    [IFF](#iff)). They take the ship whose least-damaged entry above 1 − `repairLimit` (35 %) of its maximum is the
    lowest, measured as damage, not as a share. Their drones then repair every entry of that ship that is above that
    level, down to it.
  - **They hold the ship** on the ship's target bus in every frame they work on it (`_physics_process`:
    `addSystemTarget` while `sanbus` is on, the default, which their scene keeps). Their search never reads the bus, and
    the drones repair whether the hold took or not, so the hold only keeps other systems off that ship. That includes
    the arm ([Arm](#arm)): it ignores the ship, even well inside its reach, until the repair is done, and switching it
    off and on doesn't clear the hold. This is a game bug, reported to its developers. ArmAltTargetSelection works
    around it by turning `sanbus` off on repair plants (MODDING.md [The two ways these mods hook
    in](MODDING.md#the-two-ways-these-mods-hook-in)).

## Notification panel

- Each notice is a 4 s animation of the panel's `AnimationPlayer` (`achievement/Notifications.tscn`: `acquired`,
  `lost`, `inTransit`, `level`, `gone`, `achieved`, `achieved-rare`, `poi`, `establish`, `updated`, `money`), played in
  real time whatever the time scale (`Notifications.gd` `_process`: `playback_speed = 1 / Engine.time_scale`).
- Its handlers, connected in `_ready`, fill in the notice's labels and play it, first waiting for the one playing to
  end (`yield(animation, "animation_finished")`): `_newShip` (`CurrentGame.newShip`, *Acquired*), `_lostShip`
  (`lostShip`, *Catastrophic Craft Failure*), `_transit` (`transit`, *Interlunar Transit Confirmed*), `_levelUp`
  (`levelUp`), `_gone` (`crewGone` and `crewInactive`) and `_achieve` (`Achivements.achivedOffline`, *Achievement
  Unlocked*; none in a game's first `staleAchievementTime` seconds). `_onPoiFound` (`poiDiscovered`) and the money's
  (`moneyChangedBy`, summed up while it shows) queue theirs on the player instead.
- In *Acquired*, the title fades in over the first 0.6 s, and the ship's name from 0.7 s, brightest at 1.3 s.
- The ring scene's panel is in `BulletTimer.tscn` (`NotificationsLayer`). The station's, in `enceladus/Enceladus.tscn`
  (`NotificationLayer`), shows no money notice (`suppresMoney`): the station shows the money itself.
- Leaving the ring brings notices. `ship-ctrl.gd` `escapeTheRing` (the exit) and `Game.gd` `sendHelp` (the rescue) let
  every ship and drone take its leave (`handleExitToEnceladus`): the player's drones send their cargo on (`claimCargo`
  emits `transit`), and the player's ship, unless helpless, salvages the ship the arm holds (`CurrentGame.addShip` emits
  `newShip`; see [Salvage](#salvage)). Both cutscenes end in `Game.gd` `goToEnceladus`, which loads the station and
  drops the ring scene's panel with whatever it still had to show.

## Physics rate

With *Dynamic Temporal Simulation Simplification* on, `Settings.gd` `_process` moves the rate once a second towards the
real frame rate, never below 30. What counts physics frames changes with it: a mass driver pushes its slug frame by
frame for `timeFire` (`weapons/massdriver.gd`), so at 30 its slugs carry more energy; a pulse laser fires at most one
pulse a step; the per-hit floors of roids (`asteroid.gd` `applyKineticDamage`, `hardness`), reactors (`Reactor.gd`
`_on_impact`, `damageLeakThreshold`), thrusters and the arm (`sfx/thruster.gd` and `DockingArm.gd` `_on_impact`,
`damageBentThreshold`; see [Cargo hold](#cargo-hold)) scale with the step. Godot 3 seems to work the step's length
out in 32 bits, which puts 1/60 s a hair over (CombatSimulator's wiki page relies on it for a few figures; not
measured).

## Pilot tab

The tab lists the ship's `identifiedShips` (`hud/ShipList.gd`): by the object's hash, `[transponder, shipName, object,
marked, flags]`, kept by `ships/ship-ctrl.gd` `addIdentifiedShip` and `removeIdentifiedShip`, which emit
`identifiedShipsChanged` when a row comes, goes or changes. Each source of a row sets its own flag, and the row goes
once no flag is left, or when its object enters the cargo hold:
- the LIDAR (flag 1, `hud/LIDAR.gd` `_physics_process`): every object with a transponder a ray hits, unmarked; its flag
  goes `transponderRemovalTime` (60 s of in-game time) after the last hit (`removeOldTransponders`). The rays skip the
  ship's cargo and temporary cargo (`ship-ctrl.gd` `recomputeLidarExclusion`, `lidarPhysicsExclude`), so what the arm
  holds loses this flag after that time, and gets a new row at the first hit once let go;
- the astrogator's marks (flag 2, `hud/ShipMark.gd` `scanTarget`), marked, also for an object with no transponder, which
  the tab shows as UIO. `hud/AutopilotOverlay.gd` `astrogatorTacticalMarkers` marks objects of the `ships`, `tactical`
  and `stations` groups that the LIDAR has seen, within the *Tactical awareness range* (see [Crew stats](#crew-stats)),
  the nearer the likelier (a chance of (1 − distance / range)² at each pass). A mark's flag goes while its object is in
  a cargo hold or dead.

The tab leaves out the ship's temporary cargo, and shows the bearing and distance only for a marked row
(`hud/components/ShipOnOMSBearingDistance.gd` `compute`): the distance in metres rounded up, the bearing in whole
degrees clockwise from the screen's up. The LIDAR also records every object a ray hits, with or without a transponder,
for `seenExpireSeconds` (10 s of in-game time; `LIDAR.gd` `seen`, read with `hasSeen`). An object with no transponder
gets a row only from a mark, so a pirate ship has none until the astrogator marks it, and an oddity in none of the
three groups never has one (the Tesla, the *Serenity torbernite crystal*, the Singularity Core, the icosahedral ice
crystal), nor does a pirate's lifepod or drone until it is marked.

## Point Defence Turret

Each targets hostile ships in its `DefendArea` and roids in its `RockArea`, but nothing of `massLimit` or less, so never
a chunk (`_on_DefendArea_body_entered`), taking the one with the lowest score of angle, distance and threat (the
*NDPT-4205*'s weights are *Tuning* settings, `TUNE_WEIGHT_*`), turning at `rotationPerSecond`. *Tuning*: the
*ONMWG-650*'s Power (`TUNE_EMP_POWER`, more damage and a wider beam) and Water resonance (`TUNE_EMP_RESONANCE`, the
share of its output that heats roids); the *NDPT-4205*'s mass driver power (`TUNE_MASSDRIVER_POWER`, faster and harder
bullets). A hit that carries a roid well past its threshold makes it skip a size class (`asteroid.gd` `obliterating`),
so its chunks come straight from a heavier roid and fly faster: the *ONMWG-650*'s beam never overshoots, the
*NDPT-4205*'s bullets do from just above its lowest power (measured by the drone bench, `_bench\README.md`). On the
*Antonoff-Titan K225*'s middle hardpoints the ONMWG-650s are turned 60° outward (`weapons/WeaponSlot.tscn`
`SYSTEM_PDMWG-L` / `-R`), and their rock areas leave a strip straight ahead that neither covers.

The same script (`ships/modules/PDT.gd`) runs every gimballed mount. A turret turns all the way round (`gimbalLimit`
-1, the script's default): the *ONMWG-650* (`ships/modules/PDT-microwave.tscn`) and the *NDPT-4205* (`PDT-minigun.tscn`,
which the *Equipment* screen offers only from the story flag `hardware.nakamura` 5 on,
`enceladus/Upgrades/WeaponSlotUpgrade.tscn`). The AEMD-14 and the CL-200AP (`act-massdriver.tscn`, `act-laser.tscn`)
turn only `gimbalLimit` degrees either way of their rest, 2. A mount whose target is within `accurancy` of its aim
fires at full power if `autoFire` is on (the *ONMWG-650*), else with `firepower`, what the ship's fire command sets
(`fire`, the trigger). Otherwise, and with no target at all, it fires with `firepower` if `fireWithNoLock` is on (the
AEMD-14 and the CL-200AP, not the turrets), and with no target it turns back to its rest at `rotationPerSecond`,
drawing `powerDraw`, if `returnToDefault` is on (all but the *ONMWG-650*, which stays where it last aimed). A mount with
nothing in range and neither of the two stops its physics frames (`_on_DefendArea_body_exited`). Its rest is the
node's own rotation on its hardpoint: the side versions of the turrets (`-L`, `-R`, which the *Equipment* screen offers
for the left and right hardpoints) are turned outward there, the *ONMWG-650*'s by 60° and the *NDPT-4205*'s by 30°
(`weapons/WeaponSlot.tscn`). The actuation sound plays only in the frames the script turns the pivot itself.

The aim: a mount turns its pivot to the angle from the pivot to its target plus `aimOffset` (the scene's turn of the
weapon, 270° on these mounts), straight at where the target is now (`_physics_process`), and the angle part of its
target choice is the turn to that angle (`score`, weighted by *Targeting criteria: turret movement distance*,
`TUNE_WEIGHT_ANGLE`). *Safety Protocol* (`TUNE_SAFETY`) fires only while the line is clear (`perhapsFire`), and
*Ignore obscured targets* (`TUNE_SAFETY_INVALID`) skips a target whose line isn't (`getTarget`): each traces three rays
from `safetyDistance` out to the weapon's boresight range, along the line to the target and at the boresight's angle
either way (`isSafeToFire`), a first hit on the target counting as clear. A mass driver's round flies straight on in
the frame moving with the ship (see [Weapons](#weapons)), so a target moving compared with the ship is missed by how
far it moves while the round flies. MassDriverLeadAim turns the mass drivers' mounts to where the target will be.

## Reactor

The reactor engages and disengages by itself to hold its target temperature, a *Tuning* setting
(`TUNE_TARGET_TEMPERATURE`). Its damage is listed in the *Mechanic* tab (`hud/SystemList.gd`): *Fuel rods jammed*
(`DAMAGE_RODS`, from hard accelerations: slower to engage and disengage, and the temperature swings), *Reactor leak*
(`DAMAGE_LEAK`) and *Turbine Galling* (`DAMAGE_TURBINE`, from overheating: the turbine needs more heat to make power).
If the reactor stays above its meltdown temperature for a few seconds (`telegraphTimeLimit`, with a growing glow as
warning), it explodes and the ship is lost. For the player's ship, that is game over. The EIME's fusion reactor has
other kinds of damage (coils, coolant, lasers) and no leak.

## Reactor leak

The leak comes from the impact's power divided by the distance squared, counted above a threshold (`Reactor.gd`
`_on_impact`). The spot that was hit becomes a leak point. Used ships start with some leak damage (`ageIfNeeded`). Past
a quarter of its capacity (`damageLeakOffset`), the leak vents remass at random moments. It vents more often the worse
the leak, and more remass the hotter the reactor; it doesn't vent while the reactor is below `leakTemperature`. Each
vent wastes remass, cools the reactor and pushes the ship from the leak point. The leak also lowers the meltdown
temperature (`meltdownTemperature - jamTemperatureAdj * leak`), so an overheating reactor explodes sooner. Leaks matter
most in combat: they are the only way to disable an enemy ship so it can be captured, because a ship that runs out of
remass stops working.

## Repairs

*Replace* costs the piece's `repairReplacementPrice` less what it is still worth, in `repairReplacementTime` hours;
*Fix* costs `repairFixPrice` per step, in `repairFixTime` hours shortened by the crew's mechanics. The hours are the
ship's maintenance, a time stored in that ship's own config (`maintaineceUntil`, `CurrentGame.isShipMaintained`);
fitting equipment adds to it only when the piece replaced was damaged (`ship-ctrl.gd` `getSlotTime`). A ship in
maintenance can't dive (`Enceladus.gd` `shipPassesInspection`; the pre-flight inspection offers a hotel stay until it is
done) or be sold, but the player can switch to another ship of the fleet, while the first one's maintenance runs on.

- **A piece's value** is its `repairReplacementPrice` × (condition / 100)², × 0.8 below 100 % (`ship-ctrl.gd`
  `getSystemPrice`), and its condition is 100 less its worst damage, as a share of that damage's capacity (each
  system's `getStatus`). *Replace* costs that price less the value (`SystemShipRepairUI.gd` `replacementPrice`), so it
  adds to the ship's value exactly what it costs.
- **Fix** halves every damage of the piece (`doFixSystem`, `repairStepAmount`): each click takes half of what is left,
  at the full `repairFixPrice` again, paid from the insurance first (`changeMoney(-price, true)`, see
  [Insurance](#insurance)). A click adds the most value when the worst damage is near 2/3 of its capacity. Its hours are
  `repairFixTime` × 2 / (1 + N), N being the mechanics in the dive crew (`getMechanicMultiplier`): one mechanic leaves
  them as they are, none doubles them.
- **Fix is enabled** only while the piece is under the crew's *Repair limit* (`isFixable`, `getRepairLimit(true)`, see
  [Crew stats](#crew-stats)), none of its damages is past 1.5 times its capacity (`isFubar`, `maxDamageThatCanBeFixed`:
  then it can only be replaced), and replacing would cost more than one click (`shouldBeFixed`).
- **Nothing works from 99.5 % up**: *Replace* is offered only below 99.5 % (`isReplaceable`), and the *Repair limit* is
  at most 99.5 % (`CurrentGame.getRepairLimit`), so a piece at 99.5 % or more stays there. Only a new piece from the
  *Equipment* screen brings it to 100 %, and only on a slot of pieces (see [Equipment](#equipment)).
- **Replace needs money**: cash and insurance together must cover its price (`isReplaceable`), except for a piece
  beyond repair. *Fix* needs none: its price comes from the insurance, then the cash, which can go below zero
  (`CurrentGame.gd` `changeMoney`).
- **Each Fix or Replace** gives the mechanics a quarter of its `repairFixTime` or `repairReplacementTime` as XP
  (`giveXp`), two *Logs* entries (`LOG_EVENT_REPAIR`, the second with the piece's name and price) and an achievement
  (`FIX_PART`, `REPLACE_PART`).

## Rescue

The ship is helpless when it is out of remass (or with no capacitor, `ship-ctrl.gd` `isHelpless`) for longer than
`helplessTimeLimit`, outside a cutscene (`Game.gd` `_process`). The game switches the reactor off, claims the cargo and
plays the `helpless` cutscene: `sendHelp` advances the clock by a random stranded time (up to `strandedTIme`, two weeks)
and spawns a MAD-CERF of the `helper` faction near the ship (the ship counts as `helpless`, so the MAD-CERF goes for it
as it does for a derelict, see [Salvage claim](#salvage-claim); this changes nothing), and `goToEnceladus` ends the dive
at the station. The transit back isn't charged.

## Roid

Five size classes, from 4096 t down to 16 t, each a quarter of the one above, every roid spawned at 0.75 to 1.25 times
its class's mass (`AsteroidSpawner.gd`). Its damage adds up for good (`totalEnergy`): kinetic hits less a floor per hit
(`hardness`, scaled with the physics step, see [Physics rate](#physics-rate)), heat at `energyDamageScale`; EMP does
nothing to it. Once past `splitEnergyThreshold` (`baseEnergyThreshold` times its mass) it splits into two roids of the
next class, the smallest class into chunks; for each further doubling the damage went past, it skips a class
(`obliterating`), so its pieces hold half the ore each time (see [Density](#density)).

## Salvage

Derelicts come from random events of the rings, from the beacons of *Scrapwright Recovery Operations* and from
conversations that give a derelict's spot as a destination: which models, where, how often and in what state, in
[EVENTS.md](EVENTS.md#derelicts). *Scrapwright Recovery Operations* (`SERVICE_SALVAGE_LICENCE`, SRO) is a
subscription on the station's *Services* screen, 300,000 E$ for 30 days (`enceladus/Services.tscn`), while which its
beacons come ([`SalvageCall`](EVENTS.md#salvagecall)). Who gets a derelict: see [Salvage claim](#salvage-claim).

## Salvage claim

What decides who gets a derelict:

- **The rescue ship**: a MAD-CERF of the `helper` faction, which some derelict events bring
  ([`RescueOperation`](EVENTS.md#rescueoperation), [`FlightForRescue`](EVENTS.md#flightforrescue)). It goes for
  `helpless` ships. A powerless one (`powerBalance` at or below 0, as a derelict is with its reactor off and no
  remass) it docks with its clamps (`SYSTEM_DOCKING_CLAMPS`; `ship-ctrl.gd` `AI.dock`), and after
  `aiDockingSecureTime` it leaves (`AI.exit`). Nothing passes to it: the derelict doesn't become its cargo.
- **The derelict's conversation**: if the derelict sees a rescue ship when the conversation opens
  (`mustSeeFaction = "helper"`, tested on the derelict's `getObjectsAIisAwareOf`), a random crew member says one of
  the four `DIALOG_DERELICT_TAKEN_*` lines and the conversation ends, without the offer to send them over. Every
  other branch needs no rescue ship in sight (`cantSeeFaction`). A derelict talks once, so for that one the chance
  is gone.
- **The arm**: a ship the arm holds (`addTemporaryCargo`, which sets its `docked`) counts as taken for the AI
  (`aiIsTaken`), so a rescue ship no longer goes for it. If the arm still holds it when the dive ends at the
  station, it joins the fleet for free when `CurrentGame.isShipSalvageable` says so: abandoned (every derelict),
  of the `pirate` faction, or without a transponder (`ship-ctrl.gd` `handleExitToEnceladus`,
  `CurrentGame.addShip`; the arm's manual says so too, `SYSTEM_SALVAGE_ARM_MANUAL`). A rescue ship nearby doesn't
  prevent it. A `helpless` ship that isn't salvageable pays 10 % of its value instead (`getShipValue`). Nothing
  held is taken when the player's own ship ends the dive helpless (see [Rescue](#rescue)).

## Services

One row per service (`enceladus/ServiceUI.gd`, nested in `enceladus/Services.tscn`), each with its price (`getPrice`:
`flatPrice`, plus `activeMemberPrice` per active crew member and `totalMemberPrice` per crew member not on leave), the
hours it takes (`serviceHours`, which pass at once when it is bought: `advanceTimeBySeconds`), the morale it gives
(`moraleChange`, and `moraleStay` while those hours pass; see [Morale](#morale)) and a cooldown (`cooldownHours`, kept
per save in the UI store as `cooldown.<serviceName>`). A row's *Buy* button is enabled (`checkPrice`, run on every hour,
money change and crew change) when the row costs something, isn't in its cooldown, the money covers its price (or the
row allows debt, `allowDebt`: the capsule hotel) and its story condition holds (`storyLine` between `storyMin` and
`storyMax`); a row whose condition fails is greyed out, or hidden with `storyHide`. Three cost a monthly fee (a 720-hour
cooldown, an hour each): *Jameson's Insurance* (`SERVICE_JAMESON`, 50,000 E\$; see [Insurance](#insurance)), Scrapwright
Recovery Operations (`SERVICE_SALVAGE_LICENCE`, 300,000 E\$: derelicts brought to the rings; see [Salvage](#salvage))
and the simulator's Premium subscription, *Minding Premium Virtual Flight Service* (`SERVICE_SIMULATOR`, 4,000 E\$). The
bar The Twins (`SERVICE_BAR_TWINS`, 300 E$ plus 300 E$ per crew member not on leave, 4 hours, morale +0.1) has a 24-hour
cooldown; the hotels have none, and can be bought again at once.

Three rows are compensations (`enceladus/ServiceUIFactionChange.gd`, at the end of the list): *Local Vilcy Branch*
(`SERVICE_VILCY`, faction `vilcy`), *The Miner's Guild* (`SERVICE_MINERS`, `civilian`) and *Obonto Habitats*
(`SERVICE_OBONTO`, `obonto`), an hour each and no cooldown. Their price (`getPrice`) is the faction's hostility towards
the player times `hostilityPrice` plus its fear times `fearPrice` (each counted only above 0; Vilcy 100,000 and 30,000
E\$, the miners 20,000 and 50,000 E\$, Obonto 60,000 and 100,000 E$), on top of the row's own price, which is none.
Buying one (`buy`) takes both back to 0 (`Factions.adjustFactionDisposition`, see [Faction](#faction)), so the row costs
nothing, and can't be bought, until the faction is hostile or afraid again. *Local Vilcy Branch* can be bought only
until the Big Bad Wolf is destroyed (`storyLine` `vilcy.bbw.destroyed`, `storyMax` 0); then it is greyed out.

## Settings

The `Settings` autoload (`Settings.gd`) holds the defaults in `cfg`, one dictionary per section (`display`, `gameplay`,
`locale`, `audio`, `ui`, `input`, `inputConfig`, `opera`). Its `_ready` loads the file, saves it at once and applies
the settings (`loadFromFile`, `saveToFile`, `applySettings` in physics). `loadFromFile` reads from
`user://settings.cfg` only the keys already in `cfg`, each one's default where the file has none; what else the file
holds stays in its `ConfigFile` and is written back. The `opera` section, the *Asteroid Opera* DLC's, is used only with
the DLC (`hasDlc`); without it, its defaults stand. `saveToFile` writes every section of `cfg`. A missing file is a first
start (`firstBoot`).

The screen (`menu/SettingsLayer.gd`, a popup) applies each change as it is made: each control writes `cfg`, then calls
`applySettings` or only emits `settingsChanged` (`menu/SteamingMode.gd`, the generic switch, which reads its value back
whenever it is shown: *Music Visual Cues*, *Reduce Flickering*, the DLC's switches; `menu/Details.gd`, the generic
slider, which writes `cfg[type][setting]` and calls `applySettings` when moved, reads its value back whenever it is
shown too, and keeps stepping while the D-pad's left or right is held, every `echo` seconds: *Double-press sensitivity*
and the *Details* tab's sliders). Opening it saves the file
(`_on_SettingsPopup_about_to_show`); *Save settings* saves it and closes; *Cancel* and Esc (`ui_cancel`) load the file
again, then `applySettings`, and close. `applySettings` emits `settingsChanged` only when `cfg.hash()` differs from its
own last run, so a switch that only emits it, put back by *Cancel*, gets no signal unless something else changed since,
and what follows it stays as it was until the next one. In a dive, the pause menu (`PauseLayer.gd` `pauseGame`) pauses
the game, and its *Settings* opens the screen over it (`_on_Settings_pressed`).

## Starfield

`sfx/GalaxyBackground.gd` `setup()` decides whether the sky shows, at `_ready` and on every `settingsChanged`: hidden
while `Settings.opera.background` isn't `galaxy` (the *Asteroid Opera* DLC's *Spectacular Background* swaps it for a
nebula, `sfx/NebulaBackground.gd`, on the same rules), else shown only with *Postprocessing* on and *Lights* at 0 or
more (`cfg.display.postprocessing`, `cfg.display.lights`). The *Lights* slider's lowest notch, below 0, also hides every
light and shows the game's classic mode (`easters/ClassicMode.gd`, shown while `lights` is below 0). While shown, `_process` feeds
the shader the camera every frame (`CurrentGame.getCurrentCamera`, or the camera the scene names: the title screen's,
with a zoom influence of its own, `TitleScreen.tscn`), and each copy of the sky draws its stars from a random seed
(`randomizeSeed`).

## Thrusters

The pieces of both slots, the *Reaction Control System* and *Main Propulsion*, run on one script, `sfx/thruster.gd`, and
differ only in their values: those of the piece's scene (`sfx/thruster*.tscn`, `sfx/torch-*.tscn`), then the slot
scene's overrides (`ships/modules/ThrusterSlot.tscn`, `ships/modules/TorchSlot.tscn`), then the script's defaults. No
ship scene changes them (the Eagle Prospectors only place their Z-Axial Pinch torches). The *Equipment* screen sells the
pieces `enceladus/Upgrades.tscn` lists, priced per thruster times the ship's slots of that kind
(`SystemShipUpgradeUI.gd` `getNetPrice`), and marks a piece when the reactors' heat is under its `warnIfThermalBelow`,
or the electric power (the turbines' and any auxiliary supply's) under its `warnIfElectricBelow`, times those slots
(`setColors`).

- **Thrust**: the *Tuning* screen's *Thrust* (`TUNE_THRUSER_THRUST`) shows `thrust / 10` in kN, from `tuneThrustMin` to
  `tuneThrustMax` times that (0.5 to 1.5 unless the piece sets others); its *Relative Wear*
  (`TUNE_PARAMETER_WEAR_RATIO`) is the tuning squared.
- **Propellant**: a firing thruster draws remass on every physics frame (`_physics_process`, `requiredMass`): its thrust
  in kN divided by its exhaust velocity in km/s (`specificImpulse`) is the kg/s at full throttle, the specs' Propellant
  consumption. So thrust per kg/s is the exhaust velocity, at any tuning: tuning changes how fast remass burns, not how
  far it goes. *Choke* multiplies the thrust, the remass and the heat alike (`getChoke`: 0.25 + 0.75 × max(0.1,
  1 − (choke ÷ capacity)²)). With too little remass, the thrust follows the share it got. A frame's remass comes back
  only when the thruster isn't asked to fire at all, so a misfire burns it.
- **Wear** (`DAMAGE_WEAR`): firing adds `throttle × tuning² × choke` wear per second on average (on a share
  `wearChance` of the frames, scaled to match). The condition is 100 less the worst of wear, misalignment and choke,
  each as a share of its capacity (`damageWearCapacity` for wear) times the jury-rig factor
  (`getCrewAdjustedJuryRigFactorForSystem`, see [Crew stats](#crew-stats)). At full throttle a piece loses
  `6000 × tuning² ÷ damageWearCapacity` % per minute to wear, whatever its thrust, and a stronger piece fires for less
  time to give the ship the same ΔV. The game shows no reliability figure: the descriptions' "reliable" follow
  `damageWearCapacity`. An impact that bends a thruster also adds `bending × bendWearRatio` wear, at most a tenth of the
  capacity; a used ship's age gives each thruster the same share of its capacity, whatever the capacity
  (`ageIfNeeded`).
- **Misfires**: on each frame, a firing thruster misfires (no thrust, and it loses its ignition) with chance
  (wear ÷ capacity)², at most `wearPowerMaxChance` (0.95): 1 % at 10 % wear, 9 % at 30 %, 25 % at 50 %. It also
  misfires with chance `(shock − accelerationFailLimit) ÷ accelerationFailScale`, from 0 to 1, `shock` being the ship's
  smoothed acceleration in world units, turning included: by default 400 and 200, from 40 m/s² on and always at
  60 m/s²; the NDSTR, NDVTT and NDNTTR 4,000 and 2,000; the RA-K69V 800 and 400; the ERS-DFMHD-2205 and the Z-Axial
  Pinch 600 (and 200); the BWM-T535 200 (and 200). Only the Z-Axial Pinch needs energy to reignite (`startJolt`).
- **The AGILE's specs** (`SYSTEM_THRUSTER_AGILE_SPECS`) say 40 km/s and 3.0 kg/s, but its scene is the Ion thruster's
  (`thruster-eit.tscn`) with no exhaust velocity of its own: 50 km/s.

The pieces the *Equipment* screen sells, in game 1.93.1: per thruster, with no choke and no jury-rig, each at its
lowest, default and highest tuning, sorted by thrust (so that pieces of about the same thrust sit together). The RA-K69V
is sold only once the story value `ringrace` is 1 or more (`storyFlag`, `storyFlagMin`), and the screen shows only what
the ship can mount.

| Column | Unit | Meaning | Which is better |
|---|---|---|---|
| Tuning | × | The Tuning screen's Thrust, as a multiple of the default: the lowest, the default and the highest it allows | Neither: higher gives more thrust, lower wears less |
| Thrust | kN | Thrust at that tuning | Higher is better |
| Propellant | kg/s | Propellant consumption at full thrust: thrust ÷ exhaust velocity | Lower is better |
| Exhaust | km/s | Exhaust velocity. It is also the fuel efficiency: thrust per kg/s of propellant (kN per kg/s) is the same number, at every tuning | Higher is better |
| Wear capacity | s | `damageWearCapacity`: the seconds of firing at full thrust and default tuning that wear the piece from 100 % to 0 %. At full thrust a piece loses `6000 × tuning² ÷ wear capacity` % per minute; tuning² is the Tuning screen's Relative Wear; jury-rigging multiplies the capacity | Higher is better |

**Reaction Control System**

| System | Tuning | Thrust | Propellant | Exhaust | Wear capacity |
|---|---|--:|--:|--:|--:|
| MAD Luciole 1.2 thruster | max 1.2x | 1,440 | 96 | 15 | 3,600 |
| MAD Luciole 1.2 thruster | default 1x | 1,200 | 80 | 15 | 3,600 |
| MAD Luciole 1.2 thruster | min 0.8x | 960 | 64 | 15 | 3,600 |
| NDSTR thruster | max 1.5x | 900 | 129 | 7 | 72,000 |
| RA-K69V thruster | max 2x | 800 | 66.7 | 12 | 3,600 |
| NDVTT thruster | max 1.5x | 750 | 107 | 7 | 72,000 |
| NDSTR thruster | default 1x | 600 | 85.7 | 7 | 72,000 |
| RA-K44 thruster | max 1.5x | 600 | 40 | 15 | 1,800 |
| MA350HO thruster | max 1.5x | 525 | 21 | 25 | 3,600 |
| NDVTT thruster | default 1x | 500 | 71.4 | 7 | 72,000 |
| RA-K69V thruster | default 1x | 400 | 33.3 | 12 | 3,600 |
| RA-K44 thruster | default 1x | 400 | 26.7 | 15 | 1,800 |
| MA350HO thruster | default 1x | 350 | 14 | 25 | 3,600 |
| ERS-NAGHET 5020 thruster | max 1.5x | 315 | 11.7 | 27 | 4,500 |
| NDSTR thruster | min 0.5x | 300 | 42.9 | 7 | 72,000 |
| RA-K69V thruster | min 0.75x | 300 | 25 | 12 | 3,600 |
| RA-K37 thruster | max 1.5x | 300 | 20 | 15 | 3,600 |
| NDVTT thruster | min 0.5x | 250 | 35.7 | 7 | 72,000 |
| MA150HO thruster | max 1.5x | 225 | 7.5 | 30 | 7,200 |
| ERS-NAGHET 5020 thruster | default 1x | 210 | 7.78 | 27 | 4,500 |
| RA-K44 thruster | min 0.5x | 200 | 13.3 | 15 | 1,800 |
| RA-K37 thruster | default 1x | 200 | 13.3 | 15 | 3,600 |
| Eon Interstellar Ion Thruster | max 1.5x | 180 | 3.6 | 50 | 14,400 |
| Eon Interstellar AGILE Thruster | max 1.5x | 180 | 3.6 | 50 | 14,400 |
| MA350HO thruster | min 0.5x | 175 | 7 | 25 | 3,600 |
| MA150HO thruster | default 1x | 150 | 5 | 30 | 7,200 |
| Eon Interstellar Ion Thruster | default 1x | 120 | 2.4 | 50 | 14,400 |
| Eon Interstellar AGILE Thruster | default 1x | 120 | 2.4 | 50 | 14,400 |
| ERS-NAGHET 5020 thruster | min 0.5x | 105 | 3.89 | 27 | 4,500 |
| RA-K37 thruster | min 0.5x | 100 | 6.67 | 15 | 3,600 |
| MA150HO thruster | min 0.5x | 75 | 2.5 | 30 | 7,200 |
| Eon Interstellar AGILE Thruster | min 0.5x | 60 | 1.2 | 50 | 14,400 |
| Eon Interstellar Ion Thruster | min 0.5x | 60 | 1.2 | 50 | 14,400 |

**Main Propulsion**

| System | Tuning | Thrust | Propellant | Exhaust | Wear capacity |
|---|---|--:|--:|--:|--:|
| MAD Cheval 5.0 engine | max 1.2x | 6,000 | 400 | 15 | 3,600 |
| NDNTTR thruster | max 1.5x | 5,250 | 750 | 7 | 7,200 |
| MAD Cheval 5.0 engine | default 1x | 5,000 | 333 | 15 | 3,600 |
| MAD Cheval 5.0 engine | min 0.8x | 4,000 | 267 | 15 | 3,600 |
| NDNTTR thruster | default 1x | 3,500 | 500 | 7 | 7,200 |
| ERS-DFMHD-2205 engine | max 1.5x | 3,300 | 236 | 14 | 3,600 |
| NDPNTR engine | max 1.5x | 2,250 | 281 | 8 | 3,600 |
| RA-MHFTR-K44 engine | max 1.5x | 2,250 | 125 | 18 | 3,600 |
| ERS-DFMHD-2205 engine | default 1x | 2,200 | 157 | 14 | 3,600 |
| NDNTTR thruster | min 0.5x | 1,750 | 250 | 7 | 7,200 |
| Experimental NPMP engine | max 1.5x | 1,650 | 36.7 | 45 | 900 |
| RA-MHFTR-K44 engine | default 1x | 1,500 | 83.3 | 18 | 3,600 |
| NDPNTR engine | default 1x | 1,500 | 188 | 8 | 3,600 |
| RA-TNTRL-K37 engine | max 1.5x | 1,125 | 75 | 15 | 3,600 |
| ERS-DFMHD-2205 engine | min 0.5x | 1,100 | 78.6 | 14 | 3,600 |
| Experimental NPMP engine | default 1x | 1,100 | 24.4 | 45 | 900 |
| BWM-T535 engine | max 1.5x | 802.5 | 27.7 | 29 | 36,000 |
| Z-Axial Pinch fusion torch | default = max 1x | 800 | 0.64 | 1,250 | 7,200 |
| RA-MHFTR-K44 engine | min 0.5x | 750 | 41.7 | 18 | 3,600 |
| RA-TNTRL-K37 engine | default 1x | 750 | 50 | 15 | 3,600 |
| Experimental NPMP engine | min 0.5x | 550 | 12.2 | 45 | 900 |
| BWM-T535 engine | default 1x | 535 | 18.4 | 29 | 36,000 |
| MA-NMPD42 engine | max 1.5x | 480 | 4.17 | 115 | 360,000 |
| Z-Axial Pinch fusion torch | min 0.5x | 400 | 0.32 | 1,250 | 7,200 |
| NDPNTR engine | min 0.25x | 375 | 46.9 | 8 | 3,600 |
| RA-TNTRL-K37 engine | min 0.5x | 375 | 25 | 15 | 3,600 |
| MA-NMPD42 engine | default 1x | 320 | 2.78 | 115 | 360,000 |
| BWM-T535 engine | min 0.5x | 267.5 | 9.22 | 29 | 36,000 |
| MA-NMPD42 engine | min 0.5x | 160 | 1.39 | 115 | 360,000 |

What stands out:

- Halving the tuning halves the thrust and quarters the wear per minute at full thrust.
- RCS: the NDSTR and NDVTT have the highest wear capacity (72,000 s) and the lowest exhaust velocity (7 km/s); the Eon
  Ion and AGILE the highest exhaust velocity (50 km/s), with 14,400 s, but little thrust (60 to 180 kN); the RA-K44 the
  lowest wear capacity (1,800 s).
- *Main Propulsion*: the MA-NMPD42 has the highest wear capacity by far (360,000 s) and an exhaust velocity of 115 km/s,
  but little thrust (160 to 480 kN); the BWM-T535 is next (36,000 s); the Z-Axial Pinch has 1,250 km/s at 7,200 s; the
  Experimental NPMP the lowest wear capacity (900 s); the NDNTTR and MAD Cheval 5.0, the strongest, have 7,200 and
  3,600 s and low exhaust velocities (7 and 15 km/s).

## Transit

Each way covers the *ΔV for trajectory* (`MAP_DV`) of the *Dive entry point* picked (`DiveTarget.gd` `getPrices`, kept
in `CurrentGame.dvToEnceladus`). The main drives, the ship's thrusters, cover the ΔV in
`CurrentGame.timeDistanceToEnceladus` (12 h), burning the remass the rocket equation gives for the ship's whole mass and
its best thruster's exhaust velocity (`ship-ctrl.gd` `getRemassRequiredForDv`, `getBestThrusterVe`); the xenon drive
covers it in `xenonBurnToEnceladus` (96 h) and burns none.

- Out, at the start of a dive: charged once the ship is set up (`Game.gd` `_ready`: `getInterlunarTransitRemass`,
  `getInterlunarTransitTime`), then the arrival cutscene plays. The xenon drive's *Tuning* setting splits the ΔV
  between the two drives, and the time between their two times, in the same shares; the remass doesn't follow the
  shares, because the rocket equation isn't linear. The dive entry point screen shows that remass as Interlunar
  propellant usage (`HUD_RETURN_FUEL_XENON`) and won't launch without it (`HUD_WARN_PROPELLANT`).
- Back, at the end: charged during the exit cutscene (`Game.gd` `interlunarToEnceladus`), whatever the setting. The
  main drives burn all the remass aboard, up to the *Transit reserve* (`HUD_RETURN_FUEL`: the remass for the whole ΔV
  at the ship's mass then, cargo included), and the xenon drive does the rest. The time is split between the two
  drives' times by the share of the reserve burned (`getTimeRequiredToBurnToEnceladus`, the HUD's *Transit time*,
  `HUD_RETURN_TIME`), so a ship out of remass comes back in the xenon drive's time, never stranded.
- The *K37 TNTRL*'s HUD also shows *Estimated interlunar transit time* and *Interlunar propellant usage*
  (`HUD_RETURN_*_XENON`, `hud/trtl/ShipParams.tscn`): the outbound figures at the ship's current mass, not the trip
  back.

## Transponder

- The game's codes: one of five prefixes, a dash and four digits (`CurrentGame.gd` `getNewTransponder`: `SE1`,
  `JG4`, `ETH`, `MRS`, `BLT`), from a seed. The prefixes read as a place of registry: a crew member reads `SRA-01`
  as "Saturn, Ring A, station 01" (`AGENDA_LOOKING_FOR_SIBLING_TAXI_JOB_HABITATS`). A ship the Shipyard builds gets
  its code through `getTransponder`, which keeps it in the save against the ship's build (`state.transponders`), so
  a ship met again has its old code; the player's first ship gets one on a new game.
- A ship is met again (`getTransponder`'s `new` false: one of the codes stored for its build that isn't active, in
  the scene, just requested or owned, at random) only where the code that builds it asks for one and passes it on:
  some random events, each with its own chance ([EVENTS.md](EVENTS.md)). `Shipyard.gd` `createShipBuildByName` drops
  its `new` and always builds a new ship, so the ring's diggers and every derelict are new, whatever their callers ask
  for. Every other ship the Shipyard builds is new, with a new code; the player's ships hold theirs in their configs.
- A ship keeps its code for good (its config's `transponder`). The game makes the ship's name from it
  (`generateShipNameFromTransponder`, kept in `state.shipNames`) and its captain's and crew's names in comms
  (`getCrewMember`), picks some lines by it, and keeps what it remembers about the ship by it (dispositions,
  encountered ships).
- Codes made from a ship's: its lifepod's is the ship's; a drone's is `<ship>-CC42` (`ClaimOwner.gd`); frozen
  bodies take their group's plus initials. Fixed codes: the stations (`IRRS-*`, the habitats `SRA-01`–`SRA-07`)
  and beacons (`SE1`, `SE1-SG`).
- Pirates broadcast none (`ship-ctrl.gd` `getTransponder` returns "" for faction `pirate`; the LIDAR's tutorial
  sticker, `TUTORIAL_STICKER_LIDAR`, says *NO TRANSPONDER - pirate RUN!*), so the HUD's ship marks, the LIDAR, the
  *Pilot* tab and the brackets of their comms lines show none (UIO; `hud/Hud.gd` `gotMessage`). They still hold a code,
  as every ship the Shipyard builds does, and a comms line's text reads it as it is: `Tool.gd`
  `getTranslationDictionary` sets `origin/transponder` from it, and `origin/shipname` from that, the same for
  `target/`. So a pirate's lifepod, which `vanish` gives the ship's code and faction, names them in its lines
  (`DIALOG_LIFEPOD_*`). The game's developer has called this intentional, in answer to a bug report.

## Tsukuyomi

Its seven turrets are `ships/modules/PDT.tscn` on no hardpoint: two *CL-150*, two *CL-600P* and three *MWG*; its laser
turrets also aim at reactors. The one in the rings is the Big Bad Wolf (faction `vilcy`), which two random events
bring ([`BigBadWolf`](EVENTS.md#bigbadwolf), [`BigBadWolfPatrol`](EVENTS.md#bigbadwolfpatrol)). Each of its three
reactors sets the story flag `vilcy.bbw.destroyed` to 10 as it explodes (`ships/Reactor.gd` `storyFlag`,
`storyFlagValue`), which gives the achievement *Wolf Hunting* (`ACHIEVEMENT_STORY_BBW_DESTROYED`, "Blow up the Big Bad
Wolf"). It has no lifepod.

## Vilcy

Vilcy's ships come in random events of the rings ([EVENTS.md](EVENTS.md#vilcy)). The faction's defaults (`Factions.gd`):
curious towards the player, cautious towards the military, hostile towards pirates, supportive towards the helpless.
Its compensation row, *Local Vilcy Branch*: see [Services](#services).
## Weapons

By family, as CombatSimulator's wiki page explains them:

- mass drivers (`weapons/massdriver.gd`): the *EMD-14* (`SYSTEM_EMD14`), *ERFMD-17* (`SYSTEM_EMD17RF`),
  *MPI Railgun MkI* (`SYSTEM_RAILTOR`), AEMD-14 (`SYSTEM_ACTEMD14`, on a mount of `ships/modules/PDT.gd` that aims it
  within its `gimbalLimit`, `ships/modules/act-massdriver.tscn`) and the *NDPT-4205*'s (see [Point Defence
  Turret](#point-defence-turret)). A shot takes ammunition (`SLOT_AMMO`) and pushes its slug once each physics frame
  while its stage is within `timeFire`, with the tuned thrust (`thrust` × √(power ÷ default)) and the energy it gets,
  recoiling on the ship. Then the slug spawns ahead of the weapon (`velOffsetFactor` × the ship's speed, plus
  `constantSpawnDistanceRange`, plus a random share of `randomSpawnDistanceRange`), with the ship's velocity, along the
  barrel spread by `defocusAngleDegrees` × (the *Warped barrel* share² + `focusMin`); it drifts one physics step, then
  takes the whole push as one impulse, less what *Wear* takes (the wear share⁴, at most 95 %: `chokeCache`;
  `weapons/projectiles/projectile.gd` `lingeringImpulse`). Nothing slows it after: the game has no gravity or damping
  (`project.godot`). *Misalignment* turns the weapon off its mount by a random −1 to 1, drawn when the weapon is
  loaded, times the bend share², at most `maxMissalignment` (`doApplyBend`). Slugs have no lifetime, and the AI aims
  within the boresight's range;
- lasers (`weapons/laser.gd`): the *CL-150* (`SYSTEM_CL150`, a steady beam), the pulse lasers *CL-600P*
  (`SYSTEM_CL600P`) and CL-200AP (`SYSTEM_ACL200P`, aimed as the AEMD-14, `act-laser.tscn`), whose pulses split into
  heat and a kinetic part (`kineticPart`), and a laser turret no ship carries and the station never sells
  (`SYSTEM_PDTL`, `ships/modules/PDT-laser.tscn`, no name text);
- microwave emitters (`weapons/emp.gd`): the *MWG* (`SYSTEM_MWG`) and the *ONMWG-650* turret (`SYSTEM_PDMWG`), their
  output split into heat and EMP by *Water Resonance* (`TUNE_EMP_RESONANCE`; see [EMP](#emp));
- the *SPC Gungnir* (`SYSTEM_SYNCHRO`, `weapons/synchrotron.gd`), charged while the trigger is held, on side mounts
  only. Released, its shot reaches about 6.5 km (`maxDistance`) and splits the charge in four: a quarter as heat, one
  as EMP (see [EMP](#emp)), one as kinetic damage times `kineticDamageScale` (0.025), and one that lingers
  (`lingeringPart`), where the shot lands, up to 6 m into what it hits (`penetration`), as up to five small storms
  (`weapons/projectiles/stormDischarge.tscn`, the storm maker of [`RingStorm`](EVENTS.md#ringstorm) with other
  values), each with at least 56,250 of it (`maxStormCharge`) but the last, so the weakest shots leave three. They
  are added to the scene of the ship that fired (its parent), not to what was hit, so they stay put when that moves
  on. Each works as a ring storm's maker does, smaller: spots within 20 m of where the shot landed, lines up to 75 m
  each way that turn by up to about 6° a second, ends whose centres are more than 2.5 m apart, a corona of 0.5 s, then
  a discharge for up to 2 s, of 125 to 250 MW, in full when those centres are 250 m apart or more, down to 5 % at
  12.5 m or less. A storm's charge drains by 1,250 a second and by the damage its arcs do to each end, and the storm
  ends when it is gone: with nothing to arc between, after 45 s with 56,250 and up to 7.5 min after a full-charge
  shot, of 11,250,000 (`weapons/synchrotron.tscn`; `story/RingStormManager.gd` `_physics_process`; read in the code,
  not tried in the game);
- exhaust weapons, thrusters pointed forward (`sfx/thruster.gd`): the *EINAT Kzinti Lesson MkII* (`SYSTEM_EINAT`), the
  *NANI* (`SYSTEM_NANI`) and the *Tetsuo HMX-2000I* (`SYSTEM_IROH`, which also throws iron taken from the cargo,
  `iron-blob.tscn`); their heat ray is fed by the reactor's heat (`drawThermal`).

A hit does kinetic damage (`applyKineticDamage`: it leaks reactors, see [Reactor leak](#reactor-leak), and chokes and
bends thrusters), heat (`applyEnergyDamage`: it heats reactors towards a meltdown, see [Reactor](#reactor)) or EMP
(`applyEmpDamage`, see [EMP](#emp)); roids take kinetic damage and heat (see [Roid](#roid)).

*Tuning* (each weapon's `getTuneables`, read through the ship's `getTunedValue` every frame the weapon fires, so a new
value applies at once; the game changes it only at the station's *Tuning* screen): a mass driver's, a laser's and a
microwave emitter's power (`TUNE_MASSDRIVER_POWER`, *Mass driver power*; `TUNE_LASER_POWER`,
*Laser Power Supply (average)*, the average for a pulse laser; `TUNE_EMP_POWER`, *Microwave Power*) goes from half to
one and a half times its default (`powerDraw`). The power drawn from the ship follows it; the wear while firing grows
with its square over the default (`powerFactor`, `changeSystemDamage`), so at the top a weapon wears 2.25 times as fast
as at its default; and a mass driver's push, on the slug and back on the ship, grows with its square root (`thrust`). A
pulse laser's *Pulse frequency* (`TUNE_LASER_FREQUENCY`) goes from a quarter to twice its default (`pulsesPerSecond`):
at the same average power, a lower frequency fires fewer, stronger pulses (`frat`, the default over the frequency,
scales each pulse's energy), and a pulse's kinetic share is `kineticPart` × `frat`, at most all of it. The *CL-600P*'s
`kineticPart` is 0.5 (`weapons/laster-pulse.tscn`), so from half its default frequency down its pulses are all kinetic;
the CL-200AP's laser (`SYSTEM_CL200P`, `ships/modules/act-laser.tscn`) has none, so its pulses are only ever heat. A
microwave emitter's *Water Resonance* is the split of its output (see [EMP](#emp)); an exhaust weapon's *Thrust* is a
thruster's (see [Thrusters](#thrusters)); the *SPC Gungnir* has no *Tuning*. WeaponMaxPowerSwitch's switch reads the
powers at their top, the *CL-600P*'s frequency at its lowest and the CL-200AP's at its highest.

## Xenon drive

Its *Tuning* setting, *Interplanetary Xenon transit drive usage* (0–100 %, default 100 %, kept per ship with the rest of
its tuning), is the share of the outbound ΔV it covers (`ship-ctrl.gd` `getXenonBurnRatio`); the main drives cover
the rest. It covers its share in `xenonBurnToEnceladus` and burns no remass. The trip back ignores the setting (see
[Transit](#transit)).
