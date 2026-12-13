Your ship's arm brings each chunk into the *Grinder* or *Excavator* along a smooth curve, clear of the rotors, the claws
and the hull, and holds it steady while you turn and thrust, slowing your turns to what it can hold.

## What changes

The arm is the *AR-1500 Manipulator*: the robot arm some ships carry to grab chunks of ore and feed them into the
ship. The mod only changes ships with a *Grinder* (two spinning rotors at the front, like the *Vulture Prospector*) or
an *Excavator* (a beak that opens in the middle, like the *Eon Interstellar Model E*). On other ships, such as the
*OCP-209*, the arm works as in the normal game.

- **While you feed** (holding the excavator key, which pulls the chunk in): without the mod, the game pushes the chunk
  straight back towards the ship, so a chunk off to one side hits the rotors, the claws or the hull. With the mod, a
  chunk in front comes straight in, and one from the side or from beside the hull curves round and comes in at an
  angle the rotors can take, never touching their outer side. It doesn't stop on the way, and the arm pulls it as hard
  as it can hold it on its curve, also while you turn, so it gets in sooner. Once between the rotors or claws, it turns
  in towards the middle of the hold.
- **No damage from feeding:** until your ship counts a chunk as cargo, a moment after it goes into the hold, a chunk
  that hits the hull too hard damages what is near the hit, such as the front thrusters of the *Vulture Prospector*,
  just outside its hold. With the mod, the arm slows each chunk down before it reaches the rotors or claws, to a speed
  at which a hit damages nothing: about 22 m/s for a 3 t chunk, slower for heavier ones. A chunk may still touch the
  walls of the hold on its way in, as feeding opens the *Vulture Prospector*'s rotors wider than its hold, and the hold
  behind the claws of the *K37 TNTRL* is barely wider than a chunk, but never hard enough to do damage.
- **While you don't feed:** the arm holds the chunk at a spot in front of the ship, about 34 m ahead of the arm, as in
  the game. With the mod it keeps it there while you thrust and turn, as far as the arm is strong enough. A chunk
  beside the hull first moves straight forward, so it doesn't scrape along the hull.
- **When you turn or brake:** a chunk lighter than 10 t (every chunk of ore, lifepods, drones) is held closer to the
  ship, so the turn doesn't pull it out of the arm's reach; it goes back out a few seconds after. A derelict ship the
  arm holds stays where it is, so it never bumps into yours.
- **Turning while the arm holds something:** from the moment the arm locks on to a chunk, your ship turns no faster
  than the arm can hold it, so you can grab a chunk and turn at once to line up on the next one without losing it. The
  autopilot turns the ship more slowly when you turn with the mouse, with the turn keys while the *Fly-by-wire system*
  is on (in the *Tuning*), or when the autopilot steers by itself. The farther from your ship's centre the arm holds it,
  the slower you turn, so a chunk pulled in closer lets you turn faster. Right after the arm locks on, before it has
  reached the chunk, you turn more slowly still: the game lets go of a chunk that moves too fast compared with the spot
  where the arm holds it, far ahead of your ship, or that gets too far from that spot, and turning swings that spot
  round quickly. So when the arm locks on to a chunk far from that spot, your ship barely turns for a moment, until the
  arm has pulled the chunk in a little. With nothing held, your ship turns as the *Autopilot angular velocity limit* in
  the *Tuning* says.
- **Hard turns:** the arm still has its limits. A burn stronger than the arm, a knock, or the turn keys while the
  *Fly-by-wire system* is off can swing the chunk out, and if it goes past the arm's reach, the arm lets go of it.
- **Same cost:** the mod's pull uses as much power, and wears the arm as much, as the game's own would, pulling as
  hard. While you feed, it pulls hard to bring chunks in sooner, so the arm wears more with each chunk than a gentler
  pull would.

![While feeding: the paths a chunk takes into the Grinder of a Vulture Prospector, coloured by speed](images/ArmAltPullBehavior-feeding.png)

![While not feeding: the paths a chunk takes to the spot where the arm holds it, and how far in it is held while the ship turns](images/ArmAltPullBehavior-not-feeding.png)

The pictures show the *Vulture Prospector* from above, facing up, with a closer view of its *Grinder* on the right. Each
line is the path of a 3 t chunk from where the arm grabs it, with the ship still: green where it moves fast, red where
it moves slowly. The red line is a safety line in front of the rotors. In the first picture, while you feed, the
rotors are open as feeding opens them, and the orange dots are the front thrusters: a chunk in the shaded area comes
straight in; from anywhere else it curves round to one of the two circles and then comes straight in, passing inside
the crosses and slowing down before the rotors; between the rotors, it turns in towards the middle of the hold. In the
second picture, while you don't feed, the square is
where the arm holds a chunk, and the blue dot is how far in it is held while you turn or brake.

## Changes how the game plays

Compared to the normal game, on ships with a *Grinder* or an *Excavator*, your arm:

- while you feed, brings each chunk in along a curve that keeps it off the outer side of the rotors or claws, without
  stopping it on the way, faster than the game does, but slows it down before the rotors or claws to a speed at which a
  hit on the hull damages nothing;
- while you don't feed, holds the chunk steady in front of the ship while you thrust and turn, and holds a light one
  closer while you turn or brake;
- keeps a held chunk moving with the hull, so turning the ship doesn't fling it away or push it into the rotors or
  claws;
- from the moment it locks on to something, slows your ship's turns to what it can hold, and to what keeps the game
  from letting go of it.

On other ships nothing changes. If the arm does something wrong, try again without the mod before you report a bug to
the game's developers.

## Works with other mods

It works together with [ArmAltTargetSelection](ArmAltTargetSelection), which changes which chunk the arm goes for,
or on its own.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
ArmAltPullBehavior/Code.gd CLOSER_MASS_LIMIT = 10.0 -> 10 t
ArmAltPullBehavior/Code.gd CHUNK_RADIUS_CLEARENCE_FACTOR = 4.0 -> 4 chunk radii | images/ArmAltPullBehavior-feeding.png, images/ArmAltPullBehavior-not-feeding.png
ArmAltPullBehavior/Code.gd TURN_FACTOR = 0.5 | images/ArmAltPullBehavior-feeding.png
ArmAltPullBehavior/Code.gd RESPONSE_RATE = 8.0 | images/ArmAltPullBehavior-feeding.png, images/ArmAltPullBehavior-not-feeding.png
ArmAltPullBehavior/Code.gd CLOSER_FULL_SHARE = 0.3 | images/ArmAltPullBehavior-not-feeding.png
ArmAltPullBehavior/Code.gd FEED_STRENGTH_SHARE = 0.7 | images/ArmAltPullBehavior-feeding.png
ArmAltPullBehavior/Code.gd HIT_ENERGY_SHARE = 0.7 | images/ArmAltPullBehavior-feeding.png
ArmAltPullBehavior/Code.gd IMPACT_ENERGY_LIMIT = 100.0 | images/ArmAltPullBehavior-feeding.png
ArmAltPullBehavior/Code.gd IMPACT_ENERGY_DIVISOR = 2000.0 | images/ArmAltPullBehavior-feeding.png
game: 34 m, the arm's dock slot ahead of the arm, rounded from 33.75 m (ships/modules/SalvageArm.tscn areaDockSlot)
note: 3 t, the chunk in the pictures (worked out in the test harness)
note: 22 m/s, how fast a 3 t chunk goes near the hull, from HIT_ENERGY_SHARE, IMPACT_ENERGY_LIMIT and IMPACT_ENERGY_DIVISOR (also in the feeding picture): change it with them
-->
