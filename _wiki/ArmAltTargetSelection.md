Your ship's arm only goes for what it can really reach, takes derelicts and other ships before anything else, and
picks the chunk that is easiest to bring in.

## What changes

The arm is the AR-1500 Manipulator: the robot arm some ships carry to grab chunks of ore and feed them into the
ship's Grinder or Excavator. It can also hold on to other things, such as a derelict (an abandoned ship you can bring
home), a lifepod or a container.

- **Where it looks.** Without the mod, the arm looks for chunks in a big box in front of the ship. The box reaches
  about 78.5 m ahead, but the arm only reaches 45 m, so it often picks a chunk it can't bring in yet. With the mod,
  the arm only looks where it can reach: a half circle in front of it.
- **What first.** Without the mod, the arm takes whatever came into range first. A derelict is never taken in, so it
  soon gets to the front of the line, and the arm goes for it as soon as it is free. With the mod, the arm goes for
  derelicts first, then other ships, then everything else (lifepods, containers, drones, frozen bodies and the like),
  then chunks, and roids last.
- **Which chunk first.** Among targets of one kind, such as the chunks, the arm takes the one best lined up with your
  Grinder or Excavator: how well a chunk is lined up counts three times as much as how close it is to them. That
  chunk is the quickest to bring in. Once the arm has picked a target, it keeps it until it is taken in or lost, as
  in the game: a derelict that comes into reach waits until the chunk the arm has is in.
- **Right in front of the ship.** Without the mod, the arm never takes anything in the first 7 m in front of it.
  With the mod it does, but last among targets of its kind: a chunk that close is awkward to bring in. A derelict
  alongside your ship still comes before any chunk.
- **Switching the arm off.** When you switch the arm off, it lets go of what it holds and forgets the rest at once.
  When you switch it back on, it picks a fresh target.
- **A ship your repair drones are fixing.** Your OME Maintenance drones, the nanodrones that repair ships, also repair
  a derelict you set to *Friendly* in the *Pilot* tab of the Onboard Maintenance System (press **J**). Without the mod,
  the arm ignores a ship while the drones repair it, even right in front of it, until the repair is done: it looks as
  if the arm has stopped working. With the mod, the arm takes it at once, and the drones keep repairing it while the
  arm holds it. This works around a bug in the game, and will go once the game fixes it.

![The Eagle-Prospector-VP from above, facing right: the arm's search box without the mod, and its half circle with the mod](images/ArmAltTargetSelection-area.png)

The picture shows the Eagle-Prospector-VP from above, facing right, with the arm at the white dot. The dashed box is
where the arm looks without the mod. The blue half circle is where it looks with the mod. What is in the purple strip
right in front of the arm comes last among targets of its kind.

It works on every ship that carries the arm. On the OCP-209, whose arm points out of an opening in its side, the half
circle points that way too.

## Changes how the game plays

Compared to the normal game, your arm:

- only takes what it can reach, instead of from the game's much bigger box;
- also takes what is right in front of it, but only when nothing else of the same kind is in reach;
- goes for derelicts first, then other ships, then everything else, then chunks, then roids, and among each kind for
  the one best lined up with your Grinder or Excavator, not the one that came into range first;
- lets go and forgets its targets as soon as you switch it off;
- takes a ship your OME Maintenance drones are repairing, which the game keeps from it until the repair is done (a
  workaround for a bug in the game, until the game fixes it).

If the arm does something wrong, try again without the mod before you report a bug to the game's developers.

## Works with other mods

It works together with [ArmAltPullBehavior](ArmAltPullBehavior), which changes how the arm brings a chunk in, or on
its own.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
ArmAltTargetSelection/Code.gd BALANCE = 0.75 -> three times as much
ArmAltTargetSelection/Code.gd AREA_SEGMENTS = 16 | images/ArmAltTargetSelection-area.png
game: 45 m, how far the AR-1500 reaches (ships/modules/SalvageArm.tscn scale, Arm.gd armLength)
game: 78.5 m and 7 m, where the arm's own search box ends and starts, ahead of the arm (ships/modules/SalvageArm.tscn, DockingArm.tscn areaDockArea)
-->
