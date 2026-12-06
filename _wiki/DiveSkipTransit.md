Skips the cutscenes of a dive, each with its own switch, so you get to the mining sooner, or plays the trip to and from
the rings faster, and can give you your ship without the game braking it for you.

## What changes

A dive has several cutscenes: moments where the game flies your ship and you just watch. With the mod, these are
skipped:

- **The transit.** Every dive starts with your ship arriving in the rings and braking, under the title card, and ends
  with it burning away from the rings, back to the station. Without the mod you watch both, and holding Space speeds
  them up to 3x. With the mod, you start in the rings in control from the first moment, and when you leave, the
  station loads at once.
- **The launch sequence.** After *Launch Ring Dive* and the dive entry point, your ship leaves the station's dock.
  With the mod, you go straight to the rings.
- **Astrogation.** When you travel with *PLOT A COURSE*, the trip is a cutscene. With the mod, once the course is
  done, your ship is right where the trip would leave it, still moving at the travel speed, and the trip's time has
  passed.
- **The rescue.** When you run out of remass (your ship's propellant), a rescue ship comes for you. With the mod, the
  station loads at once. The time you spend stranded still passes.
- **The game over.** After a reactor meltdown, you go straight to the title screen.
- **Arriving at the station.** Back at the station, the menu works at once, instead of after the screen fades in.

Skipping isn't free: the remass and the in-game time a skipped cutscene would have used are still taken, worked out
with the game's own formulas. The remass you have left after a dive carries over to the next one, so the mod keeps
that fair.

**Watching the transit instead:** switch its skip off, and the transit plays at the speed you set, without holding
Space, from 1x up to 24x. Faster than 3x it plays without sound, and a slow computer may not reach the speed you set.

**Keeping your speed:** without the mod, the game brakes and turns your ship for you before you get it: in the arrival
cutscene, and after astrogation, where the autopilot brakes it to a stop. A switch, off at first, stops that, so you
decide what your ship does from the first moment:

- At the start of a dive there is no arrival cutscene at all, whatever the *Transit* settings: you take over right
  where the game puts your ship, about 1.1 km before the dive entry point, coming in at 126 m/s, tail first.
- After astrogation, your ship keeps the speed it arrives with, whether the trip was skipped or played.

The autopilot holds that speed and heading until you change them. Nothing is taken for the braking, since it doesn't
happen.

**The game's notices**, such as *Acquired* with the name of a ship you salvaged, take a few seconds in the upper half
of the screen. When the station loads at once, or the trip back plays too fast for them, they show at the station
instead.

## Settings

Hold **Shift** and click *Launch Ring Dive* to open the settings (a plain click still launches a dive). With a
gamepad, highlight *Launch Ring Dive*, hold **LT** and press **X**. The small badge beside the entry reminds you how:
it reads *Shift*, or *LT+X* while you play with a gamepad (the game's *Controls* setting at *Gamepad*, or at *Auto*
once you use the gamepad), and pointing at it, or highlighting the entry with a gamepad, tells you what to do.

The settings show where the Tuning screen does, and close with Esc (B on a gamepad) or when you pick another entry of
the menu. At the top, a window explains the setting you have selected. The skips marked (\*) take remass.

Every skip starts switched on, and *Keep arrival velocity* off. The settings are the same for all your save games.

The *Transit* group:

| Setting | What it does | At first |
|---|---|---|
| *Skip both ways* (\*) | Skips the arrival in the rings and the trip back to the station. | on |
| *Speed when played* | How fast the transit plays while it isn't skipped, from 1x to 24x. Dimmed while the transit is skipped. | 1x |

The *Skip* group:

| Setting | What it skips | At first |
|---|---|---|
| *Launch sequence* | Leaving the station's dock. | on |
| *Astrogation* (\*) | The trip after *PLOT A COURSE*. | on |
| *Keep arrival velocity* | The game braking and turning your ship before you get it: at the start of a dive (with no arrival cutscene at all), and after astrogation. | off |
| *Rescue* | The rescue ship flying in when you're out of remass. | on |
| *Game over* | The game over cutscene after a meltdown. | on |
| *Arrival at the station* | The station's fade-in. | on |

![The settings screen: the description of the selected setting at the top, then the Transit and Skip groups, every skip switched on and Keep arrival velocity off](images/DiveSkipTransit-settings.png)

## Changes how the game plays

The mod tries not to change the game, but compared to the normal game:

- the remass a skipped cutscene would burn is worked out instead of flown, so it can be a little off: the burn away
  from the rings is an estimate, and can take a bit more remass than the cutscene would;
- you don't see the rescue ship fly in, or your ship explode;
- a transit played faster than 3x has no sound;
- with *Keep arrival velocity* on, the game no longer brakes and turns your ship for you at the start of a dive and
  after astrogation: braking is up to you;
- the game's playtime counts only the time you really play.

Any skip can be switched off. If a cutscene, your remass or the in-game time around a cutscene goes wrong, try again
without the mod before you report a bug to the game's developers.

## Install

See [Installing mods](Home#installing-mods).

<!-- wiki-values (checked by wiki.ps1)
game-checked: 1.93.1
DiveSkipTransit/Code.gd _DST_SPACE_SPEED = 3.0 -> 3x
DiveSkipTransit/Badge.gd PAD_MODIFIER_NAME = "LT" -> LT
DiveSkipTransit/Badge.gd PAD_BUTTON_NAME = "X" -> X
DiveSkipTransit/SettingsUI.gd REMASS_MARK = "(*)" | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_REMASS_NOTE = "%s Affects remass: what the skipped cutscene would burn is charged, worked out from the game's formulas." | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_GROUP_TRANSIT = "Transit" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.skipTransit.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_TRANSIT = "Skip both ways" | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_TRANSIT_DESC = "Skips the transit cutscenes: the arrival in the ring at the start of a dive, and the return to the station at the end.\n\nThe remass and in-game time they would have cost are charged, worked out from the game's formulas. The burn away from the ring is an estimate." | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.transitSpeed.default = 1.0 -> 1x | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.transitSpeed.min = 1.0 -> 1x
DiveSkipTransit/Settings.gd SETTINGS.transitSpeed.max = 24.0 -> 24x
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_TRANSIT_SPEED = "Speed when played" | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_GROUP = "Skip" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.skipLaunch.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_LAUNCH = "Launch sequence" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.skipAstrogation.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_ASTROGATION = "Astrogation" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.keepVelocity.default = false -> off | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_KEEP_VELOCITY = "Keep arrival velocity" | images/DiveSkipTransit-settings.png
game: 126 m/s, the speed the ship comes in at when it arrives in the rings (Game.gd _ready initialSpeed: desiredAcceleration times Game.tscn's initialCutsceneTime)
game: 1.1 km, how far before the dive entry point the ship arrives (Game.gd _ready initialPosition, from initialSpeed and initialCutsceneTime)
DiveSkipTransit/Settings.gd SETTINGS.skipRescue.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_RESCUE = "Rescue" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.skipGameOver.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_GAME_OVER = "Game over" | images/DiveSkipTransit-settings.png
DiveSkipTransit/Settings.gd SETTINGS.skipStationFadeIn.default = true -> on | images/DiveSkipTransit-settings.png
DiveSkipTransit/i18n/en.po DIVESKIPTRANSIT_SKIP_STATION_FADE_IN = "Arrival at the station" | images/DiveSkipTransit-settings.png
-->
