Mass drivers that aim by themselves aim where a moving target will be when the round gets there.

## What changes

A mass driver fires solid rounds, which take a moment to reach their target. Two of them aim by themselves: the
*NDPT-4205*, a turret, and the *AEMD-14 mass driver*, which turns a little either way on its mount.

Without the mod, they aim straight at their target. A target moving across their line of fire, or one your ship flies
past, has moved on by the time the round gets there, and the round misses behind it.

With the mod, they aim where the target will be when the round gets there, worked out from how the game fires the
round: how fast it leaves, at the weapon's *Mass driver power* and *Wear*, and how the target moves compared with your
ship. They fire once they are aimed there, and the round meets the target.

What still makes a round miss stays as in the game: a *Warped barrel* spreads the rounds, a *Misalignment* fires them a
little to the side, a target can speed up or turn after the shot, a turret may not turn fast enough, and a shot is
weaker if your ship runs out of stored power during it.

The turrets' *Safety Protocol* and *Ignore obscured targets*, in the *Tuning* screen, check the line to where the round
will go, and *Targeting criteria: turret movement distance* counts the turn to there when a turret picks its target.

It works the same on every ship: other ships' turrets and gimballed mass drivers aim ahead too, also at you. Weapons
that aren't mass drivers, such as the *ONMWG-650*, aim as before.

## Changes how the game plays

Your turrets and gimballed mass drivers hit moving targets that the game's aim would miss, and so do other ships'. The
turrets' safety checks and their choice of target follow that aim.

If a turret or a gimballed mass driver does something wrong, try again without the mod before you report a bug to the
game's developers.

## Works with other mods

- [TurretLockableFacing](TurretLockableFacing): while its facing lock is on, your turrets point where you lock them and
  pick no target, so there is nothing to aim ahead of. Switched off, they aim ahead again.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
-->
