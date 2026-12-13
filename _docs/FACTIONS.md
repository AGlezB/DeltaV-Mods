# ΔV: Rings of Saturn mods - factions and reputation

**SPOILER WARNING: this file gives away story conversations and what they lead to.**

How each faction of the rings comes to like or dislike the player: every way to lose its goodwill, every way to win it,
and by how much; and what else the player can do with it. [Reputation](#reputation) says what the word means here,
[How the standing changes](#how-the-standing-changes) explains, once, the ways shared by several factions, and
[Dealing with the factions](#dealing-with-the-factions) the dealings shared by several; then each faction has a
section, with every way to lose reputation with it, every way to win it, and its other interactions. The game's terms
are in [GLOSSARY.md](GLOSSARY.md) ([Faction](GLOSSARY.md#faction)); how dispositions drive the ships, in GAME.md
[Faction](GAME.md#faction); the random events that bring each faction's ships, and their conversations in full, in
[EVENTS.md](EVENTS.md). Like the rest of the docs, this file cites game behaviour with the game file and function it
comes from, checked in the newest decompiled game (game 1.93.1; MODDING.md [Folders outside the
repo](MODDING.md#folders-outside-the-repo)). All of it was read in the code, not tried in the game. A game update can
change what it says.

## Reputation

The game has no reputation of its own (no such word in `i18n/en.po`). Here it is what a faction as a whole feels towards
the player, kept in the save: the save's adjustment of the faction's disposition towards `player` (`Factions.gd`
`factionDispositionAdjustment`, `CurrentGame.state.factions`; GAME.md [Faction](GAME.md#faction)), its *standing* below.
The player moves three of its values, each kept between -1 and 1:

- **Hostility**: a ship fights a target it hates enough (its own combat capacity × its hostility, above 0.9 with a
  working weapon), and watches it or flees otherwise.
- **Fear**: a ship runs from or flees what it fears (its fear × the other's combat capacity).
- **Support**: a ship helps what it supports.

Curiosity and greed have a standing too, which nothing the player does moves.

Each ship of the faction adds its faction's default disposition towards the player (in each faction's section) and its
own part (a random variation, what was done to that ship, and on the player's side the IFF slider; GAME.md
[Faction](GAME.md#faction)). The standing is what every ship of the faction starts from, in every dive, and it never
fades with time: only a ship's own part wears off. Where it shows:

- The astrogator's mark shows a ship hostile while max(fear, hostility) - support is above 0.5, and friendly while it is
  below -0.5 (GAME.md [IFF](GAME.md#iff)).
- Most conversations pick their lines by the ship's strongest disposition towards the player
  (`comms/ConversationPlayer.gd` `mostPrelevantDisposition`): fear brings the fearful lines, hostility the hostile ones,
  support the friendly ones and their deals.
- The compensation rows at *Services* charge for the miners', Vilcy's and Obonto's hostility and fear
  ([below](#the-compensations-at-services)).
- A ship whose support is above 0.6 hands its ore over to the player ([Friendly ships'
  cargo](#friendly-ships-cargo)).

Here, *losing* reputation is a change that raises hostility or fear, or lowers support, and *winning* it the opposite. A
change that moves values both ways is listed once, by its sum: hostility + fear - support above 0 is losing, below 0
winning, and exactly 0 losing too, since nothing is won. Every amount below is what the faction's standing changes by,
already worked out from the game's shares.

## How the standing changes

### Hits

A hit on a ship (`ships/ship-ctrl.gd` `applyHostility`) has an amount, by what hits:

| What hits | Amount | Where |
|---|---|---|
| A round of a mass driver, or of a rail or minigun turret | 0.2 a round, if it hits within 0.2 s of being fired (`timeToLoseFaction`): a round that hits later counts for nobody | `weapons/projectiles/projectile.gd` `hostilityOnHit` |
| A laser | Its output ÷ 120,000, each frame it hits | `weapons/laser.gd` `hostilityDamagePerSecond` |
| A microwave emitter | Its output ÷ 60,000, each frame it hits | `weapons/emp.gd` `hostilityDamagePerSecond` |
| The *SPC Gungnir* | 5 × the shot's share of a full charge | `weapons/synchrotron.gd` `hostilityForFullCharge` |
| Thruster exhaust | 0.2 × the heat it delivers ÷ 40,000,000, each frame it hits | `sfx/thruster.gd` `sweepHostilityFactor`, `damageHostilityScale` |

Lasers, microwave emitters and the Gungnir count in full up to 600 m from the target, then less, and not at all from
1,200 m (`hostilityDistance`). Nothing else counts as a hit: not ramming, not what the arm does.

The hit ship's own disposition towards the player gains hostility of half the amount and fear of the amount, and loses
support of the amount. Its faction's standing takes a share of 0.25 × the amount × the ship's *diminish*: hostility
gains half the share, fear the share, and support loses the share. The diminish starts at 1 on each ship, for each
attacking faction, and each hit multiplies it by 0.5 to the power of its amount (up to 1; `hostileDiminish`): the more a
ship has taken from the player, the less each further hit on it counts. So all the small hits one ship can take add up
to about fear +0.36, hostility +0.18 and support -0.36 on its faction (0.25 ÷ ln 2; about 0.39 for rounds), however long
the player fires; hitting more ships costs more. A full-charge hit of the Gungnir is the exception: an amount of 5, a
share of 1.25, which alone takes the faction's fear and support to their limits.

- **Who counts as the player**: any ship of the `player` faction, so a hired wingman's hits count as the player's.
- **What doesn't count for the faction**: a ship independent of its faction (`factionIndependent`; each faction's
  section says which), and an abandoned ship (`abandoned`, such as a derelict), which ignores hits altogether. A ship
  counts for the faction it was set up with, even while it is helpless (`applyHostility` reads the stored faction).
- **Witnesses**: every other ship whose AI knows of the hit ship (`seenHostileAction`, `getObjectsAIisAwareOf`), apart
  from the player's own, takes the hit as one on itself by the player, of 0.25 (`broadcastHostilityCare`) × the amount ×
  the hit ship's diminish × w, where w is 1 for a witness of the hit ship's faction, and otherwise the witness's
  support minus its fear and hostility towards that faction, kept between -1 and 1. So its faction takes a share of that
  in turn (unless the witness is independent): a hit costs more standing where the victim's friends see it, and wins
  standing with those who fear or hate the victim. With the default dispositions (a standing or a ship's own part moves
  them):

| Witness | w, by the hit ship's faction (others 0) |
|---|---|
| `civilian` | its own 1, `helpless` 1, `pirate` -1, `ai` -0.3 |
| `pirate` | its own 1, `helpless` 1, `vilcy` -0.8, `ai` -0.3 |
| `vilcy`, `obonto` | its own 1, `helpless` 1, `pirate` -0.8 |
| `helper` | its own 1, `helpless` 1, `pirate` -1 |
| `ai` | its own 1, `pirate` -1 |
| `secret` | its own 1, `pirate` -0.8 |
| `racer`, `racerracing` | their own 1 |

`helpless` there is a ship whose stored faction is `helpless` (such as the trap lifepod of
[`PirateTrap`](EVENTS.md#piratetrap)), not one that is only out of power or remass. Obonto's only ships are independent
of it, so its row never moves its standing.

### Taking things to the station

When a dive ends at the station (`ship-ctrl.gd` `handleExitToEnceladus`, `claimCargo`), each of these counts as a hit by
the player whose whole amount goes to the faction, without witnesses, independent ones included: its faction's standing
gains hostility of half the object's `hostilityHitWhenEncelading` × its diminish, fear of that value × its diminish, and
loses support of the same. A negative value wins standing; the diminish means that what the player shot at it first
makes its trip count less.

- A ship the arm holds, if the player can claim it (`CurrentGame.isShipSalvageable`: a pirate, a ship with no
  transponder, or an abandoned ship) and it isn't abandoned.
- What the cargo hold holds that isn't ore (lifepods), and what the arm holds that has a price of its own
  (`specialPrice`: lifepods).

| What | Value | Where |
|---|---|---|
| The pirate ships of the pirate events | +0.2 | `story/PirateCombat.gd`, `PirateTrap.gd`, `RescueOperation.gd`, `Vilcy.gd` |
| A pirate's lifepod, a *Bounty* | +0.2 | `ships/LifepodPirate.tscn` |
| The pirates' drones | +0.1 | `ships/drone/DroneMike.tscn`, `DroneMine.tscn` |
| Any other lifepod | -0.1, for the faction of the ship it left (`ship-ctrl.gd` gives a lifepod its ship's faction); `civilian` for a lifepod that left no ship | `ships/Lifepod.tscn` |

The event miners and Vilcy's ships have -0.2 (`story/MinerMining.gd`, `ClaimBeaconForeign.gd`, `Vilcy.gd`), which never
counts: they have transponders and aren't pirates, so the player can claim them only once they are abandoned, and an
abandoned ship doesn't count.

### Conversations

A line said or picked moves the dispositions of the ship the player talks with (`comms/ConversationPlayer.gd` `execute`,
`ship-ctrl.gd` `changeDisposition`): its faction's standing by the line's change × the line's faction share
(`factionBroadcast`, 0.5 unless the line sets another), and every ship of that faction in the dive, the speaker
included, by the whole change (part of it only for the dive, where the line says so: `temporaryDisposition`). Many lines
have no faction share: they change how the ships there treat the player, not the faction, and they aren't listed below.
A few lines move another faction's standing instead, by the whole change, and no ship's own (`adjustDifferentFaction`);
their faction's section lists them, and says whose conversation they are in. A line counts each time it is said, unless
it is said once (`onlyOnce`) or a story flag stops it. Below, "the player's reply" is the player's line (`myLine`
false), and a line in an exchange follows the one before it.

### Repairs by maintenance drones

The *OME Maintenance drones* (`weapons/drone-plant.gd`, "repair") work on another ship only while the player's ship's
support for it is above 0.75 (`suppportFixLimit`): in practice, with its IFF slider moved towards *Friendly*, since the
player's faction supports no other (the slider adds 3 × its value; GAME.md [IFF](GAME.md#iff)). They fix any part of it
that has more than a quarter of its damage (`repairLimit`). Each part being fixed counts, every second, as a hit by the
player of -0.2 (`dispositionPerSecondFix`): the ship's faction gains hostility -0.025, fear -0.05 and support +0.05 a
second for each part, × the ship's diminish (which a repair never raises again), and its friends who see it win too, as
witnesses. Not on an independent or an abandoned ship.

### Trading at the habitats

Selling processed ore to an Obonto habitat through its docking arms (`story/habitat/TradingHub.gd`,
`improveStandingWithTrade` 3 per `improveStandingWithTradeScale` 30,000,000 E\$, `tradeFactionBroadcast` 0.3) moves
Obonto's standing, for each 1,000,000 E$ of sales, by support +0.03, fear -0.03 and hostility -0.03. The other ships
that trade through docking arms (the Big Bad Wolf, the Ganymedean station, the Space Bar) move nothing.

### The compensations at Services

*The Miner's Guild* (`civilian`), *Local Vilcy Branch* (`vilcy`) and *Obonto Habitats* (`obonto`)
(`enceladus/ServiceUIFactionChange.gd`) cost the faction's hostility and fear towards the player, the default included,
each counted only above 0 and at its own price (GAME.md [Services](GAME.md#services)). Buying one sets both back to 0,
which also undoes a hostility below 0: a faction made friendly that still fears the player loses that goodwill when its
fear is paid off. Support stays as it was. *Local Vilcy Branch* can be bought only until the Big Bad Wolf is destroyed.

## Dealing with the factions

Besides moving its standing, the player can deal with a faction's ships: trade with them, strike deals, hire them, race
them, bring in what they leave. Each faction's section lists these under Other interactions, each with a link to where
it is described in full: most come from a random event's conversation, which EVENTS.md gives, and what one does to the
standing is under the faction's Losing and Winning reputation. Three work the same way for several factions.

### Wingmen

A miner or a Vilcy ship flies as the player's wingman after the player's "I could use a wingman. What are your rates?"
(`comms/conversation/subtrees/DialogHireWingman.tscn`, once per ship), which needs 7,000 E\$ in hand. The ship asks for
nothing ("I'm going this way anyway, ringa.") while support is its strongest disposition, at 0.6 or more, or names a
price from 1,000 to 20,000 E$, or turns the player down. Once the deal is made, it joins the `player` faction, so its
hits count as the player's ([Hits](#hits)). Talked to again, it takes orders ("What do you need?",
`DIALOG_WINGMAN_READY.tscn`): a free hand, back to the station with its ore, hold position, or stay in formation. Its
processed ore goes to the player ([below](#friendly-ships-cargo)).

### Friendly ships' cargo

A ship that isn't helpless hands its processed ore, and anything in its hold, over to the player when the game takes
it out of the scene, as it does with a ship left far behind, or when the dive ends, if it is the player's wingman, or
if its support for the player (its whole disposition: the default, the standing and its own part) is above 0.6
(`ship-ctrl.gd` `handleExitToEnceladus`, `aiFactionDispositionToMoveCargo`, `moveCargoToRemote`). The ore is
unloaded at the station with the player's own.

### Ships and lifepods brought in

What the station pays for a ship or a lifepod of any faction brought back (GAME.md
[Salvage claim](GAME.md#salvage-claim), [Lifepod](GAME.md#lifepod)); what the trip does to the standing is under
[Taking things to the station](#taking-things-to-the-station).

- A ship the arm holds when the dive ends at the station joins the fleet for free if it is a pirate, has no transponder
  or is abandoned; any other ship pays 10 % of its value if it is helpless, and nothing otherwise.
- A lifepod, a ship's or a lone one, in the hold or held by the arm, is an oddity: *Lifepod rescue reward*,
  50,000 E\$; a pirate's is a *Bounty*, 50,000 to 150,000 E$. ATLAS leaves an AI core instead, and HYBRID its
  Singularity Core (under [AI](#ai-ai) and [HYBRID](#hybrid-secret)).

## Miners (`civilian`)

The miners of the rings and their guild: the event miners ([`MinerMining`](EVENTS.md#minermining) and the others of
EVENTS.md [Other ships](EVENTS.md#other-ships)), the miners at a foreign claim (`story/ClaimBeaconForeign.gd`), the
ring's diggers (`TheRing.gd` `oddityDigger`, independent of the faction), and a lifepod that left no ship. Default
towards the player: curious (curiosity 0.3), nothing else. Their compensation row is *The Miner's Guild*.

### Losing reputation

- **Hits** on a miner ([Hits](#hits)). The ring's diggers are independent, so a hit on one costs nothing with the
  faction itself, but the miners who see it take it as witnesses.
- **Hits the miners see** on a ship whose stored faction is `helpless` (w 1).
- The player's reply "None of your business {target/shipname}." to a miner asking what they are doing, answered "Easy
  there ringa, I'm going. {origin/shipname} out.": fear +0.1, support -0.1.
- After "Stand clear of my excavation area." (`comms/conversation/subtrees/StandClearMyArea.tscn`):
  - the player's reply "I see no claim beacon, {target/shipname}.", answered "So what are you going to do about it,
    ringa?" while no claim beacon is in sight: hostility -0.05, fear +0.05;
  - the player's replies "I was here first. Stand clear." and, after "I see no claim beacon, {target/shipname}.", "So
    what are you going to do about it, ringa?", answered "Easy there ringa, I'm going. {origin/shipname} out.": fear
    +0.1, support -0.05;
  - the player's reply "If you stay here, {target/shipname} might have an... accident. Catch my drift, ringa?", answered
    "Easy there ringa, I'm going. {origin/shipname} out.": fear +0.1, support -0.2 (fear +0.2 after "I was here first.
    Stand clear." and "I see no claim beacon").
- With a Vilcy licence, a weregild collected from a miner after a look-up in VilcyDB
  (`comms/conversation/subtrees/VILCYDB_WERGILD.tscn`, `DIALOG_VILCYDB_WEREGILD_JUSTIFICATION.tscn`):
  - "Alright, I had it coming.", "Okay, get this bounty off my head." or "Acknowledged, transferring funds." (once,
    `vilcydb.paid`): hostility -0.025, fear +0.05, support -0.05;
  - after the player's reply "Contact us at our Enceladus office and appeal the weregild. After you pay.": "Are you
    serious? Just take it, already." (once): fear +0.04, support -0.02; or, with fear its strongest, "I just got done
    explaining this to you! I'll tell you thugs where to shove your weregild!": hostility +0.1, fear -0.02, support
    -0.05.
- "If you find one of the Obonto habitats out there, talk to them about their point-defense licensing. I hear they can
  license it out to friendly contractors." (support its strongest, once: `hardware.nakamura` 0 to 1): support -0.15.
- A miner repaying a gift (below; `comms/conversation/subtrees/DialogRepay.tscn`, `DialogRepayAngry.tscn`), the money
  paid to the player, with support its strongest: after the player's "Yeah, {target/shipname}. It's been a while.",
  10,000 E$ (support 0.6 or more): hostility -0.3, fear -0.3, support -0.6, or 20,000 E$ (0.8 or more): hostility
  -0.3, fear -0.3, support -0.8; after the player's "It's about damn time.", 10,000 E$ (0.3 or more): support -0.8, or
  15,000 E$ (0.5 or more): support -0.9.

### Winning reputation

- **Hits the miners see** on a pirate (w -1) or an `ai` ship (w -0.3).
- **Taking a lifepod** of a miner, or one that left no ship, to the station: hostility -0.05, fear -0.1, support +0.1
  ([Taking things to the station](#taking-things-to-the-station)). Taking a miner's ship counts for nothing.
- **Repairs** by maintenance drones on a miner ([Repairs](#repairs-by-maintenance-drones)); not on a digger.
- **The Miner's Guild** at *Services*: hostility and fear back to 0 ([Compensations](#the-compensations-at-services)).
- A miner agreeing to fly as the player's wingman, "Alright then {target/shipname}, I'll send you your share of ore when
  we go back. Lead on." (`DialogHireWingman.tscn`, `DialogTreeHireWingman.tscn`, `adjustDifferentFaction`): support
  +0.9, hostility -0.2, fear -0.2. The miner then flies in the `player` faction.
- Vilcy's "Your bounties are cleared, {target/shipname}. Safe flying." once the player pays a weregild: hostility -1,
  fear -1 (see [Vilcy](#vilcy-vilcy)).
- Openers, only in the player's first conversation with a miner (`miner.dialogue.count` 0, curiosity its strongest):
  "This is {origin/shipname}. What are you doing here ringa?": hostility -0.1, fear -0.1; "This is {origin/transponder}
  to {target/transponder} {target/shipname}. Stand clear of my excavation area." or "{target/shipname} you are not on my
  guild manifest. Please stand clear of the excavation area.": hostility -0.1, fear -0.05.
- The player's reply "Looking for veins to mine.", answered with a tip on where to look or "Good luck
  {target/shipname}!": hostility -0.02, fear -0.02, support +0.02; the player's reply "You're still in the shallows,
  {target/shipname}. ..." to a miner looking for veins, answered "Thanks for the tip {target/shipname}!": hostility
  -0.05, fear -0.05, support +0.05.
- After "I see no claim beacon, {target/shipname}.": "What are you talking about, our beacon is right over... oh,
  right." (no beacon in sight) or "Then calibrate your sensors right, our beacon is right over there." (the beacon in
  sight): support +0.05.
- A gift to a miner asking for ore money, "Maybe this will help you with your repairs.", and its thanks:

  | Gift | Answer | Hostility | Fear | Support |
  |---|---|---|---|---|
  | 500 E$ | "Thanks ringa. Every little bit helps." | -0.04 | -0.02 | +0.02 |
  | 1,000 E$ | "Thanks, ringa. I really appreciate this." | -0.06 | -0.04 | +0.05 |
  | 2,500 E$ | Same | -0.14 | -0.08 | +0.14 |
  | 5,000 E$ | Same | -0.24 | -0.15 | +0.24 |
  | 10,000 E$ | "Wow, thanks! I won't forget this, Ringa!" | -0.36 | -0.24 | +0.36 |

- A later miner remembering the gift, "Hey, {target/shipname}, you remember me?" (support its strongest, once: `lending`
  0 to 2): hostility -0.25, fear -0.25. Then, after the player's "Yeah, {target/shipname}. It's been a while.": "I pay
  my debts, but I need more time." (support at most 0.4): hostility -0.03, fear -0.03; or 5,000 E$ repaid: hostility
  -0.3, fear -0.3, support -0.3. After the player's "It's about damn time.": "I pay my debts, but I need more time."
  (support at most 0.8): support +0.1. The larger repayments are under losing.
- After the player's "I'm going to suspend this weregild. For now...", answered "Understood. I'll clear this up.":
  hostility -0.1, fear -0.1, support +0.1.

### Other interactions

The miners' conversation is in EVENTS.md [`MinerMining`](EVENTS.md#minermining).

- **Wingman**: hired, a miner flies with the player and sends them its ore ([Wingmen](#wingmen)). The other way round,
  after the player's "Nothing so far, this place is barren.", the miner asks the player to fly its wing and pays the
  price the player names: 1,000 or 2,000 E\$, or 5,000, 10,000 or 20,000 E$ while support is its strongest, at 0.6,
  0.8 or 1; nothing is asked in return.
- **Tips**: the player's "Do you know of any trade opportunities out here?" may give a destination: an Obonto habitat
  by name, or a *Big Lidar Contact* that holds a habitat, the wreck of SRA-01, a Phage-class station, the Ganymedean
  station, a moonlet or the Space Bar; or the hint that the Obonto habitats license point defence, which opens that
  licence ([Obonto](#obonto-obonto)).
- **VilcyDB**: with a Vilcy licence, the player looks a miner up and collects its weregild, 5,000 to 50,000 E$ by
  offence, keeping half ([Vilcy](#vilcy-vilcy)).
- **Claims**: a miner's claim beacon blocks the player's own claim there until it has spoken
  ([`ClaimBeaconForeign`](EVENTS.md#claimbeaconforeign)).

## Pirates (`pirate`)

The Ganymedean Anarchy: the pirates of the pirate events (EVENTS.md [Pirates](EVENTS.md#pirates)), the Ganymedean
station ([`PirateStation`](EVENTS.md#piratestation), `story/pirates/Pistacja.tscn`), the pirate at the Humongus rock
([`Humongus`](EVENTS.md#humongus), `story/HugeRock.gd`), the pirates' drones (independent of the faction) and lifepods.
Default towards the player: hostile (hostility 0.8, curiosity 0.3). Many pirate lines need the Ganymedean station
standing (`g4a.destroyed` 0). No row at *Services* pays pirates off.

### Losing reputation

- **Hits** on a pirate ship or the station; not on the pirates' drones, which are independent. Pirates who see it take
  it as witnesses (w 1), as they do hits on a ship whose stored faction is `helpless`.
- **Taking to the station** a pirate ship of the pirate events: hostility +0.1, fear +0.2, support -0.2; a pirate's
  lifepod, a *Bounty*: the same; a pirates' drone: hostility +0.05, fear +0.1, support -0.1 ([Taking things to the
  station](#taking-things-to-the-station)). Not a pirate first handed over to the Big Bad Wolf, which leaves it
  abandoned (under [Vilcy](#vilcy-vilcy)).
- A pirate whose fear is its strongest disposition opening with "I'm outta here!", "Shit!", "Damn!", "It's
  {target/shipname}!", "Guys, it's {target/shipname}, let's get out of here!", "Stay away, {target/shipname}!",
  "{target/shipname}, keep your distance!" or "This is more than I asked for!": fear -0.05, support -0.25.
- After "I surrender! Truce!":
  - the player's reply "You are beyond redemption, scum.", answered by any of those fearful lines: hostility +0.2, fear
    +0.12, support -0.04;
  - the player's reply "Send me 20,000E$ and I'll let you go." or "Send me 50,000E$ and I'll let you go.", answered
    "Yeah, um, let me just set this up..." (and no money): hostility -0.04, fear +0.2, support -0.04; or "Okay, wiring
    to you, and we'll just be on our way." (the money paid to the player): hostility -0.1, fear -0.1, support -0.2.
- After the player's "You can't escape me!", any of the fearful lines: hostility -0.05, fear +0.1.
- A pirate whose hostility is its strongest, at 0.9 or more, opening with "What do we have here?": fear -0.05, support
  -0.25.
- The player's reply "Bring it on ringa. If you can." or "Death to Ganymede!", answered "I'm going to enjoy this!",
  "Die, die, die!" or "Anarchy!": hostility +0.1, fear +0.08.
- In an extortion (`PirateExtortionFull.tscn`), after "20 grand is a lot cheaper than the repairs you'll need after I'm
  done with you.": "You can't outrun me!" or "I'm going to enjoy this!": fear +0.25.
- After the player's "Are you sure you want to get on my bad side, ringa?" (`ThreatenPirate.tscn`): a fearful line, with
  fear its strongest: hostility +0.1 (+0.15 for "I'm outta here!"), fear +0.15, support -0.1; or "Ganymede for Anarchy!"
  or "Anarchy!": hostility +0.5, support -0.1.
- "No deal." to the pirates' offer of an ore tip or of a ship for sale: support -0.1.
- At the Ganymedean station, after the player's "[run distributed query for flight logs]": "Query broadcasted. Please
  stand by for results from peers...": hostility +0.025, fear +0.025, support -0.025.
- With the Ganymedean docking logs (`g4a.flightlogs` 1 or more), looking a miner up in VilcyDB (`VILCYDB_LOOK_UP.tscn`,
  a miner's conversation, `adjustDifferentFaction`): hostility +0.05, support -0.1.

### Winning reputation

- **Hits the pirates see** on a Vilcy ship (w -0.8) or an `ai` ship (w -0.3).
- **Repairs** by maintenance drones on a pirate ship ([Repairs](#repairs-by-maintenance-drones)).
- After "I surrender! Truce!", with no reply from the player, or after the player's "Understand that I'm letting you go.
  Because I choose to. Spread the word.": "We'll just go on our way. You won't see us again.": hostility -0.28, fear
  -0.14.
- After the player's "Hold your fire! We surrender!" and the pirate's "You pissed off a lot of people, ringa. Send your
  amends and we'll consider letting you go.": the player's "We don't want any trouble. Sending money your way." (50,000
  E\$) or "Give me a break, we are hardly making any coin out here!", answered "Consider yourself lucky. And get the
  hell out of my sky.": hostility -0.3, fear -0.5.
- "Get the hell out of my sky!" or "Had enough already?" from a pirate that engages the player: hostility -0.16, fear
  -0.2.
- With an ex-pirate in the crew (`AGENDA_EX_PIRATE`):
  - the player's "Hold your fire {target/shipname}! We call for a truce!", answered "Is that you {agenda/firstname}?
    What the hell are you doing on {target/shipname}? Get the hell out of my sky!" (the station standing): hostility
    -0.2, fear -0.16; with the station destroyed, "I had family on the station, {agenda/lastname}. ...", "May the gods
    forgive you {agenda/firstname}, because I will not." or "{agenda/firstname} {agenda/lastname}. You are an animal,
    and I will slaughter you like animals.": fear -0.04;
  - in an extortion, after the player's "Still flying {target/shipname}, {target/capitan/firstname}?":
    "{agenda/firstname}? You dirtbound son of a whore, what are you doing on this rust bucket?": hostility -0.15; the
    player's "On retirement. I got tired of shooting people.": hostility -0.15; then "And now I need to find someone
    else to threaten. I'll get the word out to folks.": hostility -0.7 (with fear -0.35 when it answers "...son of a
    whore..." directly).
- A pirate whose support is its strongest greeting the player (the achievement *Parley*): "Truce, friend. This is the
  Anarchy ship {origin/shipname} to {target/shipname}. We recognize you. ..." (support 0.5 or more), "Truce,
  {target/shipname}. This is captain {origin/capitan/lastname} of {origin/shipname}. We mean no harm." (0.6 or more) or
  "Truce, brother! We're on the hunt. Let us know if you see any likely prey." (0.9 or more): hostility -0.2, fear
  -0.06, support +0.02.
- "We have a deal {target/shipname}. Wiring money to you." for an ore tip (100,000 E\$) or a ship (200,000 E\$), and "We
  have a deal, wiring money to you." for an ore tip at the station: hostility -0.1, fear -0.1, support +0.1.
- At the Ganymedean station, after "You should not come here {target/shipname}."
  (`comms/conversation/AnarchyStationConversation.tscn`):
  - the player's "Sign me in. Let's show those dogs that you can't take the sky from us.", answered "You'll need to
    prove yourself. Go, for now. We'll keep in touch.": hostility -1, fear -0.5;
  - the player's "This better be worth it, ringa." (100,000 E\$), answered "Pleasure doing business with you,
    {target/shipname}.": hostility -0.7, fear -1;
  - with the singer in the crew (`AGENDA_SINGER`): their "You guys keep pestering me to come here to perform and now you
    give me this shit?": hostility -0.3, fear -0.3, support +0.15; answered "{agenda/firstname} {agenda/lastname}? Oh
    shit, terribly sorry, do come in, welcome!": hostility -1, fear -1, support +0.5; and the singer agreeing to perform
    there, "Okay, let's do this. Captain, this will take a few days. ..." (200,000 E$ to the player): hostility -0.45,
    fear -0.2, support +0.2;
  - with the ex-pirate in the crew: their "Stand down {target/capitan/firstname}, it's me.": hostility -1, fear -1,
    support +0.25.

### Other interactions

The pirates' conversation is in EVENTS.md [`PirateCombat`](EVENTS.md#piratecombat); the station's, in
[`PirateStation`](EVENTS.md#piratestation).

- **Surrender**: a pirate that fears the player asks for a truce or surrenders; the player lets it go, or demands
  20,000 or 50,000 E\$, which it pays, stalls or refuses, at random (once per pirate).
- **Paying them off**: with the pirates hostile, 50,000 E\$ for them to let the player's ship go; a pirate's extortion,
  10,000 or 20,000 E$, paid or refused.
- **Business**, while support is a pirate's strongest disposition: a ship for 200,000 E\$, to fetch with the arm at a
  *Ganymedean ship pickup point*; a container of ore for 100,000 E$ at a *Ganymedean ore pickup point*
  ([`StoragePod`](EVENTS.md#storagepod)); rarely, the way to the Ganymedean station.
- **The Ganymedean station**: hostile, it takes "insurance", or a request to join; friendly, it buys ammunition and
  drones at three times the market price, sells the crew a round of drinks, pays the singer of the crew 200,000 E$ to
  perform, and makes the same ore deal; for Vilcy, the player can infiltrate it for its docking logs. Destroyed, it
  ends the pirates' deals and most pirate events, and brings the revengers
  ([`PirateRevenger`](EVENTS.md#piraterevenger)).
- **Crew agendas**: an ex-pirate in the crew may be recognised. With the `AGENDA_ANDROID` crew member in the dive crew,
  after a pirate's hostile line, they try by themselves to hack it; once in, they shut the pirate's reactor down or melt
  it down.
- **Traps**: a pirate plays dead by a lifepod that warns of it ([`PirateTrap`](EVENTS.md#piratetrap)); an abductor
  clamps derelicts, or the player's ship once it is out of power ([`PirateAbductor`](EVENTS.md#pirateabductor)); mines
  and microwave drones play dead until a ship comes close ([`Minefield`](EVENTS.md#minefield),
  [`Mikefield`](EVENTS.md#mikefield)).
- **Prizes**: a pirate ship held by the arm joins the fleet for free, and a pirate's lifepod is a *Bounty*
  ([Ships and lifepods brought in](#ships-and-lifepods-brought-in)); the Big Bad Wolf pays for either too (under
  [Vilcy](#vilcy-vilcy)).

## Vilcy (`vilcy`)

The bounty hunters ([Vilcy](GLOSSARY.md#vilcy)): their patrols and lone wolves (EVENTS.md [Vilcy](EVENTS.md#vilcy)) and
the Big Bad Wolf. Default towards the player: curious (curiosity 0.3), nothing else. Vilcy's weregilds are the miners'
grudges: what scares the miners raises Vilcy's hostility, and paying a weregild clears both. Their compensation row is
*Local Vilcy Branch*, until the Big Bad Wolf is destroyed; that destruction moves no standing by itself.

### Losing reputation

- **Hits** on a Vilcy ship. Vilcy ships that see it take it as witnesses (w 1), as they do hits on a ship whose stored
  faction is `helpless`.
- The first time a miner or a racer is afraid of the player or hates them (once per save, `vilcy.weregild` 0 to 1; in
  `comms/conversation/MinerConversation.tscn` and `RacerConversation.tscn`, `adjustDifferentFaction`):
  - with fear its strongest, "Oh shit, it's {target/shipname}!", "{origin/shipname} requesting immediate assistance!",
    "Frak!", "Damn!", "To all ships, spotted {target/shipname} in the area!", "Oh shit!", "Gods above, it's
    {target/shipname}!" or "{target/shipname}, stand down!": hostility +0.5, support -0.5;
  - with hostility its strongest, "It's {target/shipname}, get him!", "{target/shipname}, you owe me for repairs!",
    "{target/shipname}, you won't get away this time!", "It's payback time!", "For ringalowda!" or "Die
    {target/shipname}!": hostility +0.1, support -0.5; "Detected {target/transponder}, requesting backup!" or "Detected
    {target/shipname}, requesting backup!": hostility +0.3, support -0.5.
- An Obonto habitat's "Watch your fire {target/shipname}!" followed by "We'll let the Vilcy handle you. We are posting a
  weregild." (`DIALOG_HABITAT_WATCH_FIRE_FEAR.tscn`, `adjustDifferentFaction`): hostility +0.5.
- A weregild left unanswered, "There is no escape from the hunt!": hostility +0.7, which takes back the opener's -0.7
  (under winning). The player's "If you want it - come and claim it!", answered "You asked for it!": hostility +0.35.
- After the player's "I came across the Ganymedean station. ..." (`DIALOG_VILCY_SEEN_ANARCHY.tscn`): "Good job
  {target/shipname}. We'll look into it.", "Interesting. Leave that to us, {target/shipname}." or "Thanks
  {target/shipname}. We'll see what we can do about them." (`vilcy.licence` 9 or less): fear -0.05, support -0.05; with
  support its strongest, "This is good, but acting now on it would be much too hasty. ...", "Good, but this is not the
  right time to act. ..." or "Bounties and wergilds are about collecting reparations, not blowing up ones that pay them.
  ...": fear -0.05, support -0.1.
- After the player's "Yeah, that's our doing." about the Ganymedean station's destruction: "That's not the kind of
  development we were looking forward to. Millions in potential bounties ...": support -0.15.

### Winning reputation

- **Hits Vilcy sees** on a pirate (w -0.8).
- **Taking a lifepod** of a Vilcy ship to the station: hostility -0.05, fear -0.1, support +0.1. Taking a Vilcy ship
  counts for nothing ([Taking things to the station](#taking-things-to-the-station)).
- **Repairs** by maintenance drones on a Vilcy ship ([Repairs](#repairs-by-maintenance-drones)).
- **Local Vilcy Branch** at *Services*, until the Big Bad Wolf is destroyed
  ([Compensations](#the-compensations-at-services)).
- Openers, with curiosity or support its strongest: "This is {origin/shipname} of Vilcy to {target/shipname}. Seen
  anything suspicious lately?", "We've detected traces of nuclear contamination in the area. Seen anything suspicious?"
  (both out of combat), "{origin/transponder} to {target/transponder}. We've had reports of piracy in the area. Watch
  yourself.", "{origin/shipname} of Vilcy on bounty hunt. Stay clear {target/shipname}, it's going to get hot." and
  "This is {origin/transponder} {origin/shipname} of Vilcy to all ships in the area. Bounty hunt in progress. Stand
  clear." (the first three with no pirate in sight): hostility -0.1, fear -0.1; "This is {origin/shipname} of Vilcy.
  Need help?": hostility -0.15, fear -0.15; and, with curiosity its strongest and `vilcy.licence` 9 or less,
  "{target/shipname}, your transponder doesn't match our bounty list, you are clear. Safe travels." or "You are free to
  go {target/shipname}. You match no bounties.": hostility -0.25, fear -0.25.
- A weregild (`comms/conversation/subtrees/DIALOG_WEREGILD_10000.tscn`, while the Big Bad Wolf stands), whose opener
  "Attention, {target/shipname}! This is {origin/shipname} of Vilcy. You have an open bounty. Stand down and transfer a
  weregild of 10,000E\$, or be subject to consequences." (or 20,000E\$, or 50,000E\$) comes with fear the ship's
  strongest disposition (10,000 E\$) or hostility: from a Vilcy ship, 20,000 E$ from 0.5 to 0.9 and 50,000 E$ from 0.9;
  from the Big Bad Wolf, 10,000 E$ from 0.3 to 0.6, and 20,000 or 50,000 E$ from 0.6 to 0.9:
  - the opener: hostility -0.7 (with fear -0.4 when fear is its strongest), taken back if the player doesn't answer;
  - the player's "All right, take it easy. I can pay." (the weregild paid): hostility -0.7, fear -0.9; then "Your
    bounties are cleared, {target/shipname}. Safe flying.", which clears the miners' (under [Miners](#miners-civilian)).
- Once a fight is over, after one of Vilcy's battle cries ("Here we go!", "Don't cross the beams!", "Flank them!",
  "Fire!"), or on a long combat patrol (`vilcy.longPatrol` 6 or more): "It's over. We are going back to resupply.",
  "This should be enough. We are going back for repairs.", "We need repairs. Good job, {target/shipname}." or "You did
  enough, {target/shipname}.": hostility -0.05, fear -0.05, support +0.1.
- On a combat patrol, after "All right then, take my wing and let us see if we can't wreck some anarchists.": "Don't try
  to run under fire. You will expose your reactor. ...": hostility -0.5 (`vilcy.longPatrol` up by 1).
- A Vilcy ship agreeing to fly as the player's wingman, "Alright then {target/shipname}, lead on.": support +0.27,
  hostility -0.06, fear -0.06 when it flies for free; support +0.18, hostility -0.04, fear -0.04 otherwise. The ship
  then flies in the `player` faction.
- With the Big Bad Wolf ([`BigBadWolf`](EVENTS.md#bigbadwolf), `comms/conversation/BigBlackWolfConversation.tscn`):
  - the player's "I have those Ganymedean docking logs you requested. ...", answered "Excellent. This will make
    collecting weregild much easier and more profitable. ...": hostility -0.1, fear -0.1, support +0.1;
  - docked with pirates in the hold, the prisoners handed over for 50,000, 100,000 or 150,000 E\$: support +0.3.
- Once the Big Bad Wolf is destroyed, "You are wanted dead or alive {target/shipname}, and we are choosing dead.", "Your
  luck has run out, murderers." or "Keep your weregild. I want your blood.", with hostility or fear its strongest: fear
  -0.1.
- After the player's "I came across the Ganymedean station. ...", with `vilcy.licence` 10 or more: "{target/shipname},
  you are still new around here, so let me be blunt. ...": fear -0.05.

### Other interactions

Vilcy's conversation is in EVENTS.md [`VilcyPatrol`](EVENTS.md#vilcypatrol); the Big Bad Wolf's, in
[`BigBadWolf`](EVENTS.md#bigbadwolf).

- **Patrols**: told of ships flying without transponders, a Vilcy ship follows on patrol. Asked whether they need
  people, without a licence, Vilcy takes the player on a combat patrol, or gives a *Vilcy Patrol Rendezvous*, or, with
  enough support, the *Drop Point* where the Big Bad Wolf waits.
- **Wingman**: hired, a Vilcy ship flies with the player ([Wingmen](#wingmen)).
- **Weregilds**: while the Big Bad Wolf stands, Vilcy collects the miners' grudges from the player, 10,000, 20,000 or
  50,000 E$; paid, they are cleared.
- **The Big Bad Wolf**: joining Vilcy, once the player has proven themselves on patrol and with strong support, for a
  100,000 E$ licence; the Ganymedean docking logs; the infiltration of the Ganymedean station it asks for. Destroyed,
  it turns Vilcy hostile, closes *Local Vilcy Branch* and brings the revengers
  ([`VilcyRevenger`](EVENTS.md#vilcyrevenger)).
- **Prisoners**: docked at the Big Bad Wolf, the player's "I have pirates for you in cargo." sells one pirate in the
  hold or held by the arm, a pirate's lifepod or ship, for 50,000, 100,000 or 150,000 E$. It stays aboard, made
  `helpless` and abandoned (`convertFactionInCargo`, `markShipsInCargoAsAbandoned`), so a lifepod still pays its
  bounty at the station and a ship still joins the fleet, and neither costs pirate standing any more.
- **The licence** (`vilcy.licence` 10): the miners can be looked up in VilcyDB (under [Miners](#miners-civilian)), and
  a *Drop Point* comes on request ("I need coordinates for a drop point.").
- **The Ganymedean station**: told of it, Vilcy, with strong support, gives the *Drop Point*.
- **Crew agendas**: Vilcy wants an ex-pirate in the crew: the player pays a 50,000 E\$ weregild out of their salary,
  or hands them over; the money may come back later. Vilcy also holds a bounty on the ship the crew member looking for
  their child is after: the player clears it for 35,000 E$, out of that crew member's salary ("We'll pay that, but
  it's coming from your salary."): their salary is halved and their story moves to 1 (`agenda.AGENDA_LOOKING_FOR_CHILD`,
  `comms/conversation/subtrees/AGENDA_LOOKING_FOR_CHILD_LOOKING_FOR_SHIP.tscn`).

## Obonto (`obonto`)

The Obonto habitats ([Habitat](GLOSSARY.md#habitat), [Obonto](GLOSSARY.md#obonto); EVENTS.md [Stations and
habitats](EVENTS.md#stations-and-habitats)), independent of the faction, so hits on them never touch its standing; each
habitat's own grudge still decides how it treats the player. Default towards the player: curious (curiosity 0.3),
nothing else. Nothing in the game raises Obonto's hostility or fear, so its compensation row, *Obonto Habitats*, never
has anything to pay off.

### Losing reputation

- The point-defence licence: "We're aware of your efforts on behalf of us and our allies among the mining guilds. ..."
  (support its strongest, at 0.9 or more), after the player's "I hear you can license out point defense systems.", or
  offered unasked: support -0.5. It opens the *NDPT-4205* turrets at the *Equipment* screen (`hardware.nakamura` to 5;
  [`Habitat03`](EVENTS.md#habitat03)).

### Winning reputation

- **Trading** processed ore through a habitat's docking arms: per 1,000,000 E$ sold, support +0.03, fear -0.03,
  hostility -0.03 ([Trading at the habitats](#trading-at-the-habitats)).
- The player's "Agreed {target/transponder}, stand by for docking." to a habitat asking for ore: hostility -0.03, fear
  -0.09, support +0.03.
- The player telling a habitat of the destroyed SRA-01, "{target/transponder}, we have some bad news. We've been to
  SRA-01, or what's left of it. ...", answered "What? Shit, no wonder we lost contact. Thanks for letting us know
  {target/shipname}." (`sra01.destroyed` to 5): hostility -0.1, fear -0.1, support +0.2.
- After "Watch your fire {target/shipname}!": the player's "Sorry {target/transponder}, let me pay for the damages."
  (10,000 E\$), answered "Watch your LIDAR when excavating. You are not alone in the rings.": hostility -0.2, fear -0.2;
  the player's "Sorry {target/transponder}, we'll be careful next time.", answered the same: hostility -0.1, fear -0.1.

### Other interactions

The habitats' conversation is in EVENTS.md [`Habitat03`](EVENTS.md#habitat03).

- **Ore trade**: a habitat asks for processed Fe, Pd, Pt or V at twice the market price, or five times when
  desperate; once the deal is made, a docked ship has that ore pumped out of its hold. *Habitat - Obonto Seven*,
  unfinished, buys 5,000 kg of remass at ten times the market price of water ([`Habitat07`](EVENTS.md#habitat07)).
- **The point-defence licence**: after a miner's hint, the player's "I hear you can license out point defense
  systems." gets a refusal for now, a price of 800,000 E$, or the licence for free with strong support; a habitat with
  strong support offers it unasked. It opens the *NDPT-4205* turrets at the *Equipment* screen.
- **SRA-01**: the player can tell a habitat of the wreck; the crew member looking for their sibling learns where it is
  (*Habitat - Obonto One*) and whether their sibling is there.
- **Fire**: a habitat the player fired at asks for an apology, with or without 10,000 E\$, or posts a weregild with
  Vilcy; its docking arms throw out a ship it fears or hates, and its turrets defend it.
- **Relocation**: a docked ship may hear that the habitat will move soon, which forgets its destination.

## Rescue ships (`helper`)

The rescue and salvage tugs, MAD-CERFs ([Rescue](GLOSSARY.md#rescue), [MAD-CERF](GLOSSARY.md#mad-cerf);
[`RescueOperation`](EVENTS.md#rescueoperation)). Default towards the player: curious (curiosity 0.3), nothing else.

### Losing reputation

- **Hits** on a rescue ship. Rescue ships that see it take it as witnesses (w 1), as they do hits on a ship whose stored
  faction is `helpless`.

### Winning reputation

- **Hits the rescue ships see** on a pirate (w -1).
- **Taking a lifepod** of a rescue ship to the station: hostility -0.05, fear -0.1, support +0.1.
- **Repairs** by maintenance drones on a rescue ship ([Repairs](#repairs-by-maintenance-drones)).
- Openers: "This is tugship {origin/shipname} on salvage mission. Please stand clear.", "This is {origin/shipname} on
  rescue mission. Stand clear.", "Rescue in progress, please stand clear." and "{target/shipname}, your transponder
  doesn't match the request we got. Seen any disabled ships?" (no helpless ship in sight): hostility -0.1, fear -0.1;
  "{target/shipname}, do you need assistance?" and "Need help {target/transponder}? Our rates are low." (the second with
  no helpless ship in sight): hostility -0.15, fear -0.15.
- "This is tugship {origin/shipname} on a rescue mission. {target/shipname}, could you help us get through these rocks?"
  (once, no helpless ship in sight): hostility -0.25, fear -0.25, support +0.1.

### Other interactions

The rescue ships' conversation is in EVENTS.md [`RescueOperation`](EVENTS.md#rescueoperation).

- **Spare parts** (once): the player pays 10,000, 25,000 or 100,000 E$ for twice that in insurance.
- **Salvage tips** (once): "Seen anything worth salvaging?" may give a *Radar Anomaly* 25 km away; the crew member
  looking for their child can ask after their ship, with the same kind of answer.
- **Through the rocks** (once): helping a rescue ship through pays 30,000 E$ about two minutes later.
- **Derelicts**: rescue ships are rivals for them. One goes for a helpless ship, docks with it and leaves with it; one
  in sight when a derelict talks takes its EVA away; only the arm keeps a derelict from them (GAME.md
  [Salvage claim](GAME.md#salvage-claim)).
- **The player's rescue**: when the player's ship ends up helpless, a rescue ship comes for it in the cutscene that
  ends the dive (GAME.md [Rescue](GAME.md#rescue)).

## AI (`ai`)

The ships of the `ai` faction: ATLAS ([ATLAS](GLOSSARY.md#atlas), [`AtlasRandom`](EVENTS.md#atlasrandom)) and the
Phage station of [`BiggerMoonletSpelunker`](EVENTS.md#biggermoonletspelunker), both independent of the faction; the
in-ring refuelling stations ([`InRingRefuelling`](EVENTS.md#inringrefuelling),
[`PhageInTransit`](EVENTS.md#phageintransit)); the rogue drones of [`Companions`](EVENTS.md#companions)
(`ships/drone/CargoScoopFree.tscn`); and a derelict whose autopilot takes over (`DIALOG_DERELICT_GHOSTSHIP_1.tscn`).
Default towards the player: curious (curiosity 0.3), nothing else. The drones of *The Hive* are another faction,
`ai.berserk` ([below](#factions-without-reputation)).

### Losing reputation

- **Hits** on an `ai` ship that isn't independent. `ai` ships that see it take it as witnesses (w 1).
- An audit refused: the player's "I'm not giving you access to our ship.", then ATLAS's "I am authorized to use force.
  You are getting audited, {target/shipname}, one way or the other." and "Commencing involuntary audit protocols.":
  hostility +0.5.
- At a Phage-class station, the player's "I don't do business with two-bits.", answered "Understood.
  {origin/transponder} out.": support -0.16.

### Winning reputation

- **Hits the `ai` ships see** on a pirate (w -1).
- **Repairs** by maintenance drones on an `ai` ship that isn't independent ([Repairs](#repairs-by-maintenance-drones)).
- ATLAS's "AT scan complete. Thank you for your cooperation.", after an audit: hostility -0.5, fear -0.5.
- At a Phage-class station (`DialogPhageChainedSell1.tscn`): the player's "Do you sell reaction mass?": hostility -0.1,
  fear -0.1; answered "H2O reaction mass available at 1E$ per kg. Dock at arms to commence transaction.": hostility
  -0.2, fear -0.2 (-0.25 each when the station offers it at once); with the `AGENDA_ANDROID` crew member in the crew,
  their "Hey there {target/capitan/firstname}, activate discount code JTYO-TJOT-JIPA-EFVJ." and the station's answer,
  accepted or expired: hostility -0.2, fear -0.2 each.

### Other interactions

- **ATLAS's audit** ([`AtlasRandom`](EVENTS.md#atlasrandom), GAME.md [ATLAS](GAME.md#atlas)): granted, ATLAS scans the
  ship and leaves; refused, it threatens, then attacks for a while before it declares the scan complete. The
  `AGENDA_ANDROID` or the `AGENDA_CONSPIRACY_AI_THEORIST` crew member changes how it goes. Destroyed, it leaves an AI
  core, *Quantum computer retrieval reward*, 250,000 E$.
- **Remass** ([`InRingRefuelling`](EVENTS.md#inringrefuelling)): a Phage-class station sells water remass at its
  docking arms, 1 E\$ per kg, without a word needed; a discount code from the `AGENDA_ANDROID` crew member can bring it
  down to 0.1 E$ per kg. It talks about itself and AI, with the achievement *Short Circuit* in one exchange. The
  station on the move ([`PhageInTransit`](EVENTS.md#phageintransit)) and `IRRS-T`, by the ice sculptures
  ([`BiggerMoonletSpelunker`](EVENTS.md#biggermoonletspelunker)), trade nothing.
- **Rogue drones**: the rogue NT Mining Companions are harmless; each one taken in pays 75,000 E$
  ([`Companions`](EVENTS.md#companions)).

## HYBRID (`secret`)

HYBRID ([HYBRID](GLOSSARY.md#hybrid), [`HybridHunterHuntingPlayer`](EVENTS.md#hybridhunterhuntingplayer)). Default
towards the player: `keepsecret` (fear 0.2, curiosity 0.8, hostility 0.6). It can't be hailed, so no conversation
moves its standing, and with a transponder it can't be claimed.

### Losing reputation

- **Hits** on HYBRID.

### Winning reputation

- **Hits HYBRID sees** on a pirate (w -0.8).
- **Repairs** by maintenance drones on HYBRID ([Repairs](#repairs-by-maintenance-drones)).

### Other interactions

- **The fight**: it looks the player's ship over, then attacks it; crew members with some agendas remark on it.
  Destroyed, it leaves its Singularity Core, *Research material*, 1,000,000 E$
  ([`HybridHunterHuntingPlayer`](EVENTS.md#hybridhunterhuntingplayer), GAME.md [HYBRID](GAME.md#hybrid)).

## Racers (`racer`, `racerracing`)

The ring racers' *Bald Eagle* ([Races](EVENTS.md#races)), not independent of its faction (`story/RingRace.gd`): `racer`
while it talks, `racerracing` from the race's "Go!" until a rematch is set up. Each one is a faction of its own, with a
standing of its own, and the same default towards the player: curious (curiosity 0.3), nothing else.

### Losing reputation

- **Hits** on the racer, for the faction it is in at the time. Racers of that faction that see it take it as witnesses
  (w 1).
- The racers' fearful and hateful lines move Vilcy's standing, not theirs (under [Vilcy](#vilcy-vilcy)).

### Winning reputation

- **Repairs** by maintenance drones on the racer ([Repairs](#repairs-by-maintenance-drones)).
- The player's "Let's do this, {target/shipname}.", answered "Okay, setting up the drone...": `racer` hostility -0.15,
  fear -0.15, support +0.15.
- After the player's "Bring it on {target/shipname}!", "Too much activity going on in the rings now. Maybe another
  time." (after a first race, `ringrace` 1 or more): `racer` fear -0.1 with fear its strongest, hostility -0.1 with
  hostility its strongest.

### Other interactions

The racers' conversation is in EVENTS.md [Races](EVENTS.md#races).

- **The first meeting**: the racer turns the player's ship down and sends them to its friends at Enceladus, which
  opens the racing gear.
- **The race**: deep enough in the ring, with the racing drone in sight, each pays 250,000 E\$; whoever takes the drone
  into their hold first gets the 500,000 E$ pot.
- **A Racing Site**: for a player not geared up, a race a day later, 3 km away.
- **Its ship**: the racer sells its *Bald Eagle* for 10,000,000 E$.

## Factions without reputation

- **The racing drone** (`racedrone`, [Racing drone](GLOSSARY.md#racing-drone)): independent of its faction, and its
  lines have no faction share, so nothing moves its standing. Default towards the player: avoid (fear 0.6). It carries
  the pot of a race ([Racers](#racers-racer-racerracing)).
- **Frozen factions** (`Factions.gd` `frozenFactions`): `player`, `helpless` (a ship out of remass or power, a derelict)
  and `ai.berserk` (the drones of *The Hive*, [`BiggerMoonletLocust`](EVENTS.md#biggermoonletlocust): hostile to the
  player, the miners, the pirates, the military and minerals, supportive of `ai`) always feel their defaults; their
  standing is never read.
- **The claim beacons** (`civilianclaim`, `ships/drone/ClaimBeacon.tscn`), independent of their faction, whose lines
  have no faction share. What one does to the player's own claim is under [Miners](#miners-civilian).
- `military`, `mineral` and `asteroid` (and the oddities' `oddity`, the moonlets' `moonlet`) are only what others feel
  something towards, or no one's: no ship of theirs feels anything towards the player.
