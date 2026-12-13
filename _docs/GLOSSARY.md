# ΔV: Rings of Saturn mods - glossary

The game's terms as these mods, their READMEs and their code use them. A term's key is its translation key in the game's
`i18n/en.po` (what a Label's `text` holds before translation, and what mods match on); its English text is there, and
written here in italics. Each term says what it is and where it lives in the game. How it works (formulas, figures,
spawn rules, what decides what) is in [GAME.md](GAME.md), in a section of the same name that the term links; what a
random event of the rings brings, and when, is in [EVENTS.md](EVENTS.md), which the term links instead.

## Adrenaline

The game's bullet time. A level from 0 to 1 (`adrenaline` in `BulletTimer.gd`, changed through
`CurrentGame.adrenaline(delta)`) that slows game time (`CurrentGame.targetTimeScale` → `Engine.time_scale`), blurs the
view around the ship and muffles the sound, and drains by itself. The *Adrenaline booster*, the smart camera and the
pilot raise it. Details: [GAME.md](GAME.md#adrenaline).

## Adrenaline booster

`SYSTEM_ADRENALINE_BOOSTER`, `ships/CabinLight.gd`.

*Equipment* the player fires with the `bullet_time` action (`CONTROLS_GAMEPAD_ADRENALINE`) for a burst of adrenaline,
followed by a cooldown (`adrenalineBoost`, `adrenalineCooldown`); fired again during the cooldown, it cuts the burst
short. Switched off in the OMS's *Mechanic* tab, it pushes adrenaline down every frame instead, which also damps bullet
time from the other sources. DiveDisableAdrenalineBooster starts the player's booster switched off at every dive. Its
node, in every ship the player can fly, is also the ship's cabin light (no text of its own in `en.po`): a glow over the
cabin and a spotlight (`lightNode`, a `Light2D` the game's *Lights* setting can hide, `SETTINGS_LIGHTS`), lit while it
has power. WeaponMaxPowerSwitch tints it red while its switch is on.

## Alarm

No text of its own in `en.po`.

The ship's warning sound, each ship model's own (`ship-ctrl.gd` `playerAlert`, its `Noises/Alert`), which `soundAlert`
plays for a few seconds: for a full mineral storage, a gauge or a system in the red, a collision warning.
WeaponMaxPowerSwitch's key plays it to tell which way it switched.

## Alert mark

Not the game's: these mods' own term.

The ` (*)` a mod puts after the text of a station menu entry while something behind it is worth a look, each mod with
its own text for it (`<MOD>_ALERT`, `%s (*)`, whose `%s` is the entry's text). CrewCheapHireNotifier puts it on *Crew*,
and on the tab of the Crew screen worth a look (*Your Crew* or *Hire*), DealerNotifier on *Dealer*, MarketAdvisor on
*Mineral Market*, ServiceNotifier on *Services*.

## Antonoff Ore Purifier

`SYSTEM_CARGO_MPUDRY`; `ships/modules/MineralProcessingUnit_DRY.tscn`, on `MineralProcessingUnit.gd`.

An MPU whose processing area covers the whole hold of the *Antonoff-Titan K225* (`ships/ATK225.tscn` overrides it), and
which only strips the chunks' water into remass. Details: [GAME.md](GAME.md#antonoff-ore-purifier).

## Arm

The *AR-1500 Manipulator* (`SYSTEM_SALVAGE_ARM`, `ships/modules/DockingArm.gd`), the ship's arm that grabs chunks and
brings them to the intake (see MODDING.md [Salvage arm facts](MODDING.md#salvage-arm-facts-for-the-armalt-mods)). It
pulls its target towards its dock slot (`areaDockSlot`), and lets go of one that strays too far from the dock slot or
the arm base. Details: [GAME.md](GAME.md#arm).

## Astrogation

Fast travel.

Travel inside the ring to a known destination, picked in the *Astrogator* tab and started with *PLOT A COURSE*
(`HUD_PLOT_COURSE`; `hud/AstrogatorPanel.gd`, `CurrentGame.fastTravelTo`): the ship speeds up, then jumps to the
destination and brakes in a cutscene, and in-game time passes. The tab's *Use autopilot* switch
(`HUD_ASTROGATION_AUTOPILOT_MATCH`) has the autopilot fly the ship up to speed, nose towards the destination;
AstrogationConditionalAutopilot sets it by the destination picked. Destinations are kept per save
(`CurrentGame.state.astrogation`), each with a deadline, and are lost some time after it. Details:
[GAME.md](GAME.md#astrogation).

## Astrogator

The crew occupation for navigation, and the OMS tab with the map: points of interest (see [Astrogation](#astrogation)),
distances, plotting a course (`HUD_PLOT_COURSE`).

## ATLAS

An autonomous drone that hunts rogue AI; the ship has no name text in `en.po`, and calls itself an *autonomous Edge
Runner* (`DIALOG_ATLAS_BEING_AUDITED_1`). ATLAS stands for the Artificial Threat Location and Apprehension Specialists
(`DIALOG_ATLAS_WHATS_ATLAS_EXPLAIN`). Scene `ships/drone/ATLAS.tscn` (Shipyard model `ATLAS`): faction `ai`, no crew,
two *MWG* emitters (see [EMP](#emp)), no EMP shielding. It comes in a random event of the rings
([`AtlasRandom`](EVENTS.md#atlasrandom)) and asks to audit the player's ship
(`comms/conversation/AtlasConversation.tscn`), turning hostile if refused. Destroyed, it leaves an AI core, an oddity.
Details: [GAME.md](GAME.md#atlas).

## Autopilot

`SLOT_AUTOPILOT`, a slot of the *Equipment* screen, held in the config's `autopilot.type`.

The ship's flight computer (the game's words, `TUNE_FBW_DESC`), which fires the thrusters to fly the heading and
velocity asked of it (`ships/ship-ctrl.gd` `autopilotControl`): the MLF, MA-337, NDCI, EIAA-1337 and ER-42 Autopilots
(`SYSTEM_AUTOPILOT_MK1`, `_MK2`, `_MK3`, `_MK4`, `_RTYPE`) and the *Autopilot dummy plug* (`SYSTEM_AUTOPILOT_NONE`). It
turns to the heading mouse steering sets, no faster than the *Tuning*'s *Autopilot angular velocity limit*
(`TUNE_MAX_ROTATION`), and, with the *Fly-by-wire system* on (`TUNE_FBW`), flies the turn and thrust keys too. How
much a turn holds back its thrust is the *Tuning*'s *Autopilot rotation priority* (`TUNE_ROTATION_PRIORITY`).
ArmAltPullBehavior caps its turns while an arm holds a target. Details: [GAME.md](GAME.md#autopilot).

## Cargo hold

`HUD_CARGO`, *cargo hold*; the cargo bay.

The room inside a ship where the chunks and other bodies it takes in go, the ship's `CargoHoldArea` (an `Area2D` of
the ship's scene, `ships/ship-ctrl.gd` `_on_CargoHoldArea_body_entered`), its walls part of the hull. A body becomes
cargo a moment after it enters it, and until then its hits on the hull can damage the ship; the MPU processes the
chunks in it. ArmAltPullBehavior slows a chunk it feeds to a speed at which such a hit damages nothing. Details:
[GAME.md](GAME.md#cargo-hold).

## Chaos

No text of its own in `en.po`. A value from 0 to 1 for each spot of the rings: the red channel of the ring map
(`ring/ring-map.png`, one pixel per km, depth across and the way around the ring down, wrapping), read by `TheRing.gd`
`getChaosAt`; its blue channel is the density (`getRawDensityAt`). It decides where most random events of the rings can
spawn ([EVENTS.md](EVENTS.md#reading-a-section)), the chunks are purer the more chaos, and the dive entry point's
*Environmental damages fee* (`MAP_FEE_ENVIRONMENT`) grows with it. Details: [GAME.md](GAME.md#chaos).

## Chunk

Mineral chunk, ore chunk.

A loose piece of ore floating in the rings; what the arm grabs, the MPU processes and the HUD's mineral targeting marks.
A `RigidBody2D` with `asteroids/mineral.gd`, one scene per mineral and size (`asteroids/mineral-<mineral>-<n>.tscn`);
`mineral` names its mineral, `composition` its content. Weight: see MODDING.md [Salvage arm
facts](MODDING.md#salvage-arm-facts-for-the-armalt-mods).

## Colorblind mode

`SETTINGS_COLORBLIND_MODE`, *Colorblind mode*: *OFF* (`SETTINGS_MODE_OFF`), then *1* to *4*; `menu/Colorblind.gd`.

A game setting on the *Accessibility* tab of [Settings](#settings), an OptionButton whose entries read *Colorblind
mode: OFF* and *Colorblind mode: 1* to *4*, kept in `Settings.cfg.display.colorblindMode` (0 to 4, off by default). It
recolours the whole screen, the HUD and the mods' colours included. Details: [GAME.md](GAME.md#colorblind-mode).

## Combat capacity

No text of its own in `en.po`.

How fit a ship is to fight, from 0 to 1, from the state of its equipment (`ship-ctrl.gd` `getCombatCapacity`). The AI,
the HUD's ship marks and some random events ([EVENTS.md](EVENTS.md#reading-a-section)) read it. Details:
[GAME.md](GAME.md#combat-capacity).

## Comms line

No text of its own in `en.po`; the OMS keeps its log under `HUD_COMMS`, *Comms*.

The line at the edge of the HUD where a message to the player's ship shows, one at a time, with the speaker's face and,
in brackets, the sender's transponder or a crew member's "Name, Occupation" (`comms/MessageLine.tscn`,
`MessageLine.gd`), added by `hud/Hud.gd` `gotMessage` on `CurrentGame`'s `broadcast` and kept in the OMS's log
(`hud/OMS.gd` `dialogNode`). LidarContactCallout adds its callouts there. Details: [GAME.md](GAME.md#comms-line).

## Control scheme

`SETTINGS_CONTROLS`, *Controls*: *Auto*, *Keyboard + Mouse*, *Gamepad*.

The game setting `Settings.cfg.ui.controller` (*Auto* by default), and what the game's control hints follow,
`Settings.controlScheme`: the setting, or with *Auto* the device last used (`menu/Mouse.gd`), with the
`controlSchemeChaged` signal (the game's spelling) at every change. The mods' Shift badges follow it too. Details:
[GAME.md](GAME.md#control-scheme).

## Crew

`ENCELADUS_CREW`.

The people hired at the station, each with an occupation (`CurrentGame.occupations`: *Pilot*, *Mechanic*, *Geologist*,
*Astrogator*, keys `CREW_OCCUPATION_*`) and a salary; the player is the captain. The dive crew are those aboard.
Passengers (`CREW_OCCUPATION_PASSENGER`, no salary) are listed with the crew. The **Crew screen**
(`enceladus/Crew.tscn`), opened by the station menu's *Crew* entry, has two tabs: *Your Crew* (`ENCELADUS_CREW_CURRENT`,
`enceladus/CurrentCrewManagement.gd`) and the *Hire* screen.

## Crew stats

What the crew is good at, per occupation. Each member has a talent, shown as *Education* (`CREW_EDUCATION`), and an
experience (`CREW_EXPERIENCE`), both from 0 to 1 in their own occupation and shown on their entry as levels
(`CurrentGame.talentLevels`, `experienceLevels`; `enceladus/CrewBio.gd`). The best of each occupation in the dive crew
gives two stats, shown on *Your Crew* (`CurrentGame.getCrewStats`, `deriveStats`): the pilot's *Adrenal slowdown* and
*Course anticipation*, the mechanic's *Jury-rig efficiency* and *Repair limit*, the geologist's
*Price prediction accuracy* and Mineral discovery range, the astrogator's *Tactical awareness range* and
*Coordinate tracking time* (`CREW_STATS_*`). Salaries follow from talent and experience. Details:
[GAME.md](GAME.md#crew-stats).

## Cutscene

A stretch where the game flies the ship and the player has no control, while the ship's `cutscene` flag is on
(`ship-ctrl.gd` `_setCutscene`, which emits `cutscene`). The ring scene has five: the arrival at the start of a dive,
the exit (`ship-ctrl.gd` `escapeTheRing`, then the `exit` animation), the rescue of a helpless ship (out of remass or
power: `helpless`), fast travel inside the ring (`ship-ctrl.gd` `fastTravelTo`, `fasttravel`) and the game over
(`gameover`). Holding `cutscene_ff` (Space, the left mouse button, gamepad buttons 0 and 1; no text of its own in
`en.po`) runs one faster. DiveSkipTransit skips each of the five, the arrival and the exit (the transit) under one
setting, and charges what it would have cost; with the transit not skipped, it plays both at a speed of its own, without
Space; with its *Keep arrival velocity* on, the arrival doesn't play at all, and the ship is handed over unbraked.
Details: [GAME.md](GAME.md#cutscene).

## Dealer

`ENCELADUS_SHIP_MARKET`, `enceladus/Dealer.tscn`.

The station's ship market. Its entries are `enceladus/SystemBuyUI.gd` (the ship-list mods change them); its
*Examine Ship* tab can launch the simulator. The stock is stored nowhere: `CurrentGame.getShipsAvailableForSale` builds
it anew on every call, and only `Dealer.gd` `doAddShips` asks for it. An entry marks a new ship NEW, a ribbon on its
picture (`SystemBuyUI.gd` `checkPrice`), by its age; DealerNotifier's *New* and *Used* follow that mark. Details:
[GAME.md](GAME.md#dealer).

## Density

Roid density; no text of its own in `en.po`.

How many roids a spot of the rings holds, from the ring map's blue and green channels (see [Chaos](#chaos); `TheRing.gd`
`getTargetDensityAt`), filled in ahead of the ship by `AsteroidSpawner.gd` `spawnProperThings`. Chunks come only from
roids breaking. Details: [GAME.md](GAME.md#density).

## Depth

`HUD_DEPTH`, *depth*.

How far into the rings the ship is, in km, from its x coordinate, shown on the HUD (`ship-ctrl.gd` sensor `diveDepth`).
Details: [GAME.md](GAME.md#depth).

## Derelict

An abandoned ship with its reactor off, in the `helpless` faction, which random events of the rings bring
([EVENTS.md](EVENTS.md#derelicts)). It talks once when the player's ship comes close, and a crew member can go over to
restart it (see [EVA](#eva)); or the arm can hold it until the dive ends (see [Salvage](#salvage)). DerelictPatientCrew
has a question of its conversation asked again when no answer comes. Details: [GAME.md](GAME.md#derelict).

## Difficulty

`SETTINGS_DIFFICULTY_0` to `_2`: *Difficulty: Peaceful*, *Difficulty: Balanced*, *Difficulty: Challenging*.

The game setting `Settings.cfg.gameplay.difficulty`, *Balanced* by default, also kept in the save
(`CurrentGame.state.settings.difficulty`). It decides which combat events of the rings may spawn
([EVENTS.md](EVENTS.md#reading-a-section)). Details: [GAME.md](GAME.md#difficulty).

## Dive

Ring dive.

One trip from the station into Saturn's rings to mine, until the ship is back. Started with *Launch Ring Dive*
(`ENCELADUS_RETURN_TO_RING`), at the dive entry point picked before launch (`ENCELADUS_DIVE_TARGET`,
`enceladus/DiveTarget.tscn`); fees, licences, insurance and consumables are paid per dive, and on return the dive's
output is stored or sold.

## Drones

No key of their own; the word is in the *NT Mining Companion*'s description, `SYSTEM_SCOOP_DESC`.

Small craft a ship launches from a cradle, equipment on a hardpoint, each a ship of its own (`ship-ctrl.gd`) with a
transponder made from the ship's by the cradle's `ships/modules/ClaimOwner.gd` (see [Transponder](#transponder)), which
lets it go into the scene. The *THI Cargo Container* and *THI Monocargo Container* (`SYSTEM_EXSTORAGE`, `SYSTEM_EXMONO`;
`ships/drone/StoragePod.tscn`, `StoragePodMono.tscn`) are storage pods that carry processed ore back to the station; the
*NT Mining Companion* (`SYSTEM_SCOOP`, `ships/drone/CargoScoop.tscn`) is a mining drone; the *B8 Claim Beacon*
(`SYSTEM_CLAIM`, `ships/drone/ClaimBeacon.tscn`) holds the player's excavation claim on a spot of the rings. The
*External Impact Absorber* (`SYSTEM_HUNK`, `ships/modules/Hunk.tscn`) hangs in a cradle too, but is a block, with no
transponder. Not drones in this sense: the nanodrones (`SYSTEM_DND_*`, the MPI Tug, MLF Haul and
*OME Maintenance drones*, `weapons/drone-plant.gd`; see [Nanodrones](#nanodrones)), which the drone plant draws and
which aren't objects of their own; and the NPC drones (the racing drone and ATLAS, built by the Shipyard; the drones of
*The Hive* and the mines in some random events, [EVENTS.md](EVENTS.md)). Details: [GAME.md](GAME.md#drones).

## E$

The game's currency.

## EMP

Electromagnetic damage to a ship (`ship-ctrl.gd` `applyEmpDamage`); no key of its own, the word is in *Short Circuit*'s
tooltip (`DAMAGE_SHORT_CIRCUIT_TOOLTIP`, "Caused by EMP damage."). Its main source is the *MWG microwave emitter*
(`SYSTEM_MWG`, `weapons/emp.gd`). A ship's EMP shielding (`empShield`, shown in the *Dealer*'s specs; no key of its own)
comes with the hull and cuts each hit; what gets through upsets the HUD, the lasers and a fission reactor. Details:
[GAME.md](GAME.md#emp).

## Enceladus

Also called **the station**.

*Enceladus Prime station* (`ENCELADUS_*`, `enceladus/`), the home base at Saturn's moon Enceladus. Its menu
(`enceladus/EnceladusMenu.gd`) opens the station's screens on its right (the children of
`enceladus/HidingMarginContainer.gd`). It fades in on every arrival, with its menu disabled meanwhile, and
DiveSkipTransit skips the fade-in. Details: [GAME.md](GAME.md#enceladus).

## Equipment

The parts fitted to a ship (engine, reactor, LIDAR, MPU, arm, *Adrenaline booster*, …), and the station screen where
they are bought and fitted to its hardpoints (`ENCELADUS_SHIP_UPGRADES`, `enceladus/Upgrades.tscn`; also called the
Upgrades screen, after its key and scene). The code calls one piece a system: each has a `SYSTEM_*` key, which its
script holds in `systemName` (`SYSTEM_SALVAGE_ARM`); a few texts say *system* too (the OMS's on/off switch, the trade-in
tip). Details: [GAME.md](GAME.md#equipment).

## EVA

Extravehicular activity.

A crew member in a space suit outside the ship. It has no key of its own; the word is in conversation lines ("Getting
into EVA.", `DIALOG_DERELICT_GO_SURE`). In flight it is only a suited sprite (`ships/modules/EVAflight.tscn`,
`EVAflight.gd`) that some conversation lines fly between the two ships (`evaDirection`); the player can't order one. The
game shows one with derelicts, with some crew agendas (an agenda is a crew member's personal story, `AGENDA_*`), with
Vilcy (faction `vilcy`, bounty hunters), and as scenery at the station. Details: [GAME.md](GAME.md#eva).

## Excavator key

`ship_excavator`; `CONTROLS_GAMEPAD_EXCAVATOR`, *Open Excavator / Grinder*.

The input that opens the ship's excavator or grinder (Enter, the middle mouse button or the gamepad's LT; a double press
holds it open), sent as the command `x` to the systems that answer it (`ship-ctrl.gd` `fireMatching`), the arm too,
which feeds its target in while it is held. Details: [GAME.md](GAME.md#excavator-key).

## Faction

No text of its own in `en.po`.

The side a ship is on, which sets how its AI treats everyone else (`Factions.gd`, an autoload). Ships are `civilian`
(miners; `ship-ctrl.gd`'s default), `pirate`, `helper` (the rescue ships), `vilcy` (bounty hunters), `secret`
(HYBRID), `ai` (ATLAS), `ai.berserk`, `obonto`, `racer`, `racerracing` and `racedrone` (the race), or `player`;
`military`, `mineral` and `asteroid` appear only as what others feel something towards. What one faction feels towards
another is its disposition, five values (`fear`, `curiosity`, `hostility`, `greed`, `support`): the faction's default,
plus the save's adjustments, plus each AI ship's own. CombatSimulator freezes `pirate` for a run. Details:
[GAME.md](GAME.md#faction); what wins and loses each faction's goodwill, and what else each one offers:
[FACTIONS.md](FACTIONS.md).

## Fleet

`ENCELADUS_OWNED_SHIPS`.

The ships the player owns, and the station screen listing them (`enceladus/Owned.tscn`, an instance of `Dealer.tscn`
with the same entries, the current ship first), where the player switches ships (`GARAGE_SWITCH`, `Dealer.gd` `use`) and
sells them (`GARAGE_SELL`). Each owned ship keeps its own config (`CurrentGame.state.ship`, the others in
`state.garage`). The crew itself belongs to the player, not to a ship. Details: [GAME.md](GAME.md#fleet).

## Frozen bodies

Corpses; `ODDITY_DEAD_BODY`, *Evidence gathering reward*.

Dead people floating in the rings, oddities (see [Oddity](#oddity)), on `story/body.gd`, which two random events bring:
in groups around a talking beacon ([`DeadBody`](EVENTS.md#deadbody)), and around the destroyed habitat
([`DestroyedHabitat`](EVENTS.md#destroyedhabitat)). A body's transponder is its group's plus its initials (`body.gd`
`getTransponder`). Details: [GAME.md](GAME.md#frozen-bodies).

## Geologist

The crew occupation for mining, and the OMS tab with the cargo's composition and the mineral targeting
(`hud/SystemMineralList.gd`): one row per system that picks by mineral (the HUD, each arm, each nanodrone plant, the NT
Mining Companion, the cargo containers' docks), with the minerals switched on for it, its *Minimum value*
(`HUD_MIN_PRICE`) and its *Minimum Albedo* (`CARGO_UNKNOWN_ALBEDO`), kept in the system's own `mineralConfig` (the HUD's
is the ship's `hud.config`). The tab's mineral map (`hud/components/MineralMap.gd`) colours the areas around the ship
where the mineral picked in its list has been found. Details: [GAME.md](GAME.md#geologist).

## Habitat

`POI_HABITAT`, *Habitat*; `story/habitat/Habitat.tscn`.

A station of Obonto's in the rings, faction `obonto`, with docking arms and a conversation of its own; six of them,
SRA-02 to SRA-07, each brought by a random event of the rings ([EVENTS.md](EVENTS.md#stations-and-habitats)). SRA-01 is
the destroyed habitat (`story/habitat/DestoryedHabitat.tscn`, `POI_DESTROYED_HABITAT`, *Habitat Wreckage*), with frozen
bodies around it (see [Frozen bodies](#frozen-bodies)).

## Hardpoint

A ship's mount for a piece of equipment: high-stress, low-stress or spinal. Only high-stress ones take the arm. In the
ship's scene each is a `ships/WeaponSlot.gd` node, inline or a placeholder of `weapons/WeaponSlot.tscn`; in the ship's
config, `weaponSlot.<slot>.type` holds what is mounted, and `SYSTEM_NONE` is nothing. Details:
[GAME.md](GAME.md#hardpoint).

## Hire screen

`ENCELADUS_CREW_HIRE`, *Hire*; also the *Hire* list.

The *Crew* screen's tab of the people for hire that day, the `HireableCrew` node of `enceladus/Crew.tscn`
(`enceladus/HireableCrew.gd`), filled from `CurrentGame.getAvailableCrew()` on the first show and every in-game day. One
entry per person (`enceladus/CrewBio.tscn`, `CrewBio.gd`): their skills compared with the crew's, name, occupation,
education, experience, salary, portrait, and a *Hire* button (`CREW_HIRE`, the entry's `hireButton`), disabled while the
player can't pay the salary.

## HUD

The ship's flight display (`hud/Hud.gd`), laid out per ship model in `hud/Display-<model>.tscn`.

## HYBRID

Players call it the dorito.

A ship that matches no known model, with no name text in `en.po`, so the docs name it by its Shipyard model, `HYBRID`.
Scene `ships/HYB-based.tscn`, faction `secret`. It flies with an ordinary transponder and ship name, and can't be hailed
(`hailable`). Its reactor shows a Singularity Core that spins faster the hotter the reactor runs (`ships/Artifact.gd`).
A random event of the rings brings it ([`HybridHunterHuntingPlayer`](EVENTS.md#hybridhunterhuntingplayer)); it looks at
the player's ship, then attacks it with an *MWG*; destroyed, it leaves its Singularity Core, an oddity. Details:
[GAME.md](GAME.md#hybrid).

## IFF

`IFF_AUTO`, `IFF_FRIENDLY`, `IFF_HOSTILE`: *Auto*, *Friendly*, *Hostile*.

The slider beside each object on the OMS *Pilot* tab (`hud/components/IffSliderLabel.gd`), which tells the ship's AI and
turrets to treat it as a friend or a foe, or as its faction says (*Auto*, where it starts). Kept while the object stays
identified, never saved (`ship-ctrl.gd` `setIff`). Details: [GAME.md](GAME.md#iff).

## Info box

No text of its own in `en.po`.

The box the HUD shows by a chunk the crew's geologist has identified, with its minerals in kg and its value
(`hud/MineralMark.gd`); it shrinks to a small square while the HUD's row of the *Geologist* tab doesn't let the chunk
through. Details: [GAME.md](GAME.md#info-box).

## Insurance

`ENCELADUS_INSURED_FOR`, *Insured for*.

Money kept apart from the player's (`CurrentGame.getInsurance`, `state.insurance`) that pays for repairs first.
*Jameson's Insurance* (`SERVICE_JAMESON`), at *Services*, adds to it. Details: [GAME.md](GAME.md#insurance).

## Intake

Where the arm feeds chunks into the ship: a grinder, an excavator or a side bay (see MODDING.md [Salvage arm
facts](MODDING.md#salvage-arm-facts-for-the-armalt-mods)).

## Launch sequence

What the station plays after *Launch Ring Dive* (`ENCELADUS_RETURN_TO_RING`) and the *Dive entry point*
(`ENCELADUS_DIVE_TARGET`): the ship powers up and leaves the dock (`enceladus/Enceladus.gd` `_on_DiveTarget_launch`:
`ExitPlayer`'s `LaunchSequence`, then, once the ship has power, `Autopilot`'s `GoToRing`, which ends in `goToRing()`,
the switch to the ring scene). Esc or `cutscene_ff` cuts it short (`Enceladus.gd` `_physics_process`). The ship flown
there is the station's, thrown away with the scene. DiveSkipTransit cuts the sequence as soon as it starts.

## LIDAR

`HUD_LIDAR`, *Doppler LIDAR*; `hud/LIDAR.gd`.

The HUD's scanner of nearby objects. Its sweep plays a ping (the `Bleep` node) for each strong return, pitched and set
in volume by the distance; a *Tuning* switch (`doBleep`) turns the pings off. What it has seen (`hasSeen`) and the
*Pilot* tab rows it adds: [GAME.md](GAME.md#pilot-tab).

## Lifepod

`ODDITY_LIFEPOD`, *Lifepod rescue reward*.

An escape pod, `ships/Lifepod.tscn`, a ship of its own (`ship-ctrl.gd`) and an oddity (see [Oddity](#oddity)). A ship
whose scene names a `lifepod` leaves one when it explodes (`ship-ctrl.gd` `vanish`), with the ship's transponder,
faction and speed; a pirate ship's is a *Bounty* (`ODDITY_LIFEPOD_BOUNTY`, `ships/LifepodPirate.tscn`). Others float
alone in the rings ([EVENTS.md](EVENTS.md#lifepodisfloating)). Details:
[GAME.md](GAME.md#lifepod).

## MAD-CERF

No name text in `en.po`; CombatSimulator names it, `COMBATSIMULATOR_MODEL_MADCERF`.

A large ship with docking clamps (`SYSTEM_DOCKING_CLAMPS`) and two reactors, scene `ships/MAD-CERF.tscn` (Shipyard model
`MADCERF`). The game flies it as the rescue ship of the `helper` faction (see [Rescue](#rescue) and [Salvage
claim](#salvage-claim)), and as the pirates' abductor in some random events ([EVENTS.md](EVENTS.md)). Details:
[GAME.md](GAME.md#mad-cerf).

## Mechanic

The crew occupation for repairs, and the OMS tab listing the ship's equipment, to switch each piece on and off and fix
it: one row per system (`hud/SystemList.gd`, the list in `hud/OMS.tscn`). WeaponMaxPowerSwitch adds its row first, and
TurretLockableFacing its row last, on a ship with a turret.

## Mineral

What a chunk is made of, named in code by its element symbol (`mineral = "PT"`). Processed ore
(`HUD_CARGO_LIST_PROCESSED`) is what the MPU has extracted; it is sold or stored at the *Mineral Market*.

## Mineral Market

`ENCELADUS_MINERAL_MARKET`, `enceladus/MineralMarket.tscn`.

The station screen where processed ore is sold and bought, one row per mineral (`enceladus/MineralSellSlider.gd`): its
tonnes held, the price for the day, a slider of whole tonnes and a price chart (`enceladus/MineralPriceChart.gd`) with
the past and, as the crew's geologist predicts it, the coming months. Its header shows the player's money. Details:
[GAME.md](GAME.md#mineral-market).

## Morale

Crew happiness.

Each crew member's mood, `morale` in their entry of `CurrentGame.state.crew`, from -0.5 to 0.5 (`changeCrewMorale`
clamps it), 0 for a new hire. It has no text in `en.po` and no number on screen; the crew line-up at the station
(`enceladus/CrewFaceOnEnceladus.gd`) shows a happy or a sad icon. It raises or lowers the member's crew stats, drifts
every day towards a target, and changes with the station's *Services* (the bar, the hotels and other paid services),
conversations and unpaid wages. Details: [GAME.md](GAME.md#morale).

## MPU

`SYSTEM_CARGO_MPU*`, `ships/modules/MineralProcessingUnit.gd`.

The Mineral Processing Unit, which turns the chunks taken in into processed ore and, in most models, their water into
remass. Details: [GAME.md](GAME.md#mpu).

## Nanodrones

The word is in their descriptions, `SYSTEM_DND_TS_DESC`.

Drones a plant on a hardpoint assembles as it launches them (`weapons/drone-plant.gd`, `weapons/drone-plant.tscn`), from
parts in the ship's nanodrone storage (`SYSTEM_DND_1000` and up; `droneWeightKg` each): the *MPI Tug drones*
(`SYSTEM_DND_TS`, `droneFunction` "tug"), the *MLF Haul Drones* (`SYSTEM_DND_HAUL`, "haul") and the
*OME Maintenance drones* (`SYSTEM_DND_FIX`, "repair"). Each plant works on one target at a time, picked by
`scanForTarget`; DroneAltPriorities changes the choice among the eligible objects for the player's tug and haul plants,
and ArmAltTargetSelection stops the maintenance drones holding the ship they repair, which kept the arm off it.
Details: [GAME.md](GAME.md#nanodrones).

## New Game Options

`MENU_NEW_GAME_OPTS`; `menu/NewGamePlus.tscn`, `menu/NewGamePlus.gd`.

The popup the title screen's *New* game opens while the tutorial is off, with the new game's seed and the first ship's
transponder and name (Reroll draws others). *OK* starts a new game with them (`CurrentGame.newGamePlus`); nothing
carries over from another game.

## Notification panel

No text of its own in `en.po`; its notices' titles are the `NOTIFICATION_*` keys, such as `NOTIFICATION_ACQUIRED`,
*Acquired*.

The notices in the middle of the screen's upper half, one at a time, of a ship acquired or lost, a drone's cargo in
transit, a crew member's level-up or leaving, a discovery, an achievement and a change of money
(`achievement/Notifications.tscn`, `Notifications.gd`). The ring scene and the station each have one. DiveSkipTransit
has the station's show what the ring scene's had left to show. Details: [GAME.md](GAME.md#notification-panel).

## Obonto

`SERVICE_OBONTO`, *Obonto Habitats*.

The company that keeps the SRA series of habitats in the rings, *for agricultural and research purposes*
(`SERVICE_OBONTO_DESC`), faction `obonto` (see [Habitat](#habitat)), and its compensation row at *Services* (see
[Services](#services)).

## Oddity

An object worth a reward of its own (`specialPrice`, named by its `specialName`): a lifepod, a frozen body, an AI core
and others. One the arm holds when the dive ends goes into the cargo (`ship-ctrl.gd` `handleExitToEnceladus`) and is
sold for its reward (`CurrentGame.gd` `getMarketPrice`).

## OMS

`HUD_OMS`, `hud/OMS.gd`, `hud/OMS.tscn`.

The *Onboard Maintenance System*, the console opened with `J` in flight. Its tabs are named by the crew occupation keys:
*Mechanic*, *Astrogator*, *Geologist*, *Pilot*. The *Pilot* tab (the pilot screen) lists what the ship has identified
(`hud/ShipList.gd`, the ship's `identifiedShips`): every object with a transponder the LIDAR has swept, and what the
astrogator's marks name (`hud/ShipMark.gd`), each with its name and transponder (UIO for none), a button to hail it
(`HUD_HAIL`), its bearing and distance once marked, and its IFF. Its *Comms* section (`HUD_COMMS`) is the log of the
comms line. Details: [GAME.md](GAME.md#pilot-tab).

## Physics rate

`SETTINGS_FPS`, *Physics Simulation FPS:*.

The physics steps the game runs a second (`Engine.iterations_per_second`), `Settings.cfg.gameplay.fps`: 60 by default,
and the menu offers 30 to 165 (`menu/SettingsLayer.tscn`). With *Dynamic Temporal Simulation Simplification* on
(`SETTINGS_ADAPTIVE_FPS`, `cfg.display.adaptiveFps`, the default), it follows the real frame rate. Weapons and damage
that count physics frames change with it. Details: [GAME.md](GAME.md#physics-rate).

## Point Defence Turret

Players call them PDWs; the name is in the *Tuning* descriptions, `TUNE_SAFETY_DESC`.

A turret that aims and fires a weapon by itself (`ships/modules/PDT.gd`). The player can buy two: the *ONMWG-650*
(`SYSTEM_PDMWG`, `-L`, `-R`; a microwave emitter, `weapons/emp.gd`, firing on its own) and the *NDPT-4205*
(`SYSTEM_PDT`, `-L`, `-R`; a minigun, `weapons/massdriver.gd`, which *Fires on human command only*: while the fire
command is held, `autoFire` false), which the *Equipment* screen offers only after a story event. Each targets hostile
ships and roids, never a chunk. The same script runs the AEMD-14 and the CL-200AP (`SYSTEM_ACTEMD14`, `SYSTEM_ACL200P`),
gimballed weapons that turn only a little (`gimbalLimit`). TurretLockableFacing locks the player's turrets facing where
their hardpoints point; MassDriverLeadAim has every ship's mass drivers on them aim where their target will be.
Details: [GAME.md](GAME.md#point-defence-turret).

## Racing drone

Its scene's `SHIP_DRONE` is a key the game's texts lack; CombatSimulator names it, `COMBATSIMULATOR_MODEL_DRONE`.

The small crewless drone the ring races are flown to chase (faction `racedrone`; [EVENTS.md](EVENTS.md#races)), scene
`ships/drone/Drone.tscn` (Shipyard model `DRONE`), built new (`createShipByName`, age 0). Its reactor is tiny (scaled to
a quarter), with no body for turrets to aim at, and it has no lifepod.

## Random event

No text of its own in `en.po`.

Something the rings bring by chance ahead of the ship: a derelict, pirates, a lifepod, frozen bodies, a habitat, Vilcy,
a race and more. Each is a node of `story/TheRing.tscn` with a `canBeAt` and a `makeAt`, picked by `TheRing.gd`
`getOddityAt` for `AsteroidSpawner.gd`. How they are picked, and every event: [EVENTS.md](EVENTS.md).

## Reactor

`SYSTEM_REACTOR_*`; `ships/Reactor.gd`.

The ship's nuclear reactor, the equipment that makes heat. The turbine (`SYSTEM_TURBINE_*`, equipment for fission ships,
read as the config `turbine.power`) turns that heat into electricity and burns remass to do it (`turbineConsumption`).
With no remass left, it makes no power. The HUD shows the temperature as `HUD_REACTOR_TEMP`, and the
`power_reactor_toggle` action switches the reactor on and off. Too hot for too long, it explodes. The EIME's StarCAT
Stellarator (`SYSTEM_REACTOR_EIME`, `ships/modules/FusionReactor.gd`) is a fusion reactor. Details:
[GAME.md](GAME.md#reactor).

## Reactor leak

`DAMAGE_LEAK`.

Damage to a nuclear reactor from impacts close to it (`Reactor.gd` `_on_impact`). A bad leak vents remass and lowers the
meltdown temperature; it is the only way to disable an enemy ship so it can be captured. Details:
[GAME.md](GAME.md#reactor-leak).

## Remass

Reaction mass, the ship's propellant (`HUD_FUEL`, shown as *propellant*).

## Repairs

`ENCELADUS_SHIP_REPAIRS`, `enceladus/Repairs.gd`.

The station screen that fixes the current ship's damaged equipment for E$ and in-game hours
(`enceladus/SystemShipRepairUI.gd`), with *Replace* or *Fix*. The hours are the ship's maintenance
(`CurrentGame.isShipMaintained`), during which it can't dive or be sold. ShipRepairAdvisor adds a row at its bottom,
with its *Repair* and *Park* buttons. Details: [GAME.md](GAME.md#repairs).

## Rescue

How a dive ends when the player's ship is helpless, out of remass or power for a while (`ship-ctrl.gd` `isHelpless`,
`Game.gd` `_process`): the `helpless` cutscene, in which the clock jumps ahead and a MAD-CERF comes, then the station.
DiveSkipTransit skips the cutscene, charging only its in-game time. Details: [GAME.md](GAME.md#rescue).

## Ring scene

The scene of a dive in the rings (`Game.tscn`, `Game.gd`), loaded from the station by `goToRing()` and left for the
station by `goToEnceladus()`, or for the title screen after a game over. It holds the player's ship, the asteroid field
(`AsteroidField.tscn`, whose `AsteroidSpawner.gd` also moves the in-game time on every frame) and the title cards of its
cutscenes.

## Roid

An asteroid (`asteroids/asteroid.gd`, a `RigidBody2D`), the rocks that fill the rings; the game's own texts say *roids*
too. Five size classes; a roid's damage adds up until it splits into smaller roids, the smallest class into chunks.
Details: [GAME.md](GAME.md#roid).

## Salvage

`POI_SALVAGE`, *Salvage: {0}*; the `ACHIEVEMENT_SALVAGE_*` achievements, *Recover a derelict ship*.

Taking a derelict into the fleet, by holding it with the arm until the dive ends at the station or by sending a crew
member over to restart it (see [Salvage claim](#salvage-claim)). Only some models are ever derelicts; pirate ships are
salvageable too (`CurrentGame.isShipSalvageable`), but only once disabled in combat. Derelicts come from random events
of the rings, from the *Scrapwright Recovery Operations* subscription (`SERVICE_SALVAGE_LICENCE`) and from some
conversations ([EVENTS.md](EVENTS.md#derelicts)). Details: [GAME.md](GAME.md#salvage).

## Salvage claim

A phrase from one derelict line, "…with that rescue ship on our back, they'll file for a salvage claim anyway."
(`DIALOG_DERELICT_TAKEN_4`), not a mechanic: the game records no claim on a derelict. A rescue ship in sight when the
derelict talks ends the conversation; a ship the arm holds when the dive ends at the station joins the fleet if it is
salvageable (`ship-ctrl.gd` `handleExitToEnceladus`, `CurrentGame.isShipSalvageable`). Details:
[GAME.md](GAME.md#salvage-claim).

## Services

`ENCELADUS_SERVICES`, `enceladus/Services.tscn`.

The station screen of paid services, one row each (`enceladus/ServiceUI.gd`, its `serviceName` the service's key): a bar
(*The Twins*, `SERVICE_BAR_TWINS`) and four hotels (`SERVICE_HOTEL_*`), which take in-game hours and lift the crew's
morale, and monthly ones such as *Jameson's Insurance* (`SERVICE_JAMESON`, see [Insurance](#insurance)) and Scrapwright
Recovery Operations (`SERVICE_SALVAGE_LICENCE`, see [Salvage](#salvage)). Some can't be bought again for a while: those
with a cooldown (`cooldownHours`: *The Twins* and the monthly ones), and the compensation rows
(`enceladus/ServiceUIFactionChange.gd`: *Local Vilcy Branch*, *The Miner's Guild* and *Obonto Habitats*), which pay off
a faction's hostility and fear towards the player and cost nothing until it holds a grudge again. ServiceNotifier marks
the station menu's *Services* entry while one of those can be bought again, whether or not the player has the money.
Details: [GAME.md](GAME.md#services).

## Settings

`MENU_SETTINGS`, *Settings*; `menu/SettingsLayer.tscn`, `menu/SettingsLayer.gd`; the `Settings` autoload, `Settings.gd`.

The game's settings screen, which *Settings* opens on the title screen and in the pause menu (`PauseLayer.tscn`, Esc in
a dive or at the station), with four tabs: *Settings*, *Controls*, *Details* and *Accessibility* (`MENU_SETTINGS`,
`SETTINGS_CONTROLS`, `SETTINGS_GRAPHICS`, `SETTINGS_ACCESSIBILITY`), and *Save settings* and *Cancel* at the bottom of
each. The `Settings` autoload keeps them, game-wide, for every save game: `cfg`, one dictionary per section, in
`user://settings.cfg`. HideStarfield adds its switch to the *Accessibility* tab, and LidarLouderPing its slider, each
with its entry in `cfg`. Details:
[GAME.md](GAME.md#settings).

## Shift badge

Not the game's: these mods' own term.

The small framed *Shift* beside a station menu entry, or on the simulator's button, MarketAdvisor's *Trade* button or
ShipRepairAdvisor's *Repair* button, whose Shift+Click opens a mod's settings or dialog (`Badge.gd`); it reads
`PAD_TEXT`, the gamepad twin, while the control scheme is the gamepad, and its tooltip says how, in either form: on
hover, and with a gamepad while the entry or button is highlighted. CombatSimulator, CrewCheapHireNotifier,
DealerNotifier, DiveSkipTransit, MarketAdvisor, ServiceNotifier and ShipRepairAdvisor have one.

## Ship models

The kinds of ship, each with a key in `Shipyard.ships` (`TRTL`, `PROSPECTOR-VP`, …), a scene (`ships/RA-TRTL.tscn`) and
the translation key of its name in the ship's `shipName` (`SHIP_TRTL`). The *Dealer* shows the names: *K37 TNTRL*,
*Eagle Prospector*, *Vulture Prospector*, EIME (*Eon Interstellar Model E*), *OCP-209*, the Cothons, the
*ND-LIS Kitsune*, …. These docs also name some by their scenes: the Eagle-Prospector-VP (the VP) is the
*Vulture Prospector*, the Eagle-Prospector-Lux the *Peacock Prospector*.

- A **series** is a base model and its variants, as `Shipyard.gd` `configAlias` folds each variant into its base model
  (`getShipAlias`); a variant's `baseShipName` is its base's name. In game 1.93.1: *K37 TNTRL* (*KX37 TNTRL*,
  *Runasimi KR37 TNTRL*, *KTA24 TNTRL*, *K44 MHFTR Prototype*), *Eagle Prospector* (*Vulture Prospector*,
  *Peacock Prospector*, *Pelican Prospector*), *Cothon-212* (*Cothon-211 "Chonker"*, *Cothon-213 "Triplet"*,
  *Cothon-217 "Bender"*), *Antonoff-Titan K225* (*Antonoff-Titan K225-BB*, *Antonoff-Titan K225 (modified)*); the other
  models are alone in theirs. Which models the dealer offers: see [Dealer](#dealer).

## Simulator

MVFS; `ENCELADUS_LAUNCH_VR`, `enceladus/Simulator/`.

The *Minding Virtual Flight Service*, the station's flight simulator for trying a ship as fitted; launched from its
button (`LaunchVRButton.tscn`, with the `jury_rig` action, J or the gamepad's Back, as its shortcut) on the *Tuning*
screen, the *Equipment* screen's *User Manual* tab and the *Examine Ship* tab of the *Dealer* and of *Fleet*. A Premium
subscription (`SERVICE_SIMULATOR`) adds a simulated ring scenario. Shift+Click on the button, or Shift plus its key, or
their gamepad twins (see [Shift badge](#shift-badge)), opens CombatSimulator's combat simulation instead.

## Smart camera

`SETTINGS_SMART_CAMERA`, *Smart camera*.

The default of the game's four camera settings, with *Direct camera*, *Smoothed camera* and *Fixed camera*
(`SETTINGS_STUPID_CAMERA`, `SETTINGS_SMOOTH_CAMERA`, `SETTINGS_FIXED_CAMERA`; `menu/SmartCamera.gd`,
`Settings.cfg.display`): the camera follows the action and zooms by itself, and, as *Smoothed camera* does too, raises
adrenaline when something closes in fast (`ships/camera.gd`). Details: [GAME.md](GAME.md#adrenaline).

## Starfield

The starry sky; no text of its own in `en.po` (the *Asteroid Opera* DLC's choice of background calls it
*Realistic Background*, `SETTING_OPERA_BACKGROUND_REAL`).

A full-screen shader behind the rocks (`sfx/GalaxyBackground.tscn`, `GalaxyBackground.gd`, `shader/galaxy.shader`),
part of the asteroid field (`AsteroidField.tscn`), so it shows in the ring scene, on the title screen, in the credits
and in the screensaver. Some of the game's settings hide it (see [Settings](#settings)); HideStarfield hides it with a
switch of its own. Details: [GAME.md](GAME.md#starfield).

## Thrusters

No key of their own; the word is in the pieces' names, `SYSTEM_THRUSTER_*`.

The equipment that moves the ship by burning remass, in two slots of the *Equipment* screen: the
*Reaction Control System* (`SLOT_RCS`, slot `propulsion.rcs`, `ships/modules/ThrusterSlot.tscn`), the RCS, small
thrusters that turn and nudge the ship, and *Main Propulsion* (`SLOT_TORCH`, slot `propulsion.main`,
`ships/modules/TorchSlot.tscn`), the torches (`SYSTEM_MAIN_ENGINE_*`) that push it forward. Every piece runs on
`sfx/thruster.gd`, and the *Tuning* screen sets each one's thrust. Firing wears them (`DAMAGE_WEAR`), and a worn
thruster misfires. Details: [GAME.md](GAME.md#thrusters).

## Title card

No key of its own; the arrival's shows `CUTSCENE_RINGS_OF_SATURN`, *The Rings of Saturn*.

The titles a cutscene of the ring scene shows over the view, on `Game.tscn`'s `TitleAnimPlayer` (`intro`, `exit`,
`fasttravel`, `gameover`, `helpless`). Details: [GAME.md](GAME.md#cutscene).

## Transit

The interlunar trip between the station and the rings, which costs remass and in-game time each way and isn't flown: the
main drives (the ship's thrusters, which burn remass) and the xenon drive share each way's ΔV, the *ΔV for trajectory*
(`MAP_DV`) of the *Dive entry point* picked. Details: [GAME.md](GAME.md#transit).

## Transit reserve

`HUD_RETURN_FUEL`, the HUD's sensor `return.fuel` (`ships/ship-ctrl.gd` `sensorGet`, `getRemassRequiredForDv`).

The remass the main drives would burn for the whole [Transit](#transit) back to the station, at the ship's mass then,
cargo included, as the HUD shows it. Details: [GAME.md](GAME.md#transit).

## Transponder

No key of its own; the word is in many lines, `{origin/transponder}`.

The code a ship or object broadcasts. The *Dealer* and *Fleet* show it as Registration, and the HUD's ship marks, the
LIDAR's labels, the OMS *Pilot* tab, comms, the dive's title card and the save slots show it too. The game makes codes
in `CurrentGame.gd` (`getNewTransponder`, `getTransponder`); a ship keeps its code for good, and the game keys the
ship's name and what it remembers about the ship on it. Pirates broadcast none. TransponderAltCodes makes new codes say
what carries them. Details: [GAME.md](GAME.md#transponder).

## Tsukuyomi

No name text in `en.po` for the model, which the game's lines call a *Tsukuyomi-class frigate*,
`DIALOG_VILCY_BBW_ITS_BBW`; CombatSimulator names it, `COMBATSIMULATOR_MODEL_TSUKUYOMI`.

Scene `ships/Tsukuyomi.tscn` (Shipyard model `TSUKUYOMI`), a frigate with three large reactors, no hardpoints and seven
turrets of its own. The one in the rings is the **Big Bad Wolf**, Vilcy's mobile headquarters (its `customName`,
transponder `SE1-BBW1`; [EVENTS.md](EVENTS.md#bigbadwolf)). Details: [GAME.md](GAME.md#tsukuyomi).

## Tuning

`ENCELADUS_SHIP_TUNING`, `enceladus/Tuning.tscn`.

The station screen with the settings of each piece of the current ship's equipment, registered by its script with
`registerSubsystem` and saved with the game (see MODDING.md [Conventions](MODDING.md#conventions)).

## UIO

No key in `en.po`: the `placeholder` of `hud/components/ShipOnOMSLabel.tscn`.

What the OMS *Pilot* tab shows in place of a transponder for an object with none (a pirate ship the astrogator has
marked; `ShipOnOMSLabel.gd` `set_text`). LidarContactCallout's callouts use it too.

## Vilcy

`SERVICE_VILCY`, *Local Vilcy Branch*.

*an organized bounty hunter group* (`SERVICE_VILCY_DESC`), faction `vilcy`, hostile to pirates. Its ships come in random
events of the rings ([EVENTS.md](EVENTS.md#vilcy)) and hail a player with an ex-pirate in the crew (see [EVA](#eva));
its headquarters is the Big Bad Wolf (see [Tsukuyomi](#tsukuyomi)). *Local Vilcy Branch*, at *Services*, pays off its
grudges (see [Services](#services)). Details: [GAME.md](GAME.md#vilcy).

## Weapons

No key of their own.

The equipment that fires, mounted on a hardpoint (`weapons/WeaponSlot.tscn` names each system's scene;
`enceladus/Upgrades/WeaponSlotUpgrade.tscn` holds the *Equipment* screen's offers and prices), in five families: mass
drivers (`weapons/massdriver.gd`), lasers (`weapons/laser.gd`), microwave emitters (`weapons/emp.gd`), the *SPC Gungnir*
(`SYSTEM_SYNCHRO`, `weapons/synchrotron.gd`) and exhaust weapons, thrusters pointed forward (`sfx/thruster.gd`). A hit
does kinetic damage, heat or EMP. A hardpoint fires its weapon with the power it is given (`ships/WeaponSlot.gd`
`fire`), 0 while the hardpoint is switched off; CombatSimulator's *Disabled weapons* passes 0 the same way. A weapon's
power, and a pulse laser's *Pulse frequency*, are *Tuning* settings, which WeaponMaxPowerSwitch's switch sets to their
ends during a dive. Details: [GAME.md](GAME.md#weapons).

## Xenon drive

The low-thrust, economical drive every ship has for transit, which burns no remass (the game keeps no stock of xenon).
Its *Tuning* setting, *Interplanetary Xenon transit drive usage* (`TUNE_XENON_BURN`, a HUD built-in: `hud/Hud.gd`
`getTuneables`), sets its share of the trip out. Details: [GAME.md](GAME.md#xenon-drive).
