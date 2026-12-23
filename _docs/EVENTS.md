# ΔV: Rings of Saturn mods - random events

**SPOILER WARNING: this file gives away every random event of the rings, the rare and story ones included, what each
one hides and how it ends.**

The random events of the rings, the things they bring ahead of the ship by chance: when and where each one spawns,
what it brings, what happens and how it ends. This is the one place for them: [GAME.md](GAME.md) and
[GLOSSARY.md](GLOSSARY.md) link here for anything about an event, and keep only how a thing works once it is there (a
ship, a conversation, an oddity's price), which the sections below link. Each event is named as its node in the game's
`story/TheRing.tscn`. Like the rest of the docs, this file cites game behaviour with the game file and function it
comes from, checked in the newest decompiled game (game 1.93.1; MODDING.md
[Folders outside the repo](MODDING.md#folders-outside-the-repo)), and quotes only the base game's values. What was read
in the code but not tried in the game says so. A game update can change what it says.

## How events are picked

The playlist is every child of `story/TheRing.tscn` that has both a `makeAt` and a `canBeAt`: all 97 below. It is
shuffled at the start of each round and gone through in order (`TheRing.gd` `getNextOnPlaylist`).
`AsteroidSpawner.gd` `spawnProperThings` asks `TheRing.gd` `getOddityAt` about one spot ahead of the ship at a time, and
fills the spot with roids when it gets nothing. It returns, in this order:

1. nothing, for a second after something spawned (`respawnCounter`);
2. a spawn something asked for (`requestOdditySpawn`);
3. the event of a destination the spot is within 1.8 km of (`CurrentGame.getEventNear`, `eventNearRadius`), whatever
   its `canBeAt`, unless that event is already in the scene; a destination meant for one use (`empheral`) is forgotten
   as it spawns;
4. another try at an event that didn't make it into the scene, within 20 km of where it was made
   (`unspawnedOddities`, `unspawnedOddityMaxDistance`);
5. once `oddityCounter` is past `odditiesEvery` (450 in `Game.tscn`; 600 is the script's own), on a spot deeper than
   the edge limit and under 3000 km along the ring: the next events of the playlist, at most one round of them, until
   one whose `canBeAt` holds there and which isn't already in the scene (`isNearbyEvent`); its `makeAt` builds it;
6. else, short of the edge limit, a digger every `diggerEvery` (45 in `Game.tscn`) while none is in the scene
   (`oddityDigger`): a mining *K37 TNTRL*, or one time in ten an *Eagle Prospector*, of the `civilian` faction,
   independent of it (`factionIndependent`), a random used build, always a new ship (`Shipyard.gd`
   `createShipBuildByName` drops the `new` it is given; GAME.md [Transponder](GAME.md#transponder)).

- **The spot.** The spot asked about lies 2.4 to 3.8 km from the ship, mostly ahead along its velocity, and farther, up
  to 8 km, after spots where an event couldn't be placed (`AsteroidSpawner.gd` `odditySpawnRadiusMin`,
  `odditySpawnRadiusMax`, `odditySpawnRadiusSafemax`). An event made of several objects (its `makeAt` returns a list)
  has them scattered at random over a square centred on the spot, each up to 60 m times the square root of their
  number (8 at most) from it along each axis (`spawnOdditites`, `multiOdditySpawnRadius`, `multiOddityMax`,
  `spawnByBlueprint`): about one object to every 120 m by 120 m, so 9 objects over a square 360 m across. What an event
  asks for later (`requestOdditySpawn`) appears at the next such spot, not where the event is.
- **The count.** `oddityCounter` counts in-game seconds while the tutorial's basics are done (`tutorial.basic` at 10 or
  more) and the ship isn't in a cutscene or astrogating away, and starts again at a time jump and whenever an event or
  a digger enters the scene (`_gameTimeProcess`, `oddityConfirmed`, `diggerConfirmed`): it runs for the whole ring, not
  per spot.
- **The edge limit** is 4 km of the ring map (3 km on the HUD's depth, see GAME.md [Depth](GAME.md#depth)) at the
  start of a game, and shrinks to nothing over 300 in-game days (`getEdgelimit`, `edgePerIngameDay`). Step 5 also asks
  for a spot under 3000 km along the ring (`pos.y < edgeLimit.y`), where every dive starts (`DiveTarget.gd`
  `vectorToMap`); the limit was probably meant for depth, where the forced return already stops the ship (read in the
  code, not tried in the game).
- **Ships around.** A test meant to keep events away while two ships are in the scene (`suppressEventIfShips`)
  compares `testSpecificStoryElement` with `""`, but `Game.tscn` leaves it null, so it never passes (read in the code,
  not tried in the game). `testSpecificStoryElement` itself is a debugging setting that makes the playlist pick one
  event, wherever it is.
- **In the scene.** What an event built counts as in the scene (`addNearbyOddity`) until it has left the tree, or the
  ship is more than 30 km from where it spawned (`nearbyOddityDistanceLimit`, `clearNearbyAwayFrom`).
- **Destinations.** An event can also come at a destination of the *Astrogator* tab (GAME.md
  [Astrogation](GAME.md#astrogation)) that names it, which a conversation, a beacon or crew chatter gives
  (`ConversationPlayer.gd` `poiExposeEvent`), or which its own discovery registers (`story/Discovery.gd`). Step 3
  spawns it there whatever its `canBeAt` says; some lines first test `canBeAt` at the spot they are about to give
  (`poiMustBeValid`). An event with a discovery registers its spot, hidden, as soon as it spawns (`Discovery.gd`
  `examine`), and that spot counts as an event nearby for the others' tests below, as every destination does, known,
  lost or hidden (`CurrentGame.getEventInRadius`).

## Reading a section

Text in italics is the game's own English, from its `i18n/en.po` or a mod's: names, labels, ship models,
destinations, achievements. A line in double quotes is one the game says. A link leads to the section it names, here
or in another file.

Every event described in full has the same six fields, in the same order, with "None." where there is nothing to say; a
variant, and an event of a group whose shared facts open the group, list only their own (see Families and shared facts,
below):

- **Spawns**: what the event's `makeAt` builds, through which script.
- **Conditions**: what its `canBeAt` asks of the spot and the game, with the node's values over the script's defaults.
  Chaos always comes first, then only the conditions that apply, always in this order:
  - Chaos: the spot's chaos (`TheRing.gd` `getChaosAt`, see GAME.md [Chaos](GAME.md#chaos)), above the event's
    `chaosLimit`, or at least it where the script tests `>=`.
  - Density: the most roids of each size class, biggest first, that the spot may be meant to hold (`TheRing.gd`
    `getTargetDensityAt`, capped by the event's `maxDensity`; see GAME.md [Density](GAME.md#density)), or a cap on the
    ring map's raw density, from 0 to 1 (`getRawDensityAt`).
  - Depth: in map km, the ship's x ÷ 10,000, which is the HUD's depth plus 1 (GAME.md [Depth](GAME.md#depth)).
  - Difficulty: most combat events never spawn on *Peaceful* (`SETTINGS_DIFFICULTY_0`); on *Balanced*
    (`SETTINGS_DIFFICULTY_1`) they need the player to hold at least some cash (`CurrentGame.getMoney()`, not counting
    insurance) and their ship a combat capacity of at least some value (GAME.md
    [Combat capacity](GAME.md#combat-capacity)); on *Challenging* (`SETTINGS_DIFFICULTY_2`), neither
    (`Settings.getDifficulty`).
  - Story: a story flag of the save (`CurrentGame.getStory`) the event needs below or at least some value.
  - Destinations: a destination the event can't spawn with, while it is usable (not lost; `CurrentGame.knowsPoi`), a
    usable destination of the event itself (`hasActiveEvent`), or a ship with a given transponder in the scene
    (`isActiveTransponder`).
  - Nearby: no other destination with an event within a radius, known, lost or hidden (`getEventInRadius`, which
    measures in metres: an `awayRadius` of 10000 is 10 km).
  - Chance: a roll at each test, so a failed one lets the walk go on to the next event.
  - Dates: days of the year by the computer's clock (`OS.get_date`), on which the event spawns anywhere.
  - Other: anything else (the ships in the scene, a subscription, never on the playlist).
- **What happens**: what the player meets: the objects, their faction, what they do, the hazards, the discoveries.
- **Conversation**: the replies and lines that change something, with their effects and the key lines quoted from
  `i18n/en.po`; lines that change nothing are summed up. A conversation that belongs to a thing met outside this event
  too is linked, not repeated.
- **Outcome**: what the player can come away with: oddities and their rewards, ships, story flags, destinations,
  achievements. The game grants no achievement while mods are enabled (`achievement/AchivementAbstract.gd` `achive`),
  so the ones named here come only in a game without them.
- **See also**: the GAME.md sections behind the event, and the events related to it.

**Families and shared facts.** Some events are variants of another one, the main event of their family: the same
script and the same kind of thing, with other values (another model, station or count). The main event comes first in
its family and is described in full. A variant says so in its first sentence and lists only the fields that differ,
and in **Conditions** only the conditions that differ: everything else is the same as the main event's. A variant
where nothing differs has no fields. Where the events of a group share most of their facts (the derelicts, the races,
the Halloween events), those facts open the group, in the same fields, and each event's section gives only its own.
Anywhere else, a field that matches another event's says "same as" that event.

A distance in world units is given in metres (10 world units are 1 m).

## Events

Every event, in the groups of the sections below. Within a group, in the order of `story/TheRing.tscn`, each
family together, its main event first (see [Reading a section](#reading-a-section)).

| Event | Kind | What it is |
|---|---|---|
| [`Derelict`](#derelict) | Derelicts | A *K37 TNTRL* derelict. |
| [`Derelict-TRTL-LCB`](#derelict-trtl-lcb) | Derelicts | A *KX37 TNTRL* derelict. |
| [`Derelict-TRTL-R`](#derelict-trtl-r) | Derelicts | A *Runasimi KR37 TNTRL* derelict. |
| [`Derelict-TRTL-T`](#derelict-trtl-t) | Derelicts | A *KTA24 TNTRL* derelict. |
| [`Derelict44`](#derelict44) | Derelicts | A *K44 MHFTR Prototype* derelict. |
| [`DerelictEime`](#derelicteime) | Derelicts | An *Eon Interstellar Model E* derelict (the EIME). |
| [`DerelictTitan`](#derelicttitan) | Derelicts | An *Antonoff-Titan K225* derelict. |
| [`DerelictTitan-AT225-B`](#derelicttitan-at225-b) | Derelicts | An *Antonoff-Titan K225-BB* derelict. |
| [`DerelictKitsune`](#derelictkitsune) | Derelicts | An *ND-LIS Kitsune* derelict. |
| [`DerelictOCP`](#derelictocp) | Derelicts | An *OCP-209* derelict. |
| [`DerelictProspector`](#derelictprospector) | Derelicts | An *Eagle Prospector* derelict. |
| [`DerelictProspector-PROSPECTOR-LUX`](#derelictprospector-prospector-lux) | Derelicts | A *Peacock Prospector* derelict. |
| [`DerelictProspector-PROSPECTOR-VP`](#derelictprospector-prospector-vp) | Derelicts | A *Vulture Prospector* derelict (the VP, `ships/Eagle-Prospector-VP.tscn`). |
| [`DerelictProspector-PROSPECTOR-FAT`](#derelictprospector-prospector-fat) | Derelicts | A *Pelican Prospector* derelict. |
| [`DerelictCothon`](#derelictcothon) | Derelicts | A *Cothon-212* derelict. |
| [`DerelictCothon-COTHON-CHK`](#derelictcothon-cothon-chk) | Derelicts | A *Cothon-211 "Chonker"* derelict. |
| [`DerelictCothon-COTHON-LND`](#derelictcothon-cothon-lnd) | Derelicts | A *Cothon-213 "Triplet"* derelict. |
| [`DerelictCothon-COTHON-V`](#derelictcothon-cothon-v) | Derelicts | A *Cothon-217 "Bender"* derelict. |
| [`RescueOperation`](#rescueoperation) | Rescues and agenda derelicts | A K37 TNTRL derelict with a rescue ship coming for it, and sometimes roids, a ring storm or a pirate abductor around it. |
| [`DerelictSisterShip`](#derelictsistership) | Rescues and agenda derelicts | The ship the crew member looking for their sibling has been tracking: an Antonoff-Titan K225 (modified), intact and empty. |
| [`FlightForRescue`](#flightforrescue) | Rescues and agenda derelicts | A lone rescue ship on its way to a call, and three minutes later the K37 TNTRL derelict it was called for. |
| [`PirateTrap`](#piratetrap) | Pirates | A lifepod whose Morse beacon warns of a trap, and a pirate K37 TNTRL playing dead beside it. |
| [`PirateCombat`](#piratecombat) | Pirates | A pirate K37 TNTRL after a miner, with loose chunks of ore around them. |
| [`Loot`](#loot) | Pirates | Loose chunks of ore and nothing else; a variant of [`PirateCombat`](#piratecombat). |
| [`PirateG4A`](#pirateg4a) | Pirates | A Ganymedean pirate in a painted K37 TNTRL, who, if followed, leads the way to the Ganymedean Anarchy station. |
| [`PirateAbductor`](#pirateabductor) | Pirates | A pirate MAD-CERF that clamps helpless ships and carries them off. |
| [`PirateAbductorWithSupport`](#pirateabductorwithsupport) | Pirates | A pirate abductor, and a Vilcy lone wolf coming after it; a variant of [`PirateAbductor`](#pirateabductor). |
| [`PirateStation`](#piratestation) | Pirates | The Ganymedean Anarchy station: the pirates' armed base. |
| [`PirateRevenger`](#piraterevenger) | Pirates | A Ganymedean pirate out for revenge once the station is destroyed, hunting the player from far off. |
| [`PirateRevengerTeam`](#piraterevengerteam) | Pirates | Two Ganymedean revengers; a variant of [`PirateRevenger`](#piraterevenger). |
| [`BigBadWolf`](#bigbadwolf) | Vilcy | The Big Bad Wolf, Vilcy's mobile headquarters, holding still at its Drop Point. |
| [`BigBadWolfPatrol`](#bigbadwolfpatrol) | Vilcy | The Big Bad Wolf cruising the rings; a variant of [`BigBadWolf`](#bigbadwolf). |
| [`VilcyPatrol`](#vilcypatrol) | Vilcy | Two Vilcy patrol ships, and a pirate three minutes later. |
| [`VilcyLone`](#vilcylone) | Vilcy | A Vilcy lone wolf, and a pirate three minutes later; a variant of [`VilcyPatrol`](#vilcypatrol). |
| [`VilcyStrike`](#vilcystrike) | Vilcy | A Vilcy disabler and burner, and a pirate later; a variant of [`VilcyPatrol`](#vilcypatrol). |
| [`VilcyDisabler`](#vilcydisabler) | Vilcy | A Vilcy disabler, and a pirate a minute later; a variant of [`VilcyPatrol`](#vilcypatrol). |
| [`VilcyCombat`](#vilcycombat) | Vilcy | A Vilcy patroller already fighting a pirate; a variant of [`VilcyPatrol`](#vilcypatrol). |
| [`VilcyAmbush`](#vilcyambush) | Vilcy | A Vilcy patroller, and two pirates a minute later; a variant of [`VilcyPatrol`](#vilcypatrol). |
| [`VilcyRevenger`](#vilcyrevenger) | Vilcy | A Vilcy lone wolf out for revenge once the Big Bad Wolf is destroyed. |
| [`HybridHunterHuntingPlayer`](#hybridhunterhuntingplayer) | Other ships | HYBRID, a ship that matches no known model (Shipyard model `HYBRID`), which comes to look at the player's ship and then attacks it. |
| [`MinerMining`](#minermining) | Other ships | A miner in a K37 TNTRL, digging. |
| [`AncientMinerMining`](#ancientminermining) | Other ships | A miner in a Cothon-212; a variant of [`MinerMining`](#minermining). |
| [`AdvancedMiner`](#advancedminer) | Other ships | A miner in an Eagle Prospector; a variant of [`MinerMining`](#minermining). |
| [`AdvancedMiner2`](#advancedminer2) | Other ships | A miner in an EIME, unarmed; a variant of [`MinerMining`](#minermining). |
| [`AtlasRandom`](#atlasrandom) | Other ships | ATLAS, an autonomous drone hunting rogue AI, which asks to audit the player's ship. |
| [`RingRaceWithDrone`](#ringracewithdrone) | Races | A race with a racing drone, from 10 map km. |
| [`RingRaceInGapCenter`](#ringraceingapcenter) | Races | A race with a racing drone, in the middle of the gap. |
| [`RingRaceNoDrone`](#ringracenodrone) | Races | A racer without a drone, so no race. |
| [`RingRaceInGap`](#ringraceingap) | Races | A race with a racing drone, in the gap. |
| [`AimingAsteroid`](#aimingasteroid) | Rocks and moonlets | One big roid coming straight at the ship. |
| [`AsteroidCluster`](#asteroidcluster) | Rocks and moonlets | A dense cluster of big roids; a variant of [`AimingAsteroid`](#aimingasteroid). |
| [`AsteroidCollision`](#asteroidcollision) | Rocks and moonlets | Three big roids about to collide; a variant of [`AimingAsteroid`](#aimingasteroid). |
| [`AimingAsteroidShower`](#aimingasteroidshower) | Rocks and moonlets | A shower of small roids coming at the ship fast. |
| [`Humongus`](#humongus) | Rocks and moonlets | A huge hollow rock with uranium crystals inside, and sometimes a pirate hiding by it. |
| [`Moonlet`](#moonlet) | Rocks and moonlets | A moonlet, and sometimes a pirate hiding by it; a variant of [`Humongus`](#humongus). |
| [`Addlet`](#addlet) | Rocks and moonlets | A moonlet with an advertising screen on it; a variant of [`Humongus`](#humongus). |
| [`BigMoonlet`](#bigmoonlet) | Rocks and moonlets | A big moonlet; a variant of [`Humongus`](#humongus). |
| [`BigMoonletCaves`](#bigmoonletcaves) | Rocks and moonlets | A big moonlet with ice caves full of icosahedral ice crystals; a variant of [`Humongus`](#humongus). |
| [`BiggerMoonletLocust`](#biggermoonletlocust) | Rocks and moonlets | A big moonlet that hides *The Hive*, drones of the `ai.berserk` faction; a variant of [`Humongus`](#humongus). |
| [`BiggerMoonletSpelunker`](#biggermoonletspelunker) | Rocks and moonlets | A hollow ice moonlet where sculpting lasers carve ice sculptures, guarded by a station, `IRRS-T`, that warns the player away with a storm that doesn't exist. |
| [`Thrusteroid`](#thrusteroid) | Rocks and moonlets | A huge rock pushed by eight engines, flying out of the ring. |
| [`InRingRefuelling`](#inringrefuelling) | Stations and habitats | Phage-Class Station Alpha, an autonomous AI station that sells remass at its docking arms. |
| [`InRingRefuelling2`](#inringrefuelling2) | Stations and habitats | Phage-Class Station Beta; a variant of [`InRingRefuelling`](#inringrefuelling). |
| [`InRingRefuelling3`](#inringrefuelling3) | Stations and habitats | Phage-Class Station Gamma; a variant of [`InRingRefuelling`](#inringrefuelling). |
| [`PhageInTransit`](#phageintransit) | Stations and habitats | A Phage-class station on the move, `IRRS-F`. |
| [`DestroyedHabitat`](#destroyedhabitat) | Stations and habitats | The wreck of SRA-01, an Obonto habitat (*Habitat - Obonto One*), with frozen bodies around it and a beacon still looping a message. |
| [`Habitat03`](#habitat03) | Stations and habitats | Habitat - Obonto Three, a habitat of Obonto's that trades for ore. |
| [`Habitat02`](#habitat02) | Stations and habitats | Habitat - Obonto Two, an armed habitat drifting deeper into the ring; a variant of [`Habitat03`](#habitat03). |
| [`Habitat04`](#habitat04) | Stations and habitats | Habitat - Obonto Four; a variant of [`Habitat03`](#habitat03). |
| [`Habitat05`](#habitat05) | Stations and habitats | Habitat - Obonto Five; a variant of [`Habitat03`](#habitat03). |
| [`Habitat06`](#habitat06) | Stations and habitats | Habitat - Obonto Six; a variant of [`Habitat03`](#habitat03). |
| [`Habitat07`](#habitat07) | Stations and habitats | Habitat - Obonto Seven, just built and short of remass; a variant of [`Habitat03`](#habitat03). |
| [`SpaceBar`](#spacebar) | Stations and habitats | The Space Bar: a bar in a moonlet, with music for docked ships. |
| [`ClaimBeacon-1`](#claimbeacon-1) | Beacons and calls | The player's own B8 Claim Beacon, from the right-hand cradle, back at its claim. |
| [`ClaimBeacon-2`](#claimbeacon-2) | Beacons and calls | The player's B8 Claim Beacon from the left-hand cradle; a variant of [`ClaimBeacon-1`](#claimbeacon-1). |
| [`ClaimBeaconForeign`](#claimbeaconforeign) | Beacons and calls | A miner's K37 TNTRL with its own claim beacon. |
| [`InterCrewBanter`](#intercrewbanter) | Beacons and calls | The crew talking among themselves: chatter, crew agenda scenes, and tips that give a destination. |
| [`InterCrewBanter2`](#intercrewbanter2) | Beacons and calls | A second entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where nothing differs. |
| [`InterCrewBanter3`](#intercrewbanter3) | Beacons and calls | A third entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where nothing differs. |
| [`InterCrewBanter4`](#intercrewbanter4) | Beacons and calls | A fourth entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where nothing differs. |
| [`InterCrewBanter5`](#intercrewbanter5) | Beacons and calls | A fifth entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where nothing differs. |
| [`SalvageCall`](#salvagecall) | Beacons and calls | The broadcast of Scrapwright Recovery Operations, listing derelicts to recover. |
| [`SalvageCall2`](#salvagecall2) | Beacons and calls | A second entry of the same broadcast on the playlist; a variant of [`SalvageCall`](#salvagecall) where nothing differs. |
| [`SalvageCall3`](#salvagecall3) | Beacons and calls | A third entry of the same broadcast on the playlist; a variant of [`SalvageCall`](#salvagecall) where nothing differs. |
| [`RingStorm`](#ringstorm) | Beacons and calls | A ring storm: electric arcs that jump between nearby rocks and ships, burning and shorting what they touch. |
| [`XaserBurn`](#xaserburn) | Beacons and calls | A Xaser burn: an orbital insertion path that the burn sweeps once no ship is in it. |
| [`LocustSwarm`](#locustswarm) | Minefields and swarms | Three `Locust` objects that settle on roids and break them apart. |
| [`Minefield`](#minefield) | Minefields and swarms | Pirate mines: drones that play dead, then flee and blow up. |
| [`Mikefield`](#mikefield) | Minefields and swarms | Pirate drones with microwave emitters, playing dead until a ship comes close; a variant of [`Minefield`](#minefield). |
| [`Companions`](#companions) | Minefields and swarms | Rogue NT Mining Companions, harmless and chatty; a variant of [`Minefield`](#minefield). |
| [`LifepodIsFloating`](#lifepodisfloating) | Floating objects | A lone lifepod drifting with its Morse beacon calling for help. |
| [`StoragePod`](#storagepod) | Floating objects | A pirate cargo container loose in the rings, full of processed ore, that runs from the player. |
| [`DeadBody`](#deadbody) | Floating objects | Frozen bodies drifting around a beacon that talks. |
| [`Singularity`](#singularity) | Floating objects | A Singularity Core floating free among iron chunks, pulling things in and burning them with EMP. |
| [`TeslaIsFloating`](#teslaisfloating) | Floating objects | A car floating in the rings. |
| [`Skull`](#skull) | Halloween | A giant skull adrift in the rings. |
| [`Helloroid`](#helloroid) | Halloween | A roid of its own look, which breaks as roids do. |

## Derelicts

This group contains every event that brings a derelict of one model on its own, with no rescue ship. They differ only
in the model and the odds, which each event's section gives; what they share:

- **Spawns**: through `story/RescueOperation.gd` `makeAt`, which never fails:
  - the derelict, of the event's model (`createShipBuildByName`: a random used build of its series where the Shipyard
    has some, its default config otherwise), always a new ship (GAME.md [Transponder](GAME.md#transponder)), in the
    `helpless` faction: reactor off, no remass, `abandoned`, not hailable, independent of its faction
    (`factionIndependent`), its tanks and stores not filled (`initialize` false), its age's wear allowed to reach
    100 % on any piece (`damageLimit` 1, against 35 % for other ships), and a random kinetic and EMP hit near it as it
    sets up (`applyExtraDamage`: up to 100,000 each, randf()² of it). It drifts at up to 50 m/s (`maxLinear`, `gauss`,
    at the script's defaults);
  - with a chance of 30 % each, rolled apart: a dense cluster of 33 roids moving with the derelict
    (`denseClusterChance`), a ring storm (`stormChance`: the beacon of [`RingStorm`](#ringstorm)), and, except on
    *Peaceful*, an abductor (`pirateChance`, `makeAbductor`): a MAD-CERF of the `pirate` faction asking for four
    *ERFMD-17* mass drivers and two *MWG* microwave emitters (it mounts four and two: GAME.md
    [MAD-CERF](GAME.md#mad-cerf)), 15 t of ammunition, a pirate's lifepod, always a new ship.
- **Conditions**:
  - Chaos: at least the event's value.
  - Chance: the event's base × (1 − cash ÷ the event's ceiling), at least 10 % (`minimumChance`), cash being the E$ in
    hand, not counting insurance.
- **What happens**: the derelict opens its conversation once the player's ship is within 150 m
  (`aiCuriosityDisance`), and plays the mystery music until the player has met it. The abductor goes for the derelict,
  docks with its clamps and leaves with it (pirates support `helpless` ships, `Factions.gd`), and fights the player
  otherwise.
  - With a ring storm, the storm often destroys the abductor before it has clamped the derelict: an arc on most of its
    hull heats one of its reactors in full (GAME.md [MAD-CERF](GAME.md#mad-cerf)) until it melts down. In simulated
    dives, each event spawned by the game's own spawner and the player's ship out of play, the storm destroyed the
    abductor in 47 % of 107 at 60 physics steps a second and in 59 % of 56 at 165 (GAME.md
    [Physics rate](GAME.md#physics-rate)), 11 to 69 s after the event spawned (median 22 s at 60, 16 s at 165). It
    survived mostly when the derelict drifted out of the storm and it followed: the storm destroyed it in 73 % of the
    dives where the derelict drifted at under 3 m/s, and in 21 % where it drifted at over 20 m/s (at 60).
- **Conversation**: the derelict's own, unchanged (GAME.md [Derelict](GAME.md#derelict)); the abductor's, the pirates'
  (see [`PirateCombat`](#piratecombat)).
- **Outcome**: the derelict joins the fleet if the arm holds it when the dive ends at the station, or through its
  conversation (GAME.md [Salvage claim](GAME.md#salvage-claim), [Derelict](GAME.md#derelict)). The abductor leaves a
  pirate's lifepod, a bounty (see [`PirateCombat`](#piratecombat)); it can't be captured, disabled or not (GAME.md
  [MAD-CERF](GAME.md#mad-cerf)).
- **See also**: the destinations that bring these events without their tests: the beacons of *Scrapwright Recovery
  Operations* ([`SalvageCall`](#salvagecall)), which list every one but `Derelict44`; a pirate's ship deal
  ([`PirateCombat`](#piratecombat)), which gives `Derelict`, `DerelictCothon` or `DerelictProspector`; and the *Radar
  Anomaly* of the rescue ship ([`RescueOperation`](#rescueoperation)) and of the crew's chatter
  ([`InterCrewBanter`](#intercrewbanter)), which give `Derelict`. A destination that names a ship (the beacons')
  renames the derelict (`setParam`), and that name stays on every later spawn of the same event in that dive (read in
  the code, not tried in the game).

### Derelict

A *K37 TNTRL* derelict.

- **Spawns**: model `TRTL`, with a *K37 TNTRL* build.
- **Conditions**:
  - Chaos: at least 0.2.
  - Chance: base 80 %, ceiling 5,000,000 E$.

### Derelict-TRTL-LCB

A *KX37 TNTRL* derelict.

- **Spawns**: model `TRTL-LCB`, with a *K37 TNTRL* build (the series shares them).
- **Conditions**:
  - Chaos: at least 0.2.
  - Chance: base 40 %, ceiling 5,000,000 E$.

### Derelict-TRTL-R

A *Runasimi KR37 TNTRL* derelict.

- **Spawns**: model `TRTL-R`, with a *K37 TNTRL* build.
- **Conditions**:
  - Chaos: at least 0.2.
  - Chance: base 40 %, ceiling 5,000,000 E$.

### Derelict-TRTL-T

A *KTA24 TNTRL* derelict.

- **Spawns**: model `TRTL-T`, with a *K37 TNTRL* build.
- **Conditions**:
  - Chaos: at least 0.2.
  - Chance: base 40 %, ceiling 5,000,000 E$.

### Derelict44

A *K44 MHFTR Prototype* derelict.

- **Spawns**: model `TRTL-44`, with a *K37 TNTRL* build.
- **Conditions**:
  - Chaos: at least 0.2.
  - Chance: base 40 %, ceiling 5,000,000 E$.

### DerelictEime

An *Eon Interstellar Model E* derelict (the EIME).

- **Spawns**: model `EIME`, with its default config (the Shipyard has no used builds of it).
- **Conditions**:
  - Chaos: at least 0.5.
  - Chance: base 50 %, ceiling 2,000,000 E$.

### DerelictTitan

An *Antonoff-Titan K225* derelict.

- **Spawns**: model `AT225`, with its default config.
- **Conditions**:
  - Chaos: at least 0.5.
  - Chance: base 50 %, ceiling 2,000,000 E$.

### DerelictTitan-AT225-B

An *Antonoff-Titan K225-BB* derelict.

- **Spawns**: model `AT225-B`, with the default config of its series (the *Antonoff-Titan K225*'s).
- **Conditions**:
  - Chaos: at least 0.5.
  - Chance: base 30 %, ceiling 2,000,000 E$.

### DerelictKitsune

An *ND-LIS Kitsune* derelict.

- **Spawns**: model `KITSUNE`, with its default config.
- **Conditions**:
  - Chaos: at least 0.5.
  - Chance: base 30 %, ceiling 2,000,000 E$.
- **Conversation**: the group's, but its AI is off while anything is within 30 m of it (its `DisableAI` module), the
  player's ship among them, so while the player's ship is that close, or the arm holds it, each question waits only 3 s
  for a reply (GAME.md [Derelict](GAME.md#derelict)).

### DerelictOCP

An *OCP-209* derelict.

- **Spawns**: model `OCP209`, with its default config.
- **Conditions**:
  - Chaos: at least 0.5.
  - Chance: base 30 %, ceiling 2,000,000 E$.

### DerelictProspector

An *Eagle Prospector* derelict.

- **Spawns**: model `PROSPECTOR`, with an *Eagle Prospector* build.
- **Conditions**:
  - Chaos: at least 0.4.
  - Chance: base 100 %, ceiling 10,000,000 E$.

### DerelictProspector-PROSPECTOR-LUX

A *Peacock Prospector* derelict.

- **Spawns**: model `PROSPECTOR-LUX`, with an *Eagle Prospector* build.
- **Conditions**:
  - Chaos: at least 0.4.
  - Chance: base 50 %, ceiling 10,000,000 E$.

### DerelictProspector-PROSPECTOR-VP

A *Vulture Prospector* derelict (the VP, `ships/Eagle-Prospector-VP.tscn`).

- **Spawns**: model `PROSPECTOR-VP`, with an *Eagle Prospector* build.
- **Conditions**:
  - Chaos: at least 0.4.
  - Chance: base 50 %, ceiling 10,000,000 E$.

### DerelictProspector-PROSPECTOR-FAT

A *Pelican Prospector* derelict.

- **Spawns**: model `PROSPECTOR-FAT`, with an *Eagle Prospector* build.
- **Conditions**:
  - Chaos: at least 0.4.
  - Chance: base 50 %, ceiling 10,000,000 E$.

### DerelictCothon

A *Cothon-212* derelict.

- **Spawns**: model `COTHON`, with a *Cothon-212* build.
- **Conditions**:
  - Chaos: at least 0.3.
  - Chance: base 80 %, ceiling 10,000,000 E$.

### DerelictCothon-COTHON-CHK

A *Cothon-211 "Chonker"* derelict.

- **Spawns**: model `COTHON-CHK`, with a *Cothon-212* build.
- **Conditions**:
  - Chaos: at least 0.3.
  - Chance: base 40 %, ceiling 10,000,000 E$.

### DerelictCothon-COTHON-LND

A *Cothon-213 "Triplet"* derelict.

- **Spawns**: model `COTHON-LND`, with a *Cothon-212* build.
- **Conditions**:
  - Chaos: at least 0.3.
  - Chance: base 40 %, ceiling 10,000,000 E$.

### DerelictCothon-COTHON-V

A *Cothon-217 "Bender"* derelict.

- **Spawns**: model `COTHON-V`, with a *Cothon-212* build.
- **Conditions**:
  - Chaos: at least 0.3.
  - Chance: base 40 %, ceiling 10,000,000 E$.

## Rescues and agenda derelicts

This group contains every event that brings a rescue ship with or before a derelict, or the derelict a crew member's
story leads to.

### RescueOperation

A *K37 TNTRL* derelict with a rescue ship coming for it, and sometimes roids, a ring storm or a pirate abductor around
it.

- **Spawns**: through `story/RescueOperation.gd` `makeAt`, which never fails:
  - the derelict and its companions, same as [`Derelict`](#derelict)'s, but the derelict drifts slowly (up to 10 m/s,
    usually near 0: `maxLinear`, `gauss`) and its extra hit is smaller (randf()⁶ of 100,000 each);
  - a rescue ship (`rescue`): a MAD-CERF of the `helper` faction with its default config, no weapons, always a new
    ship.
- **Conditions**:
  - Chaos: any (at least 0).
  - Chance: 100 % × (1 − cash ÷ 10,000,000 E\$), at least 10 % (`minimumChance`), cash being the E$ in hand, not
    counting insurance.
- **What happens**: same as [`Derelict`](#derelict), and the rescue ship goes for the derelict, docks with its clamps
  and leaves with it (GAME.md [Salvage claim](GAME.md#salvage-claim)). The rescue ship is often in sight when the
  derelict talks, and then only the arm can take it (GAME.md [Salvage claim](GAME.md#salvage-claim)).
  - A ring storm, the event's own or one an earlier event left there ([`RingStorm`](#ringstorm)), can melt down the
    rescue ship's reactors, same as the abductor's (GAME.md [MAD-CERF](GAME.md#mad-cerf)). In a dive on 2026-12-23, a
    rescue ship melted down 61 s after it spawned, about 350 m from the beacon of an earlier derelict's storm (the log
    shows the meltdown and the beacon, not the arcs).
- **Conversation**: the derelict's and the abductor's, same as [`Derelict`](#derelict)'s. The rescue ship's
  (`comms/conversation/HelperConversation.tscn`, which it opens within 400 m or when hailed) begins with one of its
  lines asking the player to stand clear, saying the player's code doesn't match a call, or offering help, each easing
  the helper's hostility and fear a little. The replies that change something:
  - "We could use some spare parts. You guys must pick up a lot of gear, right?" (`DIALOG_HELPER_PARTS`, once): the
    player pays 10,000, 25,000 or 100,000 E$ for twice that in insurance (`changePlayerInsurance`), or passes.
  - "Seen anything worth salvaging?" (`DIALOG_HELPER_SALVAGE_ANY`, once): "Leave the salvage ops to licensed
    specialists.", or "We had something out on long range radar, and we don't have time to investigate now. You can
    check it out yourself." (`DIALOG_HELPER_SALVAGE_READING_HERE_NO_TIME`), which gives a *Radar Anomaly*
    (`POI_ANOMALY`) 25 km away for 24 h, for one use, holding a [`Derelict`](#derelict), a
    [`PirateTrap`](#piratetrap) or a [`LifepodIsFloating`](#lifepodisfloating); each is offered only if its event
    passes `canBeAt` at the spot (`poiMustBeValid`).
  - With the crew member looking for their child (GAME.md [EVA](GAME.md#eva)), "We are looking for
    {agenda/ship/0/shipname}. Did you see them?": the answer may give the same *Radar Anomaly*, for a `Derelict`, a
    `PirateTrap` or a [`DeadBody`](#deadbody), without the test.
  - Another opening, "…could you help us get through these rocks?" (`DIALOG_HELPER_HELP_US_GO_THROUGH_1`, once, with
    no derelict in sight): "Sure thing…" sends the helper a couple of km deeper, and about two minutes later it says
    "Thanks, {target/shipname}, it would have taken us days. Here's something for your help." and pays 30,000 E$,
    whatever the player did meanwhile (read in the code, not tried in the game).
- **Outcome**: same as [`Derelict`](#derelict).
- **See also**: GAME.md [Derelict](GAME.md#derelict), [Salvage claim](GAME.md#salvage-claim),
  [MAD-CERF](GAME.md#mad-cerf); [`Derelict`](#derelict), [`FlightForRescue`](#flightforrescue).

### DerelictSisterShip

The ship the crew member looking for their sibling has been tracking: an *Antonoff-Titan K225 (modified)*, intact and
empty.

- **Spawns**: through `story/AgendaSpecificDerelict.gd` `makeAt`, only while that crew member
  (`AGENDA_LOOKING_FOR_SIBLING`) is hired and active; otherwise nothing, and the destination is gone, since it is
  forgotten as it spawns. The ship: the model `AT225-R`'s default config, always a new ship, named after the agenda's
  ship (`{agenda/ship/0/shipname}`), reactor off but remass full (`empty` false), undamaged, `abandoned`, not hailable,
  and holding still (`imperative` 15, `AI.playDeadButTalk`).
- **Conditions**:
  - Chaos: not tested.
  - Other: never on the playlist (`eventOnly`: `canBeAt` is false). It comes only at the *Radar Anomaly* 1,000 km away
    that the crew member's line gives once their story reaches that point (`AGENDA_LOOKING_FOR_SIBLING_FIGURED_OUT` in
    `comms/conversation/InterCrewBanter.tscn`, at `agenda.AGENDA_LOOKING_FOR_SIBLING` 10, for 24 h, for one use).
- **What happens**: it talks to the player's ship within 250 m (`aiCuriosityDisance`) and plays the mystery music.
- **Conversation** (`comms/conversation/AgendaDerelictConversation.tscn`): the crew member recognises the ship; the
  player sends them over on EVA ("Do you have your EVA suit ready, {agenda/firstname}? We should check it out."),
  which also happens with no reply. Their story moves to 20, and "The computer shows everything green, remass tanks
  full - but no other heat signatures on board. I'm going to take it over to the station, we can comb over it there."
  adds the ship to the fleet at once (`getThisShip`), takes the crew member off duty for a while
  (`deactivateAgendaMember`) and flies the ship out of the ring.
- **Outcome**: an *Antonoff-Titan K225 (modified)* in the fleet, with full remass and no extra damage.
- **See also**: GAME.md [EVA](GAME.md#eva) (the crew agendas); [`LifepodIsFloating`](#lifepodisfloating) (the research
  logs that move that story on).

### FlightForRescue

A lone rescue ship on its way to a call, and three minutes later the *K37 TNTRL* derelict it was called for.

- **Spawns**: through `story/FlightForRescue.gd` `makeAt`: a rescue ship, same as
  [`RescueOperation`](#rescueoperation)'s, then, 180 s later (`time`), if a rescue ship of this event is still in the
  scene (`following`), a *K37 TNTRL* derelict, same as [`Derelict`](#derelict)'s but without the extra hit or any
  companion, asked for at the next spot the field fills (`requestOdditySpawn`), not on the rescue ship's path.
  `following` turns false for good when any of its rescue ships leaves the scene, so later `FlightForRescue` events of
  the same dive bring no derelict (read in the code, not tried in the game).
- **Conditions**:
  - Chaos: any (`canBeAt` always passes).
- **What happens**: the rescue ship comes first and talks; the derelict comes later, and the rescue ship goes for it
  when it sees it (GAME.md [Salvage claim](GAME.md#salvage-claim)).
- **Conversation**: the rescue ship's, same as [`RescueOperation`](#rescueoperation)'s; before the derelict is there,
  the lines that need no derelict in sight can open too. The derelict's own (GAME.md [Derelict](GAME.md#derelict)).
- **Outcome**: the derelict, same as [`Derelict`](#derelict)'s; the rescue ship's trades and *Radar Anomaly*, same as
  [`RescueOperation`](#rescueoperation)'s.
- **See also**: GAME.md [Salvage claim](GAME.md#salvage-claim); [`RescueOperation`](#rescueoperation).

## Pirates

This group contains every event that brings pirates: their ships, traps and abductors, the loot they fight over,
their station.

### PirateTrap

A lifepod whose Morse beacon warns of a trap, and a pirate *K37 TNTRL* playing dead beside it.

- **Spawns**: through `story/PirateTrap.gd` `makeAt`: a trap lifepod (`ships/LifepodTrap.tscn`, faction `helpless`) and,
  except on *Peaceful*, a pirate *K37 TNTRL* (`createShipByConfig`, always a new ship): an *ERFMD-17 mass driver*, 5 t
  of ammunition, 15 t of remass, a pirate's lifepod. On *Peaceful* only the lifepod comes, which matters only at a
  destination, where `canBeAt` isn't asked.
- **Conditions**:
  - Chaos: above 0.2.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 25,000 E$ (no combat capacity minimum).
  - Story: on *Balanced* only, `g4a.destroyed` below 1; on *Challenging* it keeps coming after the G4A station is
    destroyed (read in the code, not tried in the game).
  - Nearby: no other event within 10 km.
- **What happens**: the lifepod's Morse beacon sends "warning trap stay away" (its `LifepodFeedback.message`). The
  pirate plays dead (GAME.md [Faction](GAME.md#faction)) until the lifepod enters the player's hold or, undamaged and at
  the pirates' default hostility, until the player's ship comes within about 444 m; then it attacks.
- **Conversation**: the lifepod's, same as [`LifepodIsFloating`](#lifepodisfloating)'s; the pirate's, same as
  [`PirateCombat`](#piratecombat)'s, once its power allows it to talk (`capacitorToTalk`).
- **Outcome**: the lifepod, *Lifepod rescue reward* (`ODDITY_LIFEPOD`), 50,000 E$; the pirate's lifepod, a bounty, and
  the pirate ship, once disabled (see [`PirateCombat`](#piratecombat)).
- **See also**: GAME.md [Lifepod](GAME.md#lifepod); crew chatter ([`InterCrewBanter`](#intercrewbanter)) and the rescue
  ship ([`RescueOperation`](#rescueoperation)) give it at a *Radar Anomaly*, the crew's line promising a derelict
  ("Before we left, I saw SAR report a derelict they couldn't take back - it shouldn't be far from us…").

### PirateCombat

A pirate *K37 TNTRL* after a miner, with loose chunks of ore around them.

- **Spawns**: through `story/PirateCombat.gd` `makeAt`, which tests nothing itself:
  - a pirate *K37 TNTRL* (`hasPirate`; always a new ship): an *ERFMD-17 mass driver*, 5 t of ammunition, 10 t of remass,
    a pirate's lifepod;
  - a civilian *K37 TNTRL* (`hasCivilian`; a random used build, always a new ship);
  - 0 to 19 chunks of ore (`lootMin`, `lootMax`), of any mineral but water, at random sizes.
- **Conditions**:
  - Chaos: above 0.2.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 25,000 E$ and a combat capacity of 0.8.
  - Story: `g4a.destroyed` below 1.
- **What happens**: the pirate is hostile to the player; the miner fears pirates and flees. The pirate has no default
  disposition towards miners (`Factions.gd`), so it goes for the player rather than the miner (read in the code, not
  tried in the game).
- **Conversation** (`comms/conversation/PirateConversation.tscn`, every pirate's, by its strongest disposition): with
  the G4A station standing (`g4a.destroyed` 0):
  - Fear ("I'm outta here!", …): a truce or a surrender; the player can let it go, or demand 20,000 or 50,000 E$,
    which it pays ("Okay, wiring to you, and we’ll just be on our way."), stalls or refuses, at random (once per
    pirate).
  - Support: the achievement *Parley* (`STORY_TRUCE`), then business ("Enough small talk, let's talk business.", once):
    - a ship (*K37 TNTRL*, *Cothon-212* or *Eagle Prospector*) for 200,000 E$, at a *Ganymedean ship pickup point*
      (`POI_PIRATE_SHIP`) 500 km deeper, kept 7 days, where a [`Derelict`](#derelict),
      [`DerelictCothon`](#derelictcothon) or [`DerelictProspector`](#derelictprospector) comes ("She's not
      spaceworthy, so you need to bring up an arm to pick her up.");
    - ore for 100,000 E$ and the achievement *Dirty Job* (`STORY_PIRATE_QUEST`), at a *Ganymedean ore pickup point*
      (`POI_PIRATE_ORE`) 500 km deeper, where a [`StoragePod`](#storagepod) comes ("The container won't recognize you
      and will try to evade you…"); the point is kept only 24 h (the line sets no time of its own; read in the code);
    - rarely, with a strong support, the *Ganymedean Anarchy Station* (`POI_ANARCHY_STATION`) 1,500 km deeper, kept 7
      days, where [`PirateStation`](#piratestation) comes.
  - Hostility ("What do we have here?", …): the player can make amends for 50,000 E$ ("We don't want any trouble.
    Sending money your way."), which eases the pirates' hostility.
  - Extortion ("Nice reactor {target/shipname}! How much does it take to repair it when it's full of holes?", once):
    10,000 or 20,000 E$, paid or refused.
  - Crew agendas: an ex-pirate in the crew may be recognised. With the `AGENDA_ANDROID` crew member in the dive crew,
    after one of the pirate's hostile lines, that crew member tries to hack it, by themselves and once per pirate, each
    step picked at random (`comms/conversation/subtrees/AGENDA_ANDROID_HACKING_START.tscn`): a port scan finds the ports
    closed ("Oh well, it was worth a shot.") or logs in, which gives the achievement *Hackers in Wonderland*
    (`STORY_HACKER`). Once in, it sets the pirate's reactor target temperature, with no clamp to the *Tuning* range, to
    200 K, so the reactor stops engaging and the ship loses its power, or to 7,000 K, above the reactor's meltdown
    temperature (6,000 K, `ships/Reactor.gd`), so it explodes; sometimes after one or more EMP discharges of 100,000.

  Once `g4a.destroyed` is set, only the hostile lines remain, and no amends.
- **Outcome**: the pirate's lifepod (`ships/LifepodPirate.tscn`), an oddity, *Bounty* (`ODDITY_LIFEPOD_BOUNTY`), worth
  50,000, 75,000, 100,000 or 150,000 E$, the same for every one within an in-game hour
  (`ships/modules/RandomizePrice.gd`), with the achievement *Dead or Alive* (`PIRATE_LIFEPOD`) when it comes back;
  bringing one in hardens the pirates (`hostilityHitWhenEncelading`). The pirate ship, once disabled, can be taken
  (GAME.md [Salvage claim](GAME.md#salvage-claim)). The ore.
- **See also**: GAME.md [Salvage claim](GAME.md#salvage-claim); [`Loot`](#loot) (the same script, ore only), crew
  chatter ([`InterCrewBanter`](#intercrewbanter)) gives it at a *Radar Anomaly*, on any difficulty.

### Loot

Loose chunks of ore and nothing else; a variant of [`PirateCombat`](#piratecombat).

- **Spawns**: no pirate and no miner (`hasPirate`, `hasCivilian` false), and 5 to 29 chunks of ore.
- **Conditions**:
  - Chaos: above 0.5.
  - Difficulty: on *Balanced*, at least 10,000 E$ (and the same combat capacity), though nothing fights.
- **What happens**: None beyond the ore.
- **Conversation**: None.
- **Outcome**: the ore only.

### PirateG4A

A Ganymedean pirate in a painted *K37 TNTRL*, who, if followed, leads the way to the *Ganymedean Anarchy* station.

- **Spawns**: through `story/Vilcy.gd` `makeAt` (`makeg4a`): a pirate *K37 TNTRL* with the Ganymedean paint
  (`story/pirates/k37-g4a.png`): an *ERFMD-17 mass driver*, 5 t of ammunition, a pirate's lifepod; met again half the
  time (`reEncounterChance`).
- **Conditions**:
  - Chaos: above 0.4.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 50,000 E$ and a combat capacity of 0.8.
  - Story: `g4a.destroyed` below 1.
- **What happens**: it fights the player. If, 600 s later (`pirateStationFleeTime`), it is still in the scene, not
  helpless, no event is within 10 km of it, the station isn't in the scene and no ship of this event has left it
  (`following`, never reset), the station comes at the next spot the field fills
  ([`PirateStation`](#piratestation)), as if the pirate had fled there (`fleeToStation`, read in the code, not tried in
  the game).
- **Conversation**: the pirates' (see [`PirateCombat`](#piratecombat)).
- **Outcome**: a pirate's lifepod (see `PirateCombat`); the ship, once disabled; the station.
- **See also**: [`PirateStation`](#piratestation), [`Humongus`](#humongus) and [`Moonlet`](#moonlet) (the same pirate,
  by a rock).

### PirateAbductor

A pirate MAD-CERF that clamps helpless ships and carries them off.

- **Spawns**: through `story/Vilcy.gd` `makeAt` (`makeAbductor`): a MAD-CERF of the `pirate` faction asking for four
  *ERFMD-17* mass drivers and two *MWG* microwave emitters (GAME.md [MAD-CERF](GAME.md#mad-cerf): it mounts four and
  two), 15 t of ammunition, a pirate's lifepod; met again half the time.
- **Conditions**:
  - Chaos: above 0.4.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 100,000 E$ and a combat capacity of 0.9.
  - Story: `g4a.destroyed` below 1.
- **What happens**: pirates support `helpless` ships, and a ship with docking clamps docks with one out of power: it
  clamps derelicts, or the player's ship if it runs out of power, and fights the player otherwise. It can
  lead to the station, same as [`PirateG4A`](#pirateg4a)'s pirate.
- **Conversation**: the pirates' (see [`PirateCombat`](#piratecombat)).
- **Outcome**: a pirate's lifepod; never the MAD-CERF, which can't be captured (GAME.md [MAD-CERF](GAME.md#mad-cerf)).
- **See also**: GAME.md [MAD-CERF](GAME.md#mad-cerf); [`PirateAbductorWithSupport`](#pirateabductorwithsupport),
  [`RescueOperation`](#rescueoperation) (an abductor by a derelict).

### PirateAbductorWithSupport

A pirate abductor, and a Vilcy lone wolf coming after it; a variant of [`PirateAbductor`](#pirateabductor).

- **Spawns**: also, 15 s later (`time`), if a ship of the event is still in the scene, a Vilcy lone wolf, same as
  [`VilcyLone`](#vilcylone)'s (`loneSupport`), at the next spot the field fills.
- **Conditions**:
  - Chaos: above 0.2.
  - Difficulty: on *Balanced*, at least 50,000 E$ and a combat capacity of 0.6.
- **What happens**: also, Vilcy and the pirates fight each other.
- **Conversation**: also Vilcy's (see [`VilcyPatrol`](#vilcypatrol)).

### PirateStation

The *Ganymedean Anarchy* station: the pirates' armed base.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`, which returns nothing once `g4a.destroyed` is set:
  `story/pirates/Pistacja.tscn`, a station of the `pirate` faction (no transponder) with ten *EMD-14* turrets, three
  docking arms for trade, 1,000 t of remass and three reactors that can't explode.
- **Conditions**:
  - Chaos: above 0.6.
  - Density: at most 64, 48, 32, 32 and 32 roids of each class.
  - Story: `g4a.destroyed` below 1.
  - Destinations: no usable destination of this event (`lockOutMyEvent`).
  - Nearby: no other event within 50 km.
- **What happens**: its discovery gives the destination *Ganymedean Anarchy Station* (`POI_ANARCHY_STATION`) and the
  achievement *Ganymedean Anarchy* (`DISCOVER_ANARCHY`). Its turrets defend it. When all three reactors are fried,
  it blows up (`story/pirates/BigExplosion.gd`), leaving rock debris, and sets `g4a.destroyed` to 1, which gives the
  achievement *Death of Ganymede* (`STORY_G4A_DESTROYED`, "Destroy the Ganymedean Anarchy station"), and Lords of the
  Ring (`STORY_LOTR_DESTROYED`) with the Big Bad Wolf also destroyed. That flag ends most pirate and Vilcy events and
  brings the revengers ([`PirateRevenger`](#piraterevenger)).
- **Conversation** (`comms/conversation/AnarchyStationConversation.tscn`):
  - Hostile ("You should not come here {target/shipname}."): "insurance" for 100,000 E$, which eases the pirates'
    hostility and fear; asking to join ("Sign me in…") eases them too; crew agendas (the singer, an ex-pirate) can
    calm it.
  - Friendly: it buys ammunition or drones at three times the market price, with the achievement *Illicit goods*
    (`STORY_ILLICIT_GOODS`); a round of drinks for 200 E$ (crew morale up); the singer's performance (200,000 E$, 7
    days of leave); the same ore deal as the pirates' (see [`PirateCombat`](#piratecombat)).
  - The infiltration, once the Big Bad Wolf asks for it (`vilcy.g4a.exposed` 10, see [`BigBadWolf`](#bigbadwolf)):
    through crew agendas or the station's network, with enough support (and `g4a.security` at least 2, see
    [`LifepodIsFloating`](#lifepodisfloating)), the docking logs (`g4a.flightlogs` 1) and the achievement *Inside Job*
    (`STORY_INFILTRATE`).
- **Outcome**: the story flag `g4a.destroyed` and its achievements; the trades.
- **See also**: [`PirateG4A`](#pirateg4a) and [`PirateAbductor`](#pirateabductor) (the pirates that lead there),
  [`PirateCombat`](#piratecombat) and [`MinerMining`](#minermining) (lines that give it as a destination).

### PirateRevenger

A Ganymedean pirate out for revenge once the station is destroyed, hunting the player from far off.

- **Spawns**: through `story/Vilcy.gd` `makeAt` (`makeRevenger` of `makeg4a`): the painted pirate of
  [`PirateG4A`](#pirateg4a), with longer ranges to engage, talk and fire, faster and more accurate; met again half the
  time. It never leads to a station (`fleeToStation` stops at its empty `lockOutStory`).
- **Conditions**:
  - Chaos: above 0.2.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 50,000 E$ and a combat capacity of 0.8.
  - Story: `g4a.destroyed` at least 1 (`requireStory`). Its `awayRadius` is never read: `Vilcy.gd` `canBeAt` tests no
    other event nearby.
- **What happens**: it hunts the player.
- **Conversation**: the pirates' hostile lines only (see [`PirateCombat`](#piratecombat)).
- **Outcome**: a pirate's lifepod; the ship, once disabled.
- **See also**: [`PirateRevengerTeam`](#piraterevengerteam), [`VilcyRevenger`](#vilcyrevenger).

### PirateRevengerTeam

Two Ganymedean revengers; a variant of [`PirateRevenger`](#piraterevenger).

- **Spawns**: two of them (`pirateRevenger`).
- **Conditions**:
  - Chaos: above 0.6.
- **Outcome**: two pirates' lifepods, and the two ships, once disabled.

## Vilcy

This group contains every event that brings Vilcy's bounty hunters: their patrols, or their headquarters, the
*Big Bad Wolf*.

### BigBadWolf

The Big Bad Wolf, Vilcy's mobile headquarters, holding still at its *Drop Point*.

- **Spawns**: through `story/MinerMining.gd` `makeAt`, which returns nothing once `vilcy.bbw.destroyed` is 10 or
  while a ship with its code is in the scene: a Tsukuyomi with its default config, faction `vilcy`, transponder
  `SE1-BBW1`, named Big Bad Wolf, holding still (`overrideCourse`).
- **Conditions**:
  - Chaos: above 3, more than any spot has, so it never comes at random: only at its destinations, the *Drop Point*
    (`POI_BBW`, from Vilcy's lines, see [`VilcyPatrol`](#vilcypatrol)) and a *Radar Anomaly* from the crew's chatter
    ([`InterCrewBanter`](#intercrewbanter)).
  - Story: `vilcy.bbw.destroyed` below 10.
  - Destinations: the *Drop Point* not usable; no ship with the code `SE1-BBW1` in the scene.
  - Nearby: no other event within 10 km.
- **What happens**: a frigate with seven turrets of its own (GAME.md [Tsukuyomi](GAME.md#tsukuyomi)) and a docking arm
  for the player only, for prisoners.
- **Conversation** (`comms/conversation/BigBlackWolfConversation.tscn`):
  - "I want to join you.": first prove yourself with a patrol; then, with strong support, a Vilcy licence for a one-time
    100,000 E$ ("…There's just the small matter of the one-time 100,000E$ signup fee."), which sets `vilcy.licence` to
    10 and gives the achievement *Bounty Hunter* (`STORY_BOUNTY_LICENCE`). The licence opens Vilcy's lines for licensed
    hunters, and the weregilds collected from miners (see [`MinerMining`](#minermining)).
  - "I have pirates for you in cargo.": it docks the player's ship and pays 50,000, 100,000 or 150,000 E$ for one
    pirate in the hold or held by the arm at a time ("Prisoner transfer in progress. Bounty will be credited directly to
    your account."), which stays aboard, made `helpless` and abandoned (FACTIONS.md [Vilcy](FACTIONS.md#vilcy-vilcy)).
  - The Ganymedean docking logs (`g4a.flightlogs` 1, from [`PirateStation`](#piratestation)): Vilcy's support.
  - The Ganymedean station, once known: Vilcy asks the player to infiltrate it, covertly, which sets
    `vilcy.g4a.exposed` to 10.
  - Weregilds, same as Vilcy's (see [`VilcyPatrol`](#vilcypatrol)).
- **Outcome**: destroyed, each of its three reactors sets `vilcy.bbw.destroyed` to 10 (GAME.md
  [Tsukuyomi](GAME.md#tsukuyomi)), which gives the achievement *Wolf Hunting*, keeps this event and its patrol away for
  good, turns Vilcy hostile, hides *Local Vilcy Branch* at *Services*, and brings [`VilcyRevenger`](#vilcyrevenger). It
  has no lifepod.
- **See also**: GAME.md [Tsukuyomi](GAME.md#tsukuyomi), [Vilcy](GAME.md#vilcy); [`BigBadWolfPatrol`](#bigbadwolfpatrol).

### BigBadWolfPatrol

The Big Bad Wolf cruising the rings; a variant of [`BigBadWolf`](#bigbadwolf).

- **Spawns**: on the default course instead of holding still (no `overrideCourse`).
- **Conditions**:
  - Chaos: above 0.45, so it can come at random.
- **What happens**: it cruises.

### VilcyPatrol

Two Vilcy patrol ships, and a pirate three minutes later.

- **Spawns**: through `story/Vilcy.gd` `makeAt`: two Vilcy patrollers (*K37 TNTRL*s in Vilcy's paint, two *EMD-14* mass
  drivers, faction `vilcy`), each met again half the time; then, 180 s later (`time`), if one of them is still in the
  scene, a pirate *K37 TNTRL* (`laterPirates`, `makePirate`: an *ERFMD-17*, a pirate's lifepod), which can lead to the
  station, same as [`PirateG4A`](#pirateg4a)'s pirate.
- **Conditions**:
  - Chaos: above 0.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, a combat capacity of 0.25 (no money minimum).
  - Story: `g4a.destroyed` below 1.
- **What happens**: Vilcy and the pirates are hostile to each other (`Factions.gd`), so they fight; Vilcy hails the
  player. A Vilcy ship's `hostilityHitWhenEncelading` (-0.2) never counts: with a transponder, it can be taken to the
  station only once abandoned, and then it doesn't count (FACTIONS.md
  [Taking things to the station](FACTIONS.md#taking-things-to-the-station)).
- **Conversation** (`comms/conversation/VilcyConversation.tscn`, every Vilcy ship's):
  - Openers: whether the player has seen anything suspicious, warnings of piracy, the player cleared against the bounty
    list, an offer of help.
  - "We've seen ships flying without transponders.": Vilcy follows on patrol.
  - "Someone needs to help keep this place safe. Do you need people?" (without a Vilcy licence): a combat patrol with
    them ("Let's go."); or a *Vilcy Patrol Rendezvous* (`POI_PATROL_EVENT`) 10 km away a day later, for 6 days, where a
    `VilcyPatrol`, a [`VilcyLone`](#vilcylone) or a [`VilcyStrike`](#vilcystrike) comes, whatever their conditions;
    or, with enough support, "You've proven yourself…" (`DIALOG_VILCY_PROVEN_1`), which gives the *Drop Point*
    (`POI_BBW`) 1,000 km away, kept 30 days, where [`BigBadWolf`](#bigbadwolf) comes.
  - The *Drop Point* also comes from "I have wanted criminals in my cargo." (a pirate in the hold:
    `DIALOG_VILCY_I_HAVE_PRISONERS_DROP`), "I need coordinates for a drop point." (with a Vilcy licence:
    `DIALOG_VILCY_HAVE_DROP_POINT`), and, with strong support, the answer about the Ganymedean station once Vilcy has
    heard of it (`DIALOG_VILCY_ANARCHY_HQ`); none of them once the Big Bad Wolf is destroyed.
  - A wingman: "I could use a wingman. What are your rates?" (needing 7,000 E\$): free with strong support, else 1,000
    to 20,000 E$; the Vilcy ship then flies with the player (faction `player`).
  - A weregild (hostile opener, with the Big Bad Wolf standing): "You have an open bounty. Stand down and transfer a
    weregild of 10,000E\$, or be subject to consequences." (20,000 or 50,000 E$ with stronger hostility). Paying eases
    Vilcy's hostility and fear towards the player, and the line that follows the miners' (`adjustDifferentFaction`);
    refusing raises Vilcy's (FACTIONS.md [Vilcy](FACTIONS.md#vilcy-vilcy)).
  - An ex-pirate in the crew: Vilcy asks for them; the player pays a 50,000 E$ weregild out of their salary (halved), or
    hands them over (fired, with an EVA, GAME.md [EVA](GAME.md#eva)). Later Vilcy may return the 50,000 E$ ("a mixup in
    our bounty records"), and the crew member asks for their salary back, which can end doubled.
  - Once the Big Bad Wolf is destroyed: "You are wanted dead or alive {target/shipname}, and we are choosing dead.",
    and Vilcy is hostile.
  - The later pirate's: same as [`PirateCombat`](#piratecombat)'s.
- **Outcome**: the later pirate's lifepod; the destinations above; a wingman.
- **See also**: GAME.md [Vilcy](GAME.md#vilcy), [EVA](GAME.md#eva); [`BigBadWolf`](#bigbadwolf).

### VilcyLone

A Vilcy lone wolf, and a pirate three minutes later; a variant of [`VilcyPatrol`](#vilcypatrol).

- **Spawns**: one lone wolf instead of the two patrollers (`vilcyLone`, `makeLoneWolf`: an *ERFMD-17*, an *MWG* and a
  *CL-150* mining laser).

### VilcyStrike

A Vilcy disabler and burner, and a pirate later; a variant of [`VilcyPatrol`](#vilcypatrol).

- **Spawns**: a disabler (three *MWG*s; met again half the time) and a burner (two *CL-150*s; always a new ship) instead
  of the patrollers, and the pirate 320 s later.
- **Conditions**:
  - Chaos: above 0.4.
  - Difficulty: on *Balanced*, a combat capacity of 0.5.

### VilcyDisabler

A Vilcy disabler, and a pirate a minute later; a variant of [`VilcyPatrol`](#vilcypatrol).

- **Spawns**: one disabler, same as [`VilcyStrike`](#vilcystrike)'s, instead of the patrollers, and the pirate 60 s
  later (the script's `time`).
- **Conditions**:
  - Chaos: above 0.1.

### VilcyCombat

A Vilcy patroller already fighting a pirate; a variant of [`VilcyPatrol`](#vilcypatrol).

- **Spawns**: one patroller, and the pirate at once (`initialPirates`) instead of later.
- **Conditions**:
  - Chaos: above 0.4.
- **What happens**: they fight from the start.

### VilcyAmbush

A Vilcy patroller, and two pirates a minute later; a variant of [`VilcyPatrol`](#vilcypatrol).

- **Spawns**: one patroller, and two pirates 60 s later (the script's `time`).
- **Conditions**:
  - Chaos: above 0.4.
- **Outcome**: two pirates' lifepods.

### VilcyRevenger

A Vilcy lone wolf out for revenge once the Big Bad Wolf is destroyed.

- **Spawns**: through `story/Vilcy.gd` `makeAt` (`makeRevenger` of `makeLoneWolf`): a lone wolf, same as
  [`VilcyLone`](#vilcylone)'s, with the revengers' longer ranges, speed and accuracy; met again half the time.
- **Conditions**:
  - Chaos: above 0.2.
  - Depth: 30 to 2970 map km.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 50,000 E$ and a combat capacity of 0.8.
  - Story: `vilcy.bbw.destroyed` at least 1. Its `awayRadius` is never read.
- **What happens**: it hunts the player.
- **Conversation**: Vilcy's lines once the Big Bad Wolf is destroyed (see [`VilcyPatrol`](#vilcypatrol)).
- **Outcome**: None.
- **See also**: [`PirateRevenger`](#piraterevenger).

## Other ships

This group contains every event that brings one ship of another kind: HYBRID, a miner or ATLAS.

### HybridHunterHuntingPlayer

HYBRID, a ship that matches no known model (Shipyard model `HYBRID`), which comes to look at the player's ship and
then attacks it.

- **Spawns**: through `story/HybridHunter.gd` `makeAt`: HYBRID (`ships/HYB-based.tscn`), faction `secret`,
  always a new ship with an ordinary transponder and name, fitted with one *MWG microwave emitter* and 500 MW of EMP
  shielding, which stops any *MWG*'s EMP (GAME.md [EMP](GAME.md#emp)).
- **Conditions**:
  - Chaos: above 0.3.
  - Difficulty: never on *Peaceful*; on *Balanced*, at least 30,000 E$ and a combat capacity of 0.6, which needs every
    piece of equipment at 30 % or better and none switched off (GAME.md [Combat capacity](GAME.md#combat-capacity)).
- **What happens**: it can't be hailed. It looks at the player's ship, then attacks with its *MWG* (GAME.md
  [HYBRID](GAME.md#hybrid)).
- **Conversation**: only the player's crew, with five agendas, remark on it (GAME.md [HYBRID](GAME.md#hybrid));
  nothing changes.
- **Outcome**: destroyed, it leaves its Singularity Core, an oddity, *Research material* (`ODDITY_SINGULARITY_CORE`),
  1,000,000 E$, with the achievement *A touch of Singularity* (`TOUCH_SINGULARITY`) when taken in.
- **See also**: GAME.md [HYBRID](GAME.md#hybrid); [`Singularity`](#singularity) (the same core, free).

### MinerMining

A miner in a *K37 TNTRL*, digging.

- **Spawns**: through `story/MinerMining.gd` `makeAt`: a *K37 TNTRL* of the `civilian` faction, a random used build
  (`getBuildConfigByName`), always a new ship (`createShipByConfig`).
- **Conditions**:
  - Chaos: above 0.
  - Nearby: no other event within 10 km.
- **What happens**: it mines; it fears pirates and supports helpless ships (`Factions.gd`). Its
  `hostilityHitWhenEncelading` (-0.2) never counts: with a transponder, it can be taken to the station only once
  abandoned, and then it doesn't count (FACTIONS.md
  [Taking things to the station](FACTIONS.md#taking-things-to-the-station)).
- **Conversation** (`comms/conversation/MinerConversation.tscn`, every miner's):
  - Openers: who the player is, help offered, good veins, piracy warnings, "Stand clear of my excavation area."
  - A wingman: "I could use a wingman. What are your rates?" (needing 7,000 E\$): free with strong support, else 1,000
    to 20,000 E\$; the miner then flies with the player (faction `player`). In another branch the miner asks the player
    to fly wing for it and pays 1,000 to 20,000 E$ ("We have a deal… Wiring the money to you."), with nothing asked in
    return (read in the code, not tried in the game).
  - A miner asking for ore money: a gift of 500 to 10,000 E$ raises its support, and a later miner may pay back 5,000 to
    20,000 E$ ("Hey, {target/shipname}, you remember me?").
  - Tips ("Do you know of any trade opportunities out here?"): a habitat (SRA-03 to SRA-06) 100 to 300 km away, a Big
    Lidar Contact (`POI_BIG_CONTACT`) holding a habitat, the destroyed habitat, a Phage-class station, the Ganymedean
    station, a moonlet or the Space Bar, or a hint that the Obonto habitats license point defence (`hardware.nakamura`
    to 1, see [`Habitat03`](#habitat03)).
  - Fear or hatred of the player ("Oh shit, it's {target/shipname}!", "It's {target/shipname}, get him!"): Vilcy's
    hostility towards the player rises (`adjustDifferentFaction`), which brings Vilcy's weregilds.
  - With a Vilcy licence ([`BigBadWolf`](#bigbadwolf)): a look-up in VilcyDB, then a weregild collected from the miner,
    half kept (5,000 to 50,000 E$ by offence).
- **Outcome**: the trades and tips above.
- **See also**: [`AncientMinerMining`](#ancientminermining), [`AdvancedMiner`](#advancedminer),
  [`AdvancedMiner2`](#advancedminer2); the ring's diggers ([How events are picked](#how-events-are-picked)) are miners
  too.

### AncientMinerMining

A miner in a *Cothon-212*; a variant of [`MinerMining`](#minermining).

- **Spawns**: model `COTHON` (a random used build).

### AdvancedMiner

A miner in an *Eagle Prospector*; a variant of [`MinerMining`](#minermining).

- **Spawns**: model `PROSPECTOR` (a random used build).
- **Conditions**:
  - Chaos: above 0.25.

### AdvancedMiner2

A miner in an EIME, unarmed; a variant of [`MinerMining`](#minermining).

- **Spawns**: model `EIME`, with its default config: no weapons.
- **Conditions**:
  - Chaos: above 0.25.

### AtlasRandom

ATLAS, an autonomous drone hunting rogue AI, which asks to audit the player's ship.

- **Spawns**: through `story/RingRace.gd` `makeAt`: an ATLAS (`createShipByName`, built new), faction `ai`, met again
  whenever the save holds a free code for it (`reEncounterChance` 1).
- **Conditions**:
  - Chaos: not tested.
  - Depth: any. With no roll and no chaos limit, it passes whenever the walk reaches it, so it comes about once per
    round of the playlist.
- **What happens**: it comes to talk once and asks for an audit; refused, it turns hostile for a while (GAME.md
  [ATLAS](GAME.md#atlas)).
- **Conversation**: ATLAS's audit (`comms/conversation/AtlasConversation.tscn`, GAME.md [ATLAS](GAME.md#atlas)).
- **Outcome**: destroyed, it leaves an AI core, an oddity, *Quantum computer retrieval reward* (`ODDITY_AICORE`),
  250,000 E$.
- **See also**: GAME.md [ATLAS](GAME.md#atlas).

## Races

This group contains every event that brings a racer who challenges the player to a race. They differ only in whether a
racing drone comes and at what depth, which each event's section gives; what they share:

- **Spawns**: through `story/RingRace.gd` `makeAt`: a *Bald Eagle* (`PROSPECTOR-BALD`), faction `racer`, unarmed, and,
  in the events with one, a racing drone ([Racing drone](GLOSSARY.md#racing-drone)), faction `racedrone`, both built new
  and met again whenever the save holds a free code for them (`reEncounterChance` 1).
- **Conditions**:
  - Chaos: not tested.
  - Depth: the event's range.
- **What happens**: the racer hails the player; the drone keeps away from the player and the racers.
- **Conversation** (`comms/conversation/RacerConversation.tscn`, every racer's; `comms/conversation/RaceDrone.tscn`,
  the drone's): "Are you here to challenge {origin/shipname} to a race?"
  - The first time, the racer turns the player's ship down and sends them to its friends at Enceladus ("…Gear yourself
    up and we'll race."), which opens the racing gear (`ringrace` to 1) and gives the achievement *Race Condition*
    (`RACE`); it doesn't check the ship's gear (read in the code).
  - Then, shallower than 22 map km (the lines read the HUD's depth, `maxDepth` 21), "Too much activity going on in the
    rings now. Maybe another time." (`DIALOG_RACE_TOO_MUCH_ACTIVITY`), which it also says while it fears or hates the
    player; from 21 map km, with the drone in sight, the bet: "Entry fee is 250,000 E$ each. I'll transfer it to the
    drone. Whoever can secure it in the cargo bay will get the whole pot."
  - The race: the player who takes the drone into the hold first gets 500,000 E$; if the racer is gone, or the drone
    runs out of remass, the fee comes back.
  - "I'm not geared up for racing…": a *Racing Site* (`POI_RACE_EVENT`) 3 km away a day later, for 7 days, where a
    [`RingRaceWithDrone`](#ringracewithdrone) comes.
  - "Is it for sale?": the racer's *Bald Eagle* for 10,000,000 E$, added to the fleet.
  - Fear or hatred of the player raises Vilcy's hostility, same as the miners' (see [`MinerMining`](#minermining)).
- **Outcome**: the pot or the fee back; the *Bald Eagle* bought; the *Racing Site*.

### RingRaceWithDrone

A race with a racing drone, from 10 map km.

- **Spawns**: a racing drone.
- **Conditions**:
  - Depth: from 10 map km.

### RingRaceInGapCenter

A race with a racing drone, in the middle of the gap.

- **Spawns**: a racing drone.
- **Conditions**:
  - Depth: 268 to 280 map km.

### RingRaceNoDrone

A racer without a drone, so no race.

- **Spawns**: no racing drone.
- **Conditions**:
  - Depth: from 10 map km.
- **Conversation**: the bet needs the drone in sight, so the racer only says it has no drone set up ("…we don't have a
  racing drone set up just now."); the first time, the *Racing Site* and the sale stay.
- **Outcome**: no pot; the *Bald Eagle* bought; the *Racing Site*.

### RingRaceInGap

A race with a racing drone, in the gap.

- **Spawns**: a racing drone.
- **Conditions**:
  - Depth: 248 to 300 map km.

## Rocks and moonlets

This group contains every event that brings unusual rocks: roids aimed at the ship or bunched together, and moonlets
and hollow rocks with something inside.

### AimingAsteroid

One big roid coming straight at the ship.

- **Spawns**: through `story/AimingAsteroid.gd` `makeAt`: a roid of the biggest class (`asteroids/class-11` to `-13`),
  aimed at the player at 25 m/s on top of the ship's own velocity, spinning.
- **Conditions**:
  - Chaos: above 0.
- **What happens**: from 2.4 to 3.8 km away, it closes on the ship at 25 m/s.
- **Conversation**: None.
- **Outcome**: None beyond what it breaks into.
- **See also**: [`AimingAsteroidShower`](#aimingasteroidshower).

### AsteroidCluster

A dense cluster of big roids; a variant of [`AimingAsteroid`](#aimingasteroid).

- **Spawns**: 45 roids, still (`aim` false; the node's `velocity` does nothing then), spread over about 400 m.
- **Conditions**:
  - Chaos: above 0.3.
  - Density: at most 4, 8, 32, 256 and 1000 roids of each class.
- **What happens**: a dense field of big rocks to fly through, or mine.

### AsteroidCollision

Three big roids about to collide; a variant of [`AimingAsteroid`](#aimingasteroid).

- **Spawns**: three roids, each heading for the event's spot at 2.5 m/s as it enters the scene (`clump`), instead of
  for the ship.
- **Conditions**:
  - Chaos: above 0.3.
  - Density: at most 4, 8, 32, 256 and 1000 roids of each class.
- **What happens**: they meet and break up under the impacts (GAME.md [Roid](GAME.md#roid)).

### AimingAsteroidShower

A shower of small roids coming at the ship fast.

- **Spawns**: through `story/AimingAsteroidShower.gd` `makeAt`: 50 roids of the smallest class (`asteroids/class-51`
  to `-59`), aimed at the player at 80 m/s on top of the ship's own velocity, give or take 10 m/s, spinning fast.
- **Conditions**:
  - Chaos: at least 0.3.
  - Density: the ring map's raw density at most 0.5.
- **What happens**: a hail of small rocks reaches the ship within a minute.
- **Conversation**: None.
- **Outcome**: None beyond what they break into.
- **See also**: [`AimingAsteroid`](#aimingasteroid).

### Humongus

A huge hollow rock with uranium crystals inside, and sometimes a pirate hiding by it.

- **Spawns**: through `story/HumongousHollowRock.gd` `makeAt`: `story/HugeHollowRock.tscn` (`story/HugeRock.gd`),
  turning very slowly (a spin stable for its 10 km cell). As it sets up (`HugeRock.gd` `_ready`), its 10 km cell holds
  5 to 24 uranium crystals (`crystalChance` 1), less those already taken from that cell (story `GeodeExcavation-<cell>`,
  one more for each crystal taken in), and, half the time (`pirateChance`, the script's default), except on *Peaceful*
  and once per cell for good (story `GeodePirate-<cell>`), the Ganymedean pirate of [`PirateG4A`](#pirateg4a), armed
  with a *CL-150* mining laser and two *MWG*s here, set to play dead by the rock; at the pirates' default hostility
  its play-dead value (0.5) is below its hate at any range, so it wakes as soon as it sees the player's ship (GAME.md
  [Faction](GAME.md#faction)) and fires within about 444 m.
- **Conditions**:
  - Chaos: above 0.2.
  - Nearby: no other event within 100 km.
- **What happens**: the mystery music plays until its discoveries are made: *Moonlet* (`POI_MOONLET`, with the
  achievement *This is no Moon*, `DISCOVER_MOONLET`), then, inside, *Uranium Caves* (`POI_URANIUM_CAVES`, with the
  achievement *Fissile Goods*, `DISCOVER_URANIUM`), which replaces the *Moonlet* destination there, except within
  10 map km of either edge of the ring, where both stay (GAME.md [Astrogation](GAME.md#astrogation)). A crystal charges
  up under heat and EMP, lasers and *MWG*s included, and when full it pops, scorching everything within 250 m
  (`story/UraniumCrystal.gd`).
- **Conversation**: None (the pirate's own, see [`PirateCombat`](#piratecombat)).
- **Outcome**: the crystals, each an oddity, *Serenity torbernite crystal* (`ODDITY_URANIUM_CRYSTAL`), 40,000 E$; the
  pirate's lifepod; the destinations and achievements.
- **See also**: [`BigMoonletCaves`](#bigmoonletcaves), which counts its crystals with the same story key in the same
  cell.

### Moonlet

A moonlet, and sometimes a pirate hiding by it; a variant of [`Humongus`](#humongus).

- **Spawns**: `story/Moonlet.tscn`, with no crystals, and the pirate one time in five (`pirateChance` 0.2).
- **What happens**: only the destination *Moonlet*, with its achievement: no *Uranium Caves*, no crystals.
- **Outcome**: the destination and its achievement; the pirate's lifepod.

### Addlet

A moonlet with an advertising screen on it; a variant of [`Humongus`](#humongus).

- **Spawns**: `story/Addlet.tscn`, a moonlet with a screen playing a video, with no crystals and no pirate.
- **What happens**: only the destination *Moonlet*, with its achievement.
- **Outcome**: the destination and its achievement.

### BigMoonlet

A big moonlet; a variant of [`Humongus`](#humongus).

- **Spawns**: `story/BigMoonlet.tscn`, four times the mass of `Humongus`'s rock and turning faster (`angular`), with no
  crystals and no pirate.
- **What happens**: only the destination *Moonlet*, with its achievement.
- **Outcome**: the destination and its achievement.

### BigMoonletCaves

A big moonlet with ice caves full of icosahedral ice crystals; a variant of [`Humongus`](#humongus).

- **Spawns**: `story/BigMoonletCaves.tscn`, a big moonlet, same as [`BigMoonlet`](#bigmoonlet)'s, with ice caves: 10 to
  39 ice crystals (`story/ai-sculpt/SculptIcosphere.tscn`) instead of uranium ones, less those already taken from its
  cell (the same story key); no pirate.
- **Conditions**:
  - Chaos: above 0.65.
- **What happens**: inside, *Strange Ice Formation* (`POI_ICE_SCULPTURE`) instead of *Uranium Caves*, with no
  achievement; the ice crystals don't pop.
- **Outcome**: the ice crystals, each an oddity, *Icosahedral ice crystal* (`ODDITY_SCULPT_ICOSPHERE`), 10,000 E$; the
  destinations.
- **See also**: [`BiggerMoonletSpelunker`](#biggermoonletspelunker).

### BiggerMoonletLocust

A big moonlet that hides *The Hive*, drones of the `ai.berserk` faction; a variant of [`Humongus`](#humongus).

- **Spawns**: `story/BigMoonletLocust.tscn`, a big moonlet with 10 to 29 drones (`ships/drone/DroneMikeAI.tscn`)
  instead of crystals, less those already taken from its cell (story `AI-hive-mines-<cell>`), each of the `ai.berserk`
  faction, hostile to the player, the miners, the pirates, the military and minerals, and supportive of `ai`
  (`Factions.gd`), with an *MWG*, playing dead until a ship comes within about 100 m; no pirate. The drones start
  within 75 m of a point inside the moonlet, more of them near it than farther out (its `spawnRadius`,
  `story/HugeRock.gd` `_ready`).
- **Conditions**:
  - Chaos: above 0.35.
  - Destinations: no usable destination of this event (`lockOutMyEvent`).
- **What happens**: spooky music instead of the mystery music; inside, *The Hive* (`POI_HIVE`) instead of
  *Uranium Caves*, with no achievement. The drones wake and attack with EMP. Leaving *The Hive* after entering it sets
  off particles with the same textures as the `Locust` objects of [`LocustSwarm`](#locustswarm), and hides the drones
  in two pockets on later visits (story `AI_SWARM_SPOOKED`, read nowhere else).
- **Outcome**: each drone taken in is an oddity, *Drone tampering evidence reward* (`ODDITY_MIKE_DRONE`), 200,000 E$;
  the destinations.
- **See also**: [`Mikefield`](#mikefield), [`LocustSwarm`](#locustswarm).

### BiggerMoonletSpelunker

A hollow ice moonlet where sculpting lasers carve ice sculptures, guarded by a station, `IRRS-T`, that warns the
player away with a storm that doesn't exist.

- **Spawns**: `story/BiggerMoonletSpelunker.tscn`, through `story/HumongousHollowRock.gd`. `makeAt` sets
  `crystalChance` and `pirateChance` only where the scene's script has them, and `story/BiggerMoonlet.gd` has neither,
  so the node's values do nothing: no crystals, no pirates. Its spin (`angular_velocity`) comes from the spot
  (`locationRandom`).
- **Conditions**:
  - Chaos: above 0.45.
  - Destinations: no usable destination of this event (`lockOutMyEvent`).
  - Nearby: no other event within 100 km (`awayRadius`, the script's default).
- **What happens**:
  - The moonlet: a fixed body of pure ice (`BiggerMoonlet.gd` `getComposition`: H2O only), about 1.8 by 1.9 km, with
    natural caves (crawl tunnels and pockets) and a built section (braced mouths, a junction). Spotlights in each area
    light up only while the player's ship is in it (`story/AreaEnableLights.gd`, which counts only bodies on physics
    layer 21, the one `ship-ctrl.gd` `_setPlayerControll` gives the player's ship). It plays the mystery music until
    its discoveries are made (`BiggerMoonlet.gd` `_process`).
  - Seven ice sculptures (`easters/Skull.gd`), fixed in place, with a very bright LIDAR return (`lidarResponse` 8) and
    a composition of water, Ca and C. They aren't oddities: no reward.
  - The workshop: eight sculpting lasers (`story/ai-sculpt/SculptingLaser.tscn`, `story/SculptingLaser.gd`, built on
    `weapons/laser.tscn`) carve the seventh sculpture, powered by a hidden reactor body (`Workshop`). They switch on
    only while the player's ship is in the workshop area, and each fires only while the first thing on its line is the
    sculpture (`aimingTowardsTarget`), so it holds fire with the player's ship in the way (read in the code, not tried
    in the game).
  - The station (`PhageTheta`, transponder `IRRS-T`): a ship (`ship-ctrl.gd`) of the `ai` faction, independent of it
    (`factionIndependent`), pinned to the moonlet by two joints (`tools/DetachAsSiblingPreservingPins.gd`), so it never
    moves; it has no weapons and no hardpoints, holds 600 t of remass and fades in (`appear`). Its model key,
    `STATION_PHAGE`, has no text in `en.po`; its name comes from its transponder (`Namer.make("ship",
    hash("IRRS-T"))`), the same in every game. It plays the mystery music until the player has met it. The `ai`
    faction is curious towards the player (`Factions.gd`), so it hails the player once its AI notices the ship.
  - Discoveries (`story/Discovery.gd`): flying into the moonlet gives the destination *Moonlet* (`POI_MOONLET`) and the
    achievement *This is no Moon* (`ACHIEVEMENT_DISCOVER_MOONLET`, "Discover a Moonlet"); flying into the workshop gives
    *Airtist's Atelier* (`POI_AIRTIST_WORKSHOP`), which replaces that *Moonlet* destination there (`override`,
    `supersede`), except within 10 map km of either edge of the ring, where both stay (GAME.md
    [Astrogation](GAME.md#astrogation)).
- **Conversation** (`comms/conversation/PhageThetaConversation.tscn`): the station opens with "Greetings,
  {target/shipname}: An electromagnetic storm is forecasted for our location, potentially disrupting navigation and
  communication. Detouring is recommended for your protection." (`DIALOG_PHAGE_THETA_WELCOME_EXCUSE_STORM`). Every
  station line's key ends in `_EXCUSE`, and nothing in the scene makes a storm. The player can ask, each once:
  whether it trades remass (no; then what operations: research it can't detail), that the sensors show nothing
  (predictive models), when the storm hits (within hours), how long it lasts (weeks), and, only while the Airtist's
  Atelier is a usable destination (`poiRequire`), "What's the deal with the cave with ice sculptures?" ("an
  environmental impact study", access restricted). "Understood {target/transponder}, {origin/shipname} vacating the
  area." ends it. After each answer the questions not yet asked come back; with no reply in 30 s (3 s while the player
  astrogates away; `timeout`, `ship-ctrl.gd` `aiHandleImpatience`) it sends "Urgent update, {target/transponder}: The
  electromagnetic storm forecast has intensified, creating extreme navigational hazards. Immediate detour is crucial
  for your safety." (`DIALOG_PHAGE_THETA_WELCOME_EXCUSE_STORM_IMPATIENT`) and hangs up. No line changes anything; the
  player can hail it again (`talksMultipleTimes`), and the questions asked stay used while that station is in the
  scene.
- **Outcome**: the destinations *Moonlet* and *Airtist's Atelier*, and the achievement *This is no Moon*. Nothing else:
  no oddity, no reward, no story flag.
- **See also**: [`InRingRefuelling`](#inringrefuelling) (the Phage-class stations that do trade remass),
  [`RingStorm`](#ringstorm) (a real storm), [`BigMoonletCaves`](#bigmoonletcaves).

### Thrusteroid

A huge rock pushed by eight engines, flying out of the ring.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/Thrusteroid.tscn`, a ship (`ship-ctrl.gd`) built
  into a hollow rock, with eight *Experimental NPMP* engines, no transponder (UIO on the OMS *Pilot* tab), independent
  of its faction.
- **Conditions**:
  - Chaos: above 0.4.
  - Density: at most 64, 48, 32, 32 and 32 roids of each class.
  - Nearby: no other event within 50 km.
- **What happens**: it flies towards the ring's near edge at 30 m/s, spinning; its mass and its eight exhausts are the
  danger. No discovery, no music.
- **Conversation**: None.
- **Outcome**: None.
- **See also**: None.

## Stations and habitats

This group contains every event that brings a station: the Phage-class stations, Obonto's habitats and the wreck of
the first of them, and *The Space Bar*.

### InRingRefuelling

*Phage-Class Station Alpha*, an autonomous AI station that sells remass at its docking arms.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/InRingRefuelling.tscn`, a station of the `ai`
  faction that stays put, transponder `IRRS-A`, with two docking arms; its discovery set to this event and to
  *Phage-Class Station Alpha* (`POI_PHAGE_STATION_01`).
- **Conditions**:
  - Chaos: above 0.
  - Density: at most 32, 30, 28, 26 and 24 roids of each class.
  - Destinations: *Phage-Class Station Alpha* not usable.
  - Nearby: no other event within 100 km.
- **What happens**: its discovery gives the destination and the achievement *Modern Artifacts* (`DISCOVER_PHAGE`). A
  player's ship docked at its arms takes on water remass at up to 500 kg/s, at 1 E$ per kg times the station's price
  multiplier, until full or out of money, with no conversation needed (`story/InRingRefuelling.gd`).
- **Conversation** (`story/PhageConversation.tscn`): "This is autonomous mineral processing station
  {origin/transponder}. State your business {target/transponder}."
  - "Do you sell reaction mass?": "H2O reaction mass available at 1E$ per kg. Dock at arms to commence transaction."
    With the `AGENDA_ANDROID` crew member in the crew, an employee discount code may bring the price down to 0.1 E$
    per kg (`setDiscountTo`), or have expired, by a pick stable for the spot and the week.
  - Asking whether it is an AI sets `story.ai.phage.c2`, which opens a line about sentience.
  - "I don't do business with two-bits.": its support drops.
  - The rest explains it (mineral extraction, water sold for "independent profit", the classes of AI); crew agendas
    react, and one exchange gives the achievement *Short Circuit* (`CREW_SHORTCIRCUT`).
- **Outcome**: remass; the destination and its achievement.
- **See also**: [`BiggerMoonletSpelunker`](#biggermoonletspelunker) (the Phage-class station that doesn't trade),
  [`PhageInTransit`](#phageintransit).

### InRingRefuelling2

*Phage-Class Station Beta*; a variant of [`InRingRefuelling`](#inringrefuelling).

- **Spawns**: transponder `IRRS-B`, its discovery set to *Phage-Class Station Beta* (`POI_PHAGE_STATION_02`).
- **Conditions**:
  - Destinations: *Phage-Class Station Beta* not usable.

### InRingRefuelling3

*Phage-Class Station Gamma*; a variant of [`InRingRefuelling`](#inringrefuelling).

- **Spawns**: transponder `IRRS-C`, its discovery set to *Phage-Class Station Gamma* (`POI_PHAGE_STATION_03`).
- **Conditions**:
  - Destinations: *Phage-Class Station Gamma* not usable.

### PhageInTransit

A Phage-class station on the move, `IRRS-F`.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/PhageTransit.tscn`, a Phage-class station of the
  `ai` faction under its own power, transponder `IRRS-F`, with no docking arms and no discovery (the node's
  `POI_PHAGE_STATION_03` does nothing; read in the code).
- **Conditions**:
  - Chaos: above 0.
  - Density: at most 32, 30, 28, 26 and 24 roids of each class.
  - Nearby: no other event within 100 km.
- **What happens**: it flies on its course.
- **Conversation** (`comms/conversation/PhageInTransitConversation.tscn`): "This is the autonomous mineral processing
  station {origin/transponder}. Transit in progress. Please stand clear." Nothing changes.
- **Outcome**: None.
- **See also**: [`InRingRefuelling`](#inringrefuelling).

### DestroyedHabitat

The wreck of SRA-01, an Obonto habitat (*Habitat - Obonto One*), with frozen bodies around it and a beacon still
looping a message.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/habitat/DestoryedHabitat.tscn`, faction
  `helpless`, transponder `SRA-01`, with a talking beacon (`story/DeadTalkingBeacon.tscn`, code `SRA-01-CC<n>`), and 0
  to 19 frozen bodies around it, while no body from any destroyed habitat has been taken in yet: the first one taken
  sets the story `DestroyedHabitat` to 1, and no more come, here or at any later wreck.
- **Conditions**:
  - Chaos: above 0.4.
  - Density: at most 32, 24, 16, 16 and 16 roids of each class.
  - Destinations: no usable destination of this event (`lockOutMyEvent`).
  - Nearby: no other event within 100 km.
- **What happens**: its discovery gives the destination *Habitat Wreckage* (`POI_DESTROYED_HABITAT`) and the achievement
  *Paradise Lost* (`DISCOVER_DESTROYED_HABITAT`). The bodies play spooky music; taking one in gives the achievement
  Frozen for Eternity (`DISCOVER_FROZEN_BODY`).
- **Conversation** (`story/DestroyedHabitat.tscn`): the beacon talks only to the crew member looking for their sibling
  (GAME.md [EVA](GAME.md#eva)), with a looped warning from the habitat ("…we're under attack. They look like pirates,
  but I'm not so sure. I'm evacuating with one of the miners…"), which moves their story to 2. With no such crew member,
  it is silent.
- **Outcome**: the bodies, each an oddity, *Evidence gathering reward* (`ODDITY_DEAD_BODY`), 20,000 E$; the destination
  and the achievements.
- **See also**: GAME.md [Frozen bodies](GAME.md#frozen-bodies); [`DeadBody`](#deadbody), [`Habitat03`](#habitat03)
  (whose conversation can give this wreck's spot).

### Habitat03

*Habitat - Obonto Three*, a habitat of Obonto's that trades for ore.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/habitat/Habitat.tscn`, a station of the `obonto`
  faction, independent of it, that stays put, with six *MWG* turrets and three docking arms for trade; transponder
  `SRA-03`, named *Habitat - Obonto Three*, its discovery set to *Habitat - Obonto Three* (`POI_HABITAT_03`).
- **Conditions**:
  - Chaos: above 0.
  - Density: at most 2, 4, 32, 128 and 256 roids of each class.
  - Destinations: *Habitat - Obonto Three* not usable.
  - Nearby: no other event within 1,000 km.
- **What happens**: its discovery gives the destination and the achievement *Space Odyssey* (`DISCOVER_HABITAT`). Once
  a trade is agreed, a docked player's ship has that processed ore pumped out of its hold at 1,000 kg/s, paid at the
  agreed multiple of the day's market price; each sale raises the habitat's support and eases its fear and hostility
  (`story/habitat/TradingHub.gd`). Its arms throw out a ship it fears or hates, and its turrets defend it.
- **Conversation** (`comms/conversation/HabitatConversation.tscn`):
  - What it needs: processed Fe, Pd, Pt or V at twice the market price ("Welcome {target/shipname}. Do you have
    processed iron for trade? Our frame could use some reinforcing."), or, desperate, at five times it.
  - "Agreed {target/transponder}, stand by for docking." (or "Nothing on board right now, but we'll mine out some for
    you."): agrees the trade.
  - "I hear you can license out point defense systems." (after a miner's hint, `hardware.nakamura` 1 to 4, once): not
    yet, or 800,000 E$, or free with strong support; agreed, `hardware.nakamura` goes to 5, which opens the *NDPT-4205*
    turrets at the *Equipment* screen (`enceladus/Upgrades/WeaponSlotUpgrade.tscn`). With strong support it can offer
    the licence itself.
  - With the destroyed habitat known, telling them of it (`sra01.destroyed` to 5) raises their support.
  - The crew member looking for their sibling: where SRA-01 is (*Habitat - Obonto One*, `POI_HABITAT_01`, 400 km deeper,
    for 24 h, where [`DestroyedHabitat`](#destroyedhabitat) comes), and whether their sibling is there (story to 5,
    with a message).
  - Angered ("Watch your fire {target/shipname}!", "Get the hell out…"): an apology, with or without 10,000 E$, eases
    it; or the habitat posts a weregild ("We'll let the Vilcy handle you. We are posting a weregild."), which raises
    Vilcy's hostility towards the player.
  - Docked, it may say it will relocate soon, which forgets its destination, so it can come again at random.
- **Outcome**: ore sold at two or five times its price; the point defence licence; the destinations; the achievement.
- **See also**: [Habitat](GLOSSARY.md#habitat); [`Habitat02`](#habitat02), [`Habitat07`](#habitat07).

### Habitat02

*Habitat - Obonto Two*, an armed habitat drifting deeper into the ring; a variant of [`Habitat03`](#habitat03).

- **Spawns**: `story/habitat/HabitatArmed.tscn`, with six *MPI Railgun MkI* turrets that cover twice the range instead
  of the *MWG*s, drifting deeper at 10 m/s; once its destination is known, `story/habitat/HabitatArmedStatic.tscn`,
  which stays put (`knownRock`). Transponder `SRA-02`, named *Habitat - Obonto Two*, its discovery set to it
  (`POI_HABITAT_02`).
- **Conditions**:
  - Chaos: above 0.4.
  - Destinations: *Habitat - Obonto Two* not usable.
- **What happens**: its railguns defend it from farther out.
- **See also**: no line gives this habitat as a destination.

### Habitat04

*Habitat - Obonto Four*; a variant of [`Habitat03`](#habitat03).

- **Spawns**: transponder `SRA-04`, named *Habitat - Obonto Four*, its discovery set to it (`POI_HABITAT_04`).
- **Conditions**:
  - Destinations: *Habitat - Obonto Four* not usable.

### Habitat05

*Habitat - Obonto Five*; a variant of [`Habitat03`](#habitat03).

- **Spawns**: transponder `SRA-05`, named *Habitat - Obonto Five*, its discovery set to it (`POI_HABITAT_05`).
- **Conditions**:
  - Destinations: *Habitat - Obonto Five* not usable.

### Habitat06

*Habitat - Obonto Six*; a variant of [`Habitat03`](#habitat03).

- **Spawns**: transponder `SRA-06`, named *Habitat - Obonto Six*, its discovery set to it (`POI_HABITAT_06`).
- **Conditions**:
  - Destinations: *Habitat - Obonto Six* not usable.

### Habitat07

*Habitat - Obonto Seven*, just built and short of remass; a variant of [`Habitat03`](#habitat03).

- **Spawns**: `story/habitat/HabitatInConstruction.tscn` the first time, a habitat without remass or spin; once it has
  spawned once (`single`: its spot registered, known or not), the finished habitat. Transponder `SRA-07`, named
  *Habitat - Obonto Seven*, its discovery set to it (`POI_HABITAT_07`).
- **Conditions**:
  - Chaos: above 0.3.
  - Destinations: *Habitat - Obonto Seven* not usable.
- **Conversation**: while unfinished (`comms/conversation/HabitatConversationConstruction.tscn`): "{target/shipname},
  can you sell us 5,000 kg of reaction mass? We just finished construction and our shipment is late. We'll pay ring
  rates." (once): agreed, it draws 5,000 kg of the ship's remass, a little more at most, at ten times the market price
  of water; angered, same as [`Habitat03`](#habitat03).
- **Outcome**: while unfinished, about 5,000 E$ for the remass.

### SpaceBar

*The Space Bar*: a bar in a moonlet, with music for docked ships.

- **Spawns**: through `story/InstanceWithChance.gd` `makeAt`: `story/SpaceBar.tscn`, a ship (`ship-ctrl.gd`) built
  into a rock, independent of its faction, with three hidden docking arms that trade nothing.
- **Conditions**:
  - Chaos: above 0.2.
  - Density: at most 64, 48, 32, 32 and 32 roids of each class.
  - Destinations: no usable destination of this event (`lockOutMyEvent`).
  - Nearby: no other event within 100 km.
- **What happens**: the destination *Moonlet*, with its achievement, then *The Space Bar* (`POI_SPACE_BAR`), which
  replaces it there (except within 10 map km of either edge of the ring, where both stay: GAME.md
  [Astrogation](GAME.md#astrogation)), with the achievement *A little break* (`DISCOVER_SPACE_BAR`). While the player's
  ship is docked, the bar's own song plays (`story/PlayMusicWhenDocked.gd`).
- **Conversation** (`comms/conversation/SpaceBarConversation.tscn`, also on docking): "Welcome to the Space Bar,
  {target/shipname}. What can I get you?" "Yeah, we could sure use some R&R. Round of drinks on me." costs 200 E$ and
  lifts every crew member's morale, once per visit.
- **Outcome**: crew morale; the destinations and achievements.
- **See also**: None.

## Beacons and calls

This group contains every event that brings a beacon or a call: the claim beacons, the crew's chatter, the salvage
broadcast, and the unseen beacons of a ring storm and a Xaser burn.

### ClaimBeacon-1

The player's own *B8 Claim Beacon*, from the right-hand cradle, back at its claim.

- **Spawns**: through `story/ClaimBeacon-1.gd` `makeAt`: `ships/drone/ClaimBeacon-alpha.tscn`, faction `player`, with
  the code the ship's cradle gives it (`<ship>-CB<n>`, from the ship flown now), or a silent stand-in
  (`story/DummyBeacon.tscn`) when a beacon with that code is already in the scene. As it enters the scene, the next
  random event comes about 30 s later (`oddityCounter` set near `odditiesEvery`), once per dive (`singleEvent`).
- **Conditions**:
  - Chaos: not tested.
  - Other: never on the playlist (`canBeAt` is false); it comes only at the claim the beacon established, Excavation
    Claim Alpha (`POI_CLAIM_ALPHA`).
- **What happens**: while the claim is known, the cradle starts empty (`ships/modules/ClaimDroneDock-R.tscn`,
  `lockOutWithPoi`), since the beacon is out at its claim.
- **Conversation** (`comms/conversation/ClaimDroneConversation.tscn`): "Beacon ready. Connect for claim options.", from
  10 to 2990 km deep (the lines' depth) and with no other claim beacon in sight; the claim for 15,000, 30,000 or
  60,000 E$ (the 15,000 one needs no money at hand: read in the code, not tried in the game) sets the beacon to the
  player's faction, gives the achievement *I'll be Back* (`PLAYSTYLE_B8BACK`) and a destination at the beacon for 15,
  30 or 60 days, which brings this event back there. Back at a claim, the player can extend it for the same prices
  or cancel it. A claim conflict (another claim beacon in sight) or a spot outside those depths sends the beacon home.
- **Outcome**: the excavation claim and the achievement.
- **See also**: [`ClaimBeacon-2`](#claimbeacon-2), [`ClaimBeaconForeign`](#claimbeaconforeign).

### ClaimBeacon-2

The player's *B8 Claim Beacon* from the left-hand cradle; a variant of [`ClaimBeacon-1`](#claimbeacon-1).

- **Spawns**: `ships/drone/ClaimBeacon-beta.tscn`.
- **Conditions**:
  - Other: it comes only at *Excavation Claim Beta* (`POI_CLAIM_BETA`).
- **What happens**: the left-hand cradle (`ships/modules/ClaimDroneDock-L.tscn`) starts empty instead.
- **Conversation**: for *Excavation Claim Beta*.

### ClaimBeaconForeign

A miner's *K37 TNTRL* with its own claim beacon.

- **Spawns**: through `story/ClaimBeaconForeign.gd` `makeAt`: a *K37 TNTRL* of the `civilian` faction (a random used
  build) and its claim beacon (`ships/drone/ClaimBeaconForeign.tscn`, faction `civilianclaim`, code `<miner>-CB<n>`).
- **Conditions**:
  - Chaos: above 0.3.
  - Nearby: no other event within 10 km.
- **What happens**: the miner digs by its beacon; while the beacon is still of the `civilianclaim` faction, it blocks
  the player's own claim there (see [`ClaimBeacon-1`](#claimbeacon-1)).
- **Conversation** (`comms/conversation/ClaimBeaconForeignConversation.tscn`): "Attention {target/shipname}. You are
  violating a registered excavation claim. Please leave the area. This incident will be reported." Nothing is
  reported; the beacon turns `civilian`, and no longer blocks a claim. The miner's conversation is
  the same as [`MinerMining`](#minermining)'s.
- **Outcome**: None.
- **See also**: [`ClaimBeacon-1`](#claimbeacon-1), [`MinerMining`](#minermining).

### InterCrewBanter

The crew talking among themselves: chatter, crew agenda scenes, and tips that give a destination.

- **Spawns**: through `story/InterCrewBanter.gd` `makeAt`: the default beacon, `story/TighbeamBeacon.tscn`, unseen,
  whose lines the crew members speak (`agendaNPC`).
- **Conditions**:
  - Chaos: above 0.
  - Other: its lines need a crew member to say them, so a captain flying alone hears nothing.
- **What happens**: a crew member speaks on the comms line.
- **Conversation** (`comms/conversation/InterCrewBanter.tscn`, a pick that is truly random):
  - Tips (weight 0.1 each, 0.2 for the Big Bad Wolf, against 1 for the agenda lines): a destination 10 to 100 km away,
    for 24 h, for one use, where the event comes whatever its `canBeAt` says:
    - a *Big Lidar Contact* (`POI_BIG_CONTACT`): "Hey, captain. Just before we left, I saw a post on RingChan that
      someone got a big LIDAR hit in this area…" for [`DestroyedHabitat`](#destroyedhabitat) or a habitat from
      [`Habitat03`](#habitat03) to [`Habitat07`](#habitat07), or "Hey, I have music on the radio…" for a habitat, each
      while that place isn't known; "Hey, captain, I was having a drink with a friend. They assayed a big iceroid out
      this way…" for [`Humongus`](#humongus), [`Moonlet`](#moonlet), [`SpaceBar`](#spacebar) or a Phage-class station
      ([`InRingRefuelling`](#inringrefuelling) 1 to 3), each while not known;
    - a *Radar Anomaly* (`POI_ANOMALY`): "Before we left, I saw SAR report a derelict they couldn't take back - it
      shouldn't be far from us…" for a [`Derelict`](#derelict), a [`PirateTrap`](#piratetrap) or a
      [`Minefield`](#minefield); "What was that thing? Did you see that flash on the visfeed?" for a miner
      ([`MinerMining`](#minermining) and its kin), the [`BigBadWolf`](#bigbadwolf) or a
      [`PirateCombat`](#piratecombat), whatever the difficulty.
  - The crew member looking for their sibling, at the end of the research logs: the *Radar Anomaly* 1,000 km away where
    [`DerelictSisterShip`](#derelictsistership) comes.
  - Crew agendas and salaries: an underpaid crew member asks for a raise (20 % and morale up, or morale down and maybe
    leaving at the station); the ex-pirate, the singer, the cat owner (a fire in the machinery that does EMP and heat
    damage to the ship, the achievement for a ship's cat, `SHIP_CAT`), the one who needs money (an advance of 5,000
    E$, sick leave, a raise), each moving their own story (GAME.md [EVA](GAME.md#eva)).
- **Outcome**: the destinations; crew salaries, morale and leave.
- **See also**: GAME.md [EVA](GAME.md#eva), [Comms line](GAME.md#comms-line); [`InterCrewBanter2`](#intercrewbanter2) to
  [`InterCrewBanter5`](#intercrewbanter5), the same chatter: five entries on the playlist make it the commonest event.

### InterCrewBanter2

A second entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where
nothing differs.

### InterCrewBanter3

A third entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where
nothing differs.

### InterCrewBanter4

A fourth entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where
nothing differs.

### InterCrewBanter5

A fifth entry of the crew's chatter on the playlist; a variant of [`InterCrewBanter`](#intercrewbanter) where
nothing differs.

### SalvageCall

The broadcast of *Scrapwright Recovery Operations*, listing derelicts to recover.

- **Spawns**: through `story/InterCrewBanter.gd` `makeAt`: `story/SalvageBeacon.tscn`, an unseen beacon of the `helper`
  faction (code `SE1-SG`; its lines show `SE1-SRO`).
- **Conditions**:
  - Chaos: above 0.
  - Other: only while the *Scrapwright Recovery Operations* subscription runs (`serviceCooldown`, the *Services* row's
    cooldown; GAME.md [Salvage](GAME.md#salvage)).
- **What happens**: it broadcasts to the player's ship.
- **Conversation** (`comms/conversation/SalvageBanter.tscn`): one of five openings, then up to three derelicts, each a
  destination Salvage: {ship name} (`POI_SALVAGE`) 100 to 1,600 km away, for 24 h, for one use, named after a random
  ship. Each listing is one of 50 lines of equal weight, three per derelict model (two for the *Antonoff-Titan K225-BB*,
  none for the *K44 MHFTR Prototype*), offered only if, at one of three random spots, that model's event passes
  `canBeAt` and no other event is within 50 km (`poiMustBeValid`, `poiMustBeAlone`). After two listings a goodbye
  becomes likely; with none left to offer it ends sooner, so a broadcast lists 0 to 3. At the spot, the derelict
  comes without a further roll, under the name the broadcast gave.
- **Outcome**: the derelicts' destinations.
- **See also**: GAME.md [Salvage](GAME.md#salvage); [`Derelict`](#derelict) and its variants;
  [`SalvageCall2`](#salvagecall2) and [`SalvageCall3`](#salvagecall3), the same broadcast: three entries on the playlist
  make it come three times as often.

### SalvageCall2

A second entry of the same broadcast on the playlist; a variant of [`SalvageCall`](#salvagecall) where nothing
differs.

### SalvageCall3

A third entry of the same broadcast on the playlist; a variant of [`SalvageCall`](#salvagecall) where nothing
differs.

### RingStorm

A ring storm: electric arcs that jump between nearby rocks and ships, burning and shorting what they touch.

- **Spawns**: through `story/InterCrewBanter.gd` `makeAt`: `story/StormBeacon.tscn`, an unseen beacon that holds
  still, with six storm makers (`story/RingStormManager.tscn`): two that make their arcs up to 1.5 km from it, two up to
  1 km and two up to 500 m (`stormArea`), each more often near the beacon than far from it.
- **Conditions**:
  - Chaos: above 0.35.
- **What happens**: each storm maker picks a spot, and a line through it that turns by up to about 3° a second, and
  looks up to 250 m each way along it. Where the first thing each way is a roid or a ship, two different ones whose
  centres are more than 7.5 m apart, an arc forms between them: a corona that does a little damage while it charges, for
  3 s (the two makers that reach 1.5 km), 2 s (1 km) or 1 s (500 m), then a discharge for up to 2 s, of 250,000 to
  500,000 a second (250 to 500 MW), as both EMP and heat, to both ends: in full when their centres are 250 m apart or
  more, down to a quarter at 62.5 m or less (`RingStormManager.gd` `_physics_process`). Chunks are never hit, and one in
  the way stops the arc. It doesn't keep its ends: each frame it only needs the first thing each way to be a roid or
  a ship, two different ones more than 7.5 m apart, so one that comes first along the line takes over that end, with the
  charge built so far. It breaks as soon as that fails or something covers the spot, and after its discharge; the maker
  then moves to another spot. A spot with nothing to arc between is dropped for another in the next physics frame, so
  each maker tries a new spot every frame until it finds one, and a storm forms its arcs more often at a higher physics
  rate (GAME.md [Physics rate](GAME.md#physics-rate); read in the code, not tried in the game).
  - The EMP works as any other, less a ship's EMP shielding (GAME.md [EMP](GAME.md#emp)). The heat, which no
    shielding stops, makes thrusters fire by themselves, up to half power (`sfx/thruster.gd` `_on_energy_hit`), warps
    the barrels of mass drivers and the dishes of *MWG*s (*Warped barrel*, *Warped dish*), overheats the HUD
    (*Overheat*), and heats the reactor, the more the closer the arc lands to it (`Reactor.gd` `_on_thermal`): a
    running fission reactor can pass its meltdown temperature and explode, which loses the ship (GAME.md
    [Reactor](GAME.md#reactor)). A reactor that is off and cold, as a derelict's is, doesn't heat while it stays so.
  - The storm never ends by itself: it lasts until its beacon leaves the scene, once the player's ship is more than
    12 km from it (`AsteroidField.tscn` `DespawnObserver`). So it can outlive the event that brought it, and hit the
    ships of a later event that spawns within its reach.
- **Conversation**: None.
- **Outcome**: None.
- **See also**: the [derelicts](#derelicts) and [`RescueOperation`](#rescueoperation) (a derelict sometimes comes with
  the same storm), [`BiggerMoonletSpelunker`](#biggermoonletspelunker) (a storm warned of that never comes), the
  *SPC Gungnir* (its shot leaves smaller storms of the same makers where it lands: GAME.md [Weapons](GAME.md#weapons)).

### XaserBurn

A Xaser burn: an orbital insertion path that the burn sweeps once no ship is in it.

- **Spawns**: through `story/InterCrewBanter.gd` `makeAt`: `story/XaserBeacon.tscn`, an unseen beacon (code `SE1`) that
  scans a strip 4 km long and 200 m wide around it (`story/XaserScan.tscn`) and burns it (`story/XaserBurn.gd`).
- **Conditions**:
  - Chaos: above 0.
  - Nearby: no other event within 10 km.
- **What happens**: after 120 s with no ship found in the strip, the burn sweeps it, doing heavy heat damage to
  everything it touches; a ship found in the strip stops it and restarts the count.
- **Conversation** (`comms/conversation/XaserBurnConversation.tscn`): "Attention {target/transponder}! You are entering
  an orbital insertion path. Stay clear of the XASER burn.", then that Enceladus Corp. won't be held responsible, and
  that the message is automated. Nothing changes.
- **Outcome**: None beyond the roids it breaks.
- **See also**: None.

## Minefields and swarms

This group contains every event that brings a swarm: mines, rogue drones or the `Locust` objects.

### LocustSwarm

Three `Locust` objects that settle on roids and break them apart.

- **Spawns**: through `story/LocustSwarm.gd` `makeAt`: three `Locust` objects (`story/Locust.tscn`, bodies of no ship
  model, seen as particles), which collide with nothing,
  scattered over a square about 210 m across ([How events are picked](#how-events-are-picked), the spot).
- **Conditions**:
  - Chaos: above 0.45.
  - Nearby: no other event within 10 km.
- **What happens**: they hop from roid to roid, settle on one and break it apart (about 50,000 kinetic damage a second
  after 20 s), until they have done 3,000,000 in all; they never harm a ship. Their own music plays while they are on
  screen.
- **Conversation**: None.
- **Outcome**: the chunks of the roids they break.
- **See also**: [`BiggerMoonletLocust`](#biggermoonletlocust).

### Minefield

Pirate mines: drones that play dead, then flee and blow up.

- **Spawns**: through `story/Minefield.gd` `makeAt`: 8 to 11 mine drones (`ships/drone/DroneMine.tscn`; `minesMax`
  never reached), of the `pirate` faction, with no weapon, scattered over a square about 340 to 400 m across
  ([How events are picked](#how-events-are-picked), the spot).
- **Conditions**:
  - Chaos: above 0.4.
  - Difficulty: never on *Peaceful* (`hostile`); on *Balanced*, no minimum (both set to 0).
  - Other: at most four ships in the scene (`shipLimit`).
- **What happens**: each plays dead with its reactor off (GAME.md [Faction](GAME.md#faction)). Undamaged and at the
  pirates' default hostility, it wakes when the player's ship comes within 500 m, though it sees 800 m. Having no
  weapon, it then flees from the ship (`hasWeapon`), while its reactor, set above its meltdown temperature, overheats
  and explodes some seconds later, likely away from the ship (read in the code, not tried in the game). It stays
  asleep while the pirates' hostility towards the player is 0.4 or less, while it is damaged (a system at 25 % or
  worse), or while the player's ship is helpless (out of remass, it counts as `helpless`, which pirates support).
- **Conversation**: None.
- **Outcome**: a mine taken in while still dormant is an oddity, *Drone tampering evidence reward*
  (`ODDITY_MINE_DRONE`), 200,000 E$.
- **See also**: [`Mikefield`](#mikefield); crew chatter gives it at a *Radar Anomaly*
  ([`InterCrewBanter`](#intercrewbanter)).

### Mikefield

Pirate drones with microwave emitters, playing dead until a ship comes close; a variant of [`Minefield`](#minefield).

- **Spawns**: 4 to 7 drones (`ships/drone/DroneMike.tscn`), with an ordinary reactor and an *MWG*, instead of the mines,
  over a square about 240 to 320 m across.
- **What happens**: once woken, they close in and fire their *MWG* within about 444 m instead of fleeing, and they
  don't blow up; a drone whose *MWG* is broken flees instead.

### Companions

Rogue NT Mining Companions, harmless and chatty; a variant of [`Minefield`](#minefield).

- **Spawns**: 3 or 4 rogue mining drones (`ships/drone/CargoScoopFree.tscn`), of the `ai` faction, instead of the
  mines, over a square about 210 to 240 m across.
- **Conditions**:
  - Difficulty: not a combat event (`hostile` false): any difficulty, with no minimum.
- **What happens**: they wander, curious about the player.
- **Conversation** (`comms/conversation/CargoScoopFree.tscn`): one-liners ("Organics, ew.", "I used to be a miner like
  you, then I got a microwave in my CPU."). Nothing changes.
- **Outcome**: each taken in is an oddity, *Rogue drone recovery fee* (`ANOMALY_COMPANION`), 75,000 E$.
- **See also**: GAME.md [Drones](GAME.md#drones) (the *NT Mining Companion*).

## Floating objects

This group contains every event that brings something adrift worth picking up: a lifepod, a cargo container, frozen
bodies, a Singularity Core or a car.

### LifepodIsFloating

A lone lifepod drifting with its Morse beacon calling for help.

- **Spawns**: through `story/LifepodIsFloating.gd` `makeAt`: a `ships/Lifepod.tscn`, drifting very slowly, with no
  remass, so in the `helpless` faction, and no transponder of its own (a lone one gets a random code from
  `ships/LifepodFeedback.gd`, GAME.md [Lifepod](GAME.md#lifepod)).
- **Conditions**:
  - Chaos: any (`canBeAt` always passes).
- **What happens**: its Morse beacon sends "SOS please help supplies low SOS" (`LifepodFeedback.gd`); it talks only
  once it is in a ship's hold or docked to the player.
- **Conversation** (`comms/conversation/LifepodConversation.tscn`): lines that change nothing ("Lifepod logs
  corrupted. Service required.", …), and lines for crew agendas (GAME.md [EVA](GAME.md#eva)): with the
  `AGENDA_ANDROID` crew member (`AGENDA_ANDROID_LIFEPOD_LOGS`, at `g4a.security` 2) a smartpad that moves
  `g4a.security` to 5, for the infiltration of the Ganymedean station (see [`PirateStation`](#piratestation)); with the
  cat owner, a manual hookup that sets `agenda.AGENDA_HAS_CAT` to 1; with the crew member looking for their sibling
  (`AGENDA_LOOKING_FOR_SIBLING_POD`, once, their story at 5 to 9), the next entry of a research log, each moving the
  story on by one, the last to 10, which leads to [`DerelictSisterShip`](#derelictsistership).
- **Outcome**: a lifepod, an oddity: *Lifepod rescue reward* (`ODDITY_LIFEPOD`), 50,000 E$, when it comes back in the
  hold or held by the arm; bringing it in eases the `civilian` faction's hostility (`hostilityHitWhenEncelading`).
- **See also**: GAME.md [Lifepod](GAME.md#lifepod); [`PirateTrap`](#piratetrap) (a lifepod as bait),
  [`StoragePod`](#storagepod).

### StoragePod

A pirate cargo container loose in the rings, full of processed ore, that runs from the player.

- **Spawns**: same as [`LifepodIsFloating`](#lifepodisfloating), with `ships/drone/StoragePodRogue.tscn`: a storage
  pod of the `pirate` faction (so no transponder), with 1,000 kg of remass, which, as it enters the scene, gets up to
  15 t of each of Be, Fe, Pd, Pt, V and W at random (`processedCargo`; up to 90 t in all). `processedCargoMin` has no
  effect (`addProcessedCargo`, read in the code).
- **Conditions**:
  - Chaos: any.
- **What happens**: it plays the mystery music until found. Its AI flies it while nothing is near and stops while
  something is within 30 m (its `DisableAI` module); it heads out of the ring as its remass runs low. Its ore goes to
  the player's cargo when it comes back in the hold or held by the arm, or when one of the player's cargo container
  docks claims it.
- **Conversation**: the cargo containers' returning chatter (`comms/conversation/CargoContainer.tscn`), which changes
  nothing.
- **Outcome**: the processed ore. It isn't an oddity, and never joins the fleet (built from a scene, it has no
  Shipyard config for `CurrentGame.addShip`).
- **See also**: [`PirateCombat`](#piratecombat), whose ore deal gives a destination for this event.

### DeadBody

Frozen bodies drifting around a beacon that talks.

- **Spawns**: through `story/DeadBody.gd` `makeAt`: a talking beacon (`story/DeadTalkingBeacon.tscn`) with a random
  code, and 2 to 9 bodies (`nrMin`, `nrMax`, the latter never reached), each a different one of
  `story/body1.tscn`–`body10.tscn`, drifting together and spinning. Each body's transponder is the beacon's plus its
  initials, its name a random crew name (GAME.md [Frozen bodies](GAME.md#frozen-bodies)).
- **Conditions**:
  - Chaos: above 0.2.
  - Dates: 25 to 29 October, 31 October and 1 November (not 30 October; `times`), on which it spawns at any chaos.
- **What happens**: the bodies play spooky music while loose; taking one in gives the achievement *Frozen for Eternity*
  (`DISCOVER_FROZEN_BODY`, "Find a frozen body").
- **Conversation** (`story/DeadAreTalking.tscn`): only lines for crew agendas, so with none of them aboard the beacon
  says nothing. The `AGENDA_ANDROID` crew member: "All these lives lost, like tears in rain." The crew member looking
  for their child, at the start of that story: they think it is their child's ship (story to 2, morale down), then find
  the child isn't among the bodies (morale up).
- **Outcome**: each body is an oddity, *Evidence gathering reward* (`ODDITY_DEAD_BODY`), 20,000 E$.
- **See also**: GAME.md [Frozen bodies](GAME.md#frozen-bodies); [`DestroyedHabitat`](#destroyedhabitat).

### Singularity

A Singularity Core floating free among iron chunks, pulling things in and burning them with EMP.

- **Spawns**: through `story/Singularity.gd` `makeAt`: the core (`story/SingularityCore.tscn`) and 2 to 9 Fe chunks
  (`mineral-fe-1` to `-7`), all drifting together.
- **Conditions**:
  - Chaos: above 0.5.
  - Nearby: no other event within 20 km.
- **What happens**: the core pulls objects in and pushes back those that come close, puts out EMP on everything near
  it and plays the mystery music (GAME.md [HYBRID](GAME.md#hybrid)).
- **Conversation**: None.
- **Outcome**: the Singularity Core, an oddity, *Research material* (`ODDITY_SINGULARITY_CORE`), 1,000,000 E$, and the
  achievement *A touch of Singularity* (`TOUCH_SINGULARITY`) when taken in; the iron chunks.
- **See also**: GAME.md [HYBRID](GAME.md#hybrid) (the core);
  [`HybridHunterHuntingPlayer`](#hybridhunterhuntingplayer), whose ship leaves the same core.

### TeslaIsFloating

A car floating in the rings.

- **Spawns**: through `story/TeslaIsFloating.gd` `makeAt`: `easters/Tesla.tscn`, drifting very slowly.
- **Conditions**:
  - Chaos: any.
  - Story: `easters.tesla` at 0 (`myLine`).
  - Other: once per dive at most (`wasSpawnedThisTime`).
- **What happens**: it plays the mystery music while loose. Taking it into any ship's hold sets `easters.tesla` to 1,
  so it never comes again.
- **Conversation**: None.
- **Outcome**: an oddity, *Elon's Ride* (`ODDITY_TESLA`), 100,000 E$, and the achievement *Don't Panic!* (`STORY_TESLA`,
  "Find Elon's car").
- **See also**: None.

## Halloween

This group contains every event that comes anywhere on a few days around Halloween, and only in the most chaotic spots
on other days. What they share:

- **Spawns**: through `story/TimedEvent.gd` `makeAt`: the event's object, turning slowly.
- **Conditions**:
  - Chaos: above 0.6.
  - Nearby: the event's radius.
  - Dates: 25 to 29 October, 31 October and 1 November (not 30 October; `times`), on which it spawns at any chaos; the
    nearby test still applies.
- **Conversation**: None.

### Skull

A giant skull adrift in the rings.

- **Spawns**: `easters/Skull.tscn`, with no drift.
- **Conditions**:
  - Nearby: no other event within 50 km.
- **What happens**: it plays spooky music. Its discovery (`story/Discovery.gd`, 500 m around it) registers its spot as
  it spawns and gives the destination *Carbon Anomaly* (`POI_CARBON_ANOMALY`) when the player comes close.
- **Outcome**: the destination *Carbon Anomaly*; no reward.

### Helloroid

A roid of its own look, which breaks as roids do.

- **Spawns**: `easters/Helloroid.tscn`, a roid (`asteroid.gd`) of the biggest class's mass that isn't counted with the
  ordinary roids, spinning faster.
- **Conditions**:
  - Nearby: no other event within 10 km.
- **What happens**: it breaks into smaller roids when hit hard enough, as roids do (GAME.md [Roid](GAME.md#roid)).
- **Outcome**: the roids and chunks it breaks into.
