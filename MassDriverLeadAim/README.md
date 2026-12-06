# MassDriverLeadAim - ΔV: Rings of Saturn

The mass drivers that aim by themselves, the *NDPT-4205* turret and the *AEMD-14 mass driver*, aim where a moving
target will be when the round gets there, not where it is now.

## Warning
This mod changes how the game plays. Compared to vanilla:
- the mass drivers on turrets and gimballed mounts aim ahead of a target that moves compared with your ship, so they
  hit what the game's aim misses: a target crossing their line of fire, or one your ship flies past;
- that holds on every ship: other ships' mounts aim the same way, at you too;
- *Safety Protocol* and *Ignore obscured targets* check the line to where the round will go, and the turret's choice of
  target (*Targeting criteria: turret movement distance*) counts the turn to there.

Before reporting a bug with a turret or a gimballed mass driver to the game's developers, check that it also happens
without the mod.

## What it does and why
- **What:** a mount whose weapon is a mass driver turns to where its target, keeping its velocity compared with the
  ship, meets the round, and fires once its aim is within the game's tolerance there. The point is worked out from how
  the game fires the round: how fast it leaves at the weapon's *Mass driver power* and *Wear*, where it spawns ahead of
  the weapon, and that it keeps the ship's velocity.
- **Why:** the game aims straight at the target, so a target moving compared with the ship is missed by how far it
  moves while the round flies: a roid crossing your bow 300 m away at 100 m/s is missed by several metres. A round
  should miss only for the reasons the game means it to.
- Left as in the game: the spread of a *Warped barrel*, a *Misalignment* (the weapon turned off its mount), a target
  that speeds up or turns after the shot, how fast the mount turns, and a round slowed because the ship's stored power
  ran dry during its shot (it needs more lead than any aim gives, so it passes closer than the game's would, or hits).
- Mounts whose weapon isn't a mass driver (the *ONMWG-650*, the *CL-200AP pulse mining laser*) are left alone.

## For modders
- Script extension of `res://ships/modules/PDT.gd` (`installScriptExtension` in `ModMain.gd`), every gimballed mount's
  script: the turrets and the mounts that turn a little (`gimbalLimit`). The tag `group = PDT` in `Mod.manifest` names
  that game script.
- How the game aims: `PDT.gd` `_physics_process` turns the pivot to the angle from the pivot to its target
  (`getTarget`) plus `aimOffset` (the scene's turn of the weapon, in degrees), and fires once within `accurancy` of it;
  the angle part of `score` (its target choice) is the turn to that same angle; *Safety Protocol* and *Ignore obscured
  targets* (`esp`, `ess`) trace rays along the line to the target (`isSafeToFire`, through
  `isSafeToFireWithAngleAdjustment`).
- How a round flies (`weapons/massdriver.gd` `_physics_process`, `weapons/projectiles/projectile.gd`): one push of the
  tuned thrust (`thrust`, times the square root of `getPowerDraw` over `powerDraw`) each physics frame while its stage
  is within `timeFire`, with the energy it gets; then the round spawns ahead of the weapon (`velOffsetFactor` times the
  ship's speed, `constantSpawnDistanceRange`, a random share of `randomSpawnDistanceRange`) with the ship's velocity,
  drifts one physics step, and gets the whole push less what wear takes (`chokeCache`) as one impulse; nothing slows it
  after (the game has no gravity or damping). In the frame moving with the ship it flies straight along the barrel.
- What leads: the mount aims where the target, moving at its velocity relative to the ship, meets a round that starts
  ahead of the pivot by the weapon's place on the barrel and the mean spawn distance (`_MDLA_MEAN_RANDOM_SPAWN`), one
  physics step late, at the muzzle speed worked out with all the energy each push draws (`_mdlaMuzzleSpeed`, the
  game's own loop of pushes, so it follows the physics step, which the *Physics Simulation FPS:* setting and bullet time
  change). The intercept is the smallest positive root of a quadratic (`_mdlaInterceptTime`), and the lead is the angle
  from the target to that point, seen from the pivot (`_mdlaLeadAngle`; 0 when there is none, or for a mount whose
  weapon isn't a mass driver).
- Overrides:
  - `getTarget`: the game's code calls it right before it aims at what it returns, so the target's lead goes in
    `aimOffset` from there to the end of that physics frame (a deferred call, `_mdlaRestore`, which runs once every
    node's `_physics_process` is done); outside that window `aimOffset` is the scene's, kept by `_ready`
    (`_mdlaSceneOffset`), which doesn't call the parent's (Godot runs `_ready` at every level).
  - `score`: each candidate's own lead in `aimOffset` for the call, then what was there put back.
  - `isSafeToFireWithAngleAdjustment`: the lead added to each ray's angle, with the game's range and its rule that a
    first hit on the target counts as clear.
- The weapon: the mount's `system`, or the weapon its hardpoint holds (`ships/WeaponSlot.gd` `system`), when it has
  every member in `_MDLA_WEAPON_MEMBERS` and `getPowerDraw`; found once (`_mdlaWeapon`, `_mdlaIsMassDriver`), with its
  round's mass read from one instance of its round's scene, as `massdriver.gd` `_ready` reads it.
- Constants: `_MDLA_MEAN_RANDOM_SPAWN`, `_MDLA_WEAPON_MEMBERS`. Members: `_mdlaSceneOffset`, `_mdlaLeading`,
  `_mdlaWeaponNode`, `_mdlaRoundMass`; helpers `_mdlaRestore`, `_mdlaLeadAngle`, `_mdlaWeapon`, `_mdlaIsMassDriver`,
  `_mdlaMuzzleSpeed`, `_mdlaInterceptTime`. No tunables. Other mods may extend `PDT.gd` too: this one overrides only
  the three functions above, each calling the parent's, and `_ready`; code that reads `aimOffset` outside the lead's
  window sees the scene's.
- Tested in the harness (`_tests\`, suite `lead`): a headless Godot 3.6 with the game's `PDT.gd` and `massdriver.gd`,
  stubs, and the engine's physics moving the rounds and their targets. The real check is playing the game.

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
