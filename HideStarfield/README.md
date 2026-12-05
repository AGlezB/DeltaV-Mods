# HideStarfield - ΔV: Rings of Saturn

A *Hide Starfield* switch in the game's Accessibility settings hides the starry sky behind the rings, wherever it
shows.

## What it does and why
- **What:** the game's settings (*Settings* on the title screen and in the pause menu, the *Accessibility* tab) get
  a switch, *Hide Starfield*, right under *Reduce Flickering*. The switch starts off (`DEFAULT` in `Shared.gd`): until
  you turn it on, the sky shows as in the game. While the switch is on, the starry sky behind the asteroids is hidden:
  in a dive, on the title screen, in the credits and the screensaver, wherever the game draws it. The switch works as
  the game's own switches there: a change shows at once, *Save settings* keeps it, *Cancel* (or Esc) puts it back, and
  it is saved with the game's settings, for every save game. Since the pause menu has the settings, the switch can be
  flipped in the middle of a dive.
- **What not:** switched off, the game decides as without the mod: the sky shows only with *Postprocessing* on and
  *Lights* at 0 or more, and with the *Asteroid Opera* DLC only with its *Realistic Background*. Nothing else on
  screen changes.
- **Why:** a plain black background makes pictures of the game easier to read, and some players find the sky busy.
  The game's own ways to hide it (*Postprocessing* off, *Lights* at their lowest) take much more with it.
- The switch's text is in `HideStarfield/i18n/en.po`.

## For modders
- Three script extensions (`installScriptExtension` in `ModMain.gd`, all from its `_init`). The tag
  `group = GalaxyBackground` in `Mod.manifest` names the game script whose look the mod changes.
  - `Code.gd` → `res://sfx/GalaxyBackground.gd`, the starry sky: a full-screen shader (`sfx/GalaxyBackground.tscn`,
    `shader/galaxy.shader`) in the asteroid field (`AsteroidField.tscn`), which the ring scene, the title screen, the
    credits and the screensaver hold.
  - `GameSettings.gd` → `res://Settings.gd`, the game's `Settings` autoload, which keeps the game's settings.
  - `SettingsScreen.gd` → `res://menu/SettingsLayer.gd`, the game's Settings screen (`menu/SettingsLayer.tscn`), on
    the title screen and in the pause menus.
- **The sky.** `GalaxyBackground.gd` `setup()` decides whether the sky shows (the DLC's background,
  `cfg.display.postprocessing`, `cfg.display.lights`), at `_ready` and on every `Settings.settingsChanged`. The mod
  overrides it: it calls the parent's, then, while the switch is on, hides the sky and stops its `_process`, which
  only feeds the shader the camera. The parent's decision stands while the switch is off.
- **The setting.** It lives in the game's settings, `Settings.cfg`, as one entry under the mod's id from
  `Mod.manifest` (a section of its own in `user://settings.cfg`), with `formatVersion` (`FORMAT_VERSION`),
  `modVersion` and the switch (`KEY`). `Settings.gd` `loadFromFile` reads only the keys already in `cfg`, and
  `saveToFile` writes every section. `GameSettings.gd` overrides `loadFromFile`: it makes the entry whole
  (`ensureEntry`), so that the game's loop reads it, calls the parent's, then makes it whole again: a switch that
  isn't a bool gives the default, and the versions are the mod's. The autoload's `_ready` calls `loadFromFile`, then
  `saveToFile`, so the entry is in the file from the first start. Removing the mod leaves the section in the file,
  where the game ignores it.
- **Cancel.** The screen's *Cancel* (and Esc) calls `loadFromFile` again, then `applySettings`, which emits `settingsChanged`
  only when `cfg` changed since its own last run; a switch toggled then put back by Cancel gets no signal from it. So
  `GameSettings.gd` emits `settingsChanged` itself when a load changes the switch.
- **The row.** `SettingsScreen.gd` `_ready` copies the game's *Reduce Flickering* switch (`duplicate()`), so the row
  has its look and its script, `menu/SteamingMode.gd`, the game's generic switch: it writes
  `Settings.cfg[section][setting]` and emits `settingsChanged` when toggled, and reads the value back when shown. Its
  connections are made in its `_ready`, not stored in the scene, so the copy makes its own. The copy gets the mod's
  name, text, `section` (the mod's id) and `setting` (`KEY`), and goes right under the original
  (`add_child_below_node`). A screen without that switch, or that already has the row, is left alone. The D-pad
  reaches it by layout, as the game's switches there, which have no focus neighbours set; the game's tooltip node
  (`menu/sfx/PlaySoundsOnTheseButtons.gd`) walks the screen over the frames after `_ready`, so the row gets the
  game's sounds too. Other mods may add to this screen: this one adds only its own row.
- **The texts.** `i18n/en.po` holds the switch's text. `ModMain.gd` loads it with `load()` and
  `TranslationServer.add_translation`, as the game loads its own `.po` files. English is Godot's fallback language, so
  every language shows it until it gets its own file. The mod loader's `addTranslationsFromCSV` is not used: it reads
  nothing from a mod's zip.
- **`Shared.gd`**, static, never instanced, holds what the three scripts share: `KEY`, `DEFAULT`, `FORMAT_VERSION`,
  `MANIFEST`, `isOn()` (the switch in the autoload's `cfg`), `isOnIn(cfg)` (in any `cfg`; reading never writes),
  `ensureEntry(cfg)`, `modId()` and `modVersion()` (read once from `Mod.manifest`, kept as metadata of the script).
- Overrides: `setup` (calls the parent's), `loadFromFile` (calls the parent's) and `_ready` (doesn't: Godot runs
  both). Members: `HideStarfield` (the preload of `Shared.gd`) in each extension; `_HS_GAME_ROW`, `_HS_ROW_NAME` and
  `_HS_ROW_TEXT` in `SettingsScreen.gd`.
- Tested only outside the game, in a headless Godot 3.6 with the game's `Settings.gd`, `GalaxyBackground.gd`,
  `SettingsLayer.gd` and `SteamingMode.gd`, and stubs of the game's autoloads (the `starfield` suite of the
  repository's test harness). The real check is playing the game.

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
