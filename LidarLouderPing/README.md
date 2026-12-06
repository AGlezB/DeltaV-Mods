# LidarLouderPing - ΔV: Rings of Saturn

The LIDAR's ping for sensor contacts plays louder, by as much as you set in the game's Accessibility settings.

## What it does and why
- **What:** the ping the LIDAR plays for each contact it finds is louder, by the boost set on the slider
  *LIDAR ping boost* in the game's settings (*Settings* on the title screen and in the pause menu, the *Accessibility*
  tab), below the game's switches there and above the *Asteroid Opera* DLC's settings. One boost for the whole game:
  it works as the game's own sliders do, a change applies at once (also in the middle of a dive, from the pause menu),
  *Save settings* keeps it, *Cancel* (or Esc) puts it back, and it is saved with the game's settings, for every save
  game. It starts at `DEFAULT`, which leaves the game's volume: until you raise it, the mod changes nothing. The ping
  in the LIDAR preview of the Tuning and Equipment screens is louder too. The switch
  *Audible feedback for sensor contacts*, in the ship's Tuning, still turns the ping on and off.
- **Hear it while choosing:** while the slider has the focus, it plays a short sequence of pings every
  `LOUDER_PING_DEMO_INTERVAL` seconds: from a contact at the edge of the LIDAR's range, one halfway and one close
  (`LOUDER_PING_DEMO_RANGES`), with `LOUDER_PING_DEMO_GAP` seconds of silence between them, so the boost sounds as it
  will in flight.
- **What not:** the game's own way of playing it is kept. Contacts that are far away ping louder and lower, and
  contacts that are close ping quieter and higher (the game plays the ping at −10 dB for a far contact and −40 dB for
  a close one); the mod adds the same boost to both. The game's volume settings still apply: *Ambient Sounds* on most
  ships (the K225 and the Kitsune play it as a sound effect), *Effects volume* and *Master volume*.
- **Why:** the ping is easy to miss over the rest of the ship's sound.
- About every 10 dB sounds twice as loud; 0 dB leaves the game's volume. With a large boost the game holds the pings
  back and briefly lowers other sounds along with them.
- What pings is up to the game: anything a LIDAR ray hits whose LIDAR response is above 1, such as mineral chunks
  with any purity, ships, equipment and projectiles. Plain rock does not.
- The slider's default, range and step (`DEFAULT`, `MIN`, `MAX`, `STEP`) are constants at the top of
  `LidarLouderPing/Shared.gd`, and the demo's distances, gap and interval at the top of `LidarLouderPing/PingDemo.gd`,
  which you may edit inside the zip. The slider's label and hint are in `LidarLouderPing/i18n/en.po`.

## For modders
- Three script extensions (`installScriptExtension` in `ModMain.gd`, all from its `_init`). The tag `group = LIDAR`
  in `Mod.manifest` names the game script whose sound the mod changes.
  - `Code.gd` → `res://hud/LIDAR.gd`, the LIDAR display of every ship's HUD (`hud/Display-*.tscn`) and of the Tuning
    and Equipment previews (`hud/components/LIDAR.tscn`).
  - `GameSettings.gd` → `res://Settings.gd`, the game's `Settings` autoload, which keeps the game's settings. It is
    installed from `_init` because the engine creates the autoload afterwards, from its script's path, so the autoload
    itself gets the extension.
  - `SettingsScreen.gd` → `res://menu/SettingsLayer.gd`, the game's Settings screen (`menu/SettingsLayer.tscn`), on
    the title screen and in the pause menus.
- **The ping.** It is the LIDAR's `Bleep` child, an `AudioStreamPlayer` with `sfx/PitchAdjustedAudio.gd` and
  `hud/LIDAR_beep.wav`, held in `soundBleep` (`onready`). `_physics_process` sets its `pitch_scale` and `volume_db`
  before every ping, from how far away the contact is (`volume_db = w * -30 - 10`, with `w` 1 at the LIDAR and 0 at
  its range), and plays it only while `doBleep` is true, which `onSetup` reads from the ship's tuning
  (`getBleepSound`, `TUNE_AUDIO_LIDAR`).
- **The boost.** Because `volume_db` is set anew for every ping, a gain on the player would be lost. The mod moves
  the player to a bus of its own instead (`Shared.gd` `route`), named `<the player's bus> (LidarLouderPing)`
  (`BUS_SUFFIX`), that sends to the player's bus with the boost as its volume. From there the sound goes the way it
  went before (`default_bus_layout.tres`): `ShipBowels` (or `SFX` on the K225 and the Kitsune) → `SFX` → `Sounds` →
  `Master`, whose volumes `Settings.gd` sets from the game's settings (`ShipBowels` from *Ambient Sounds*, `Sounds`
  from *Effects volume*). A boost of 0 leaves the player on its own bus. `Code.gd` overrides `_ready` (the game's runs
  first, so `soundBleep` is set) to route the player, and again on every `Settings.settingsChanged`, so a new boost
  applies at once. The ping's code, its pitch and the switch are not touched. "Held back" is the compressor on the
  `Master` bus: the sound already peaks at full scale.
- The bus is added on first use, last in the list (a bus can only send to one before it), and every player on the
  same bus shares it, all with the same boost, since it is game-wide. The game never changes its buses, so the bus
  stays. The player's own bus is its bus without the mod's suffix, so the boost is never added twice. A LIDAR without
  a `Bleep` is left alone.
- **The setting.** It lives in the game's settings, `Settings.cfg`, as one entry under the mod's id from
  `Mod.manifest` (a section of its own in `user://settings.cfg`), with `formatVersion` (`FORMAT_VERSION`),
  `modVersion` and the boost (`KEY`), in dB. `Settings.gd` `loadFromFile` reads only the keys already in `cfg`, and
  `saveToFile` writes every section. `GameSettings.gd` overrides `loadFromFile`: it makes the entry whole
  (`ensureEntry`), so that the game's loop reads it, calls the parent's, then makes it whole again: a boost that isn't
  a number gives the default, the rest is kept in range, and the versions are the mod's. The autoload's `_ready` calls
  `loadFromFile`, then `saveToFile`, so the entry is in the file from the first start. Removing the mod leaves the
  section in the file, where the game ignores it.
- **Cancel.** The screen's *Cancel* (and Esc) calls `loadFromFile` again, then `applySettings`, which emits
  `settingsChanged` only when `cfg` changed since its own last run; a boost moved then put back by Cancel gets no
  signal from it. So `GameSettings.gd` emits `settingsChanged` itself when a load changes the boost.
- **The row.** `SettingsScreen.gd` `_ready` copies (`duplicate()`) the game's *Double-press sensitivity* row from the
  *Settings* tab, its label and its slider, so the row has their look and the slider its script, `menu/Details.gd`,
  the game's generic slider: it writes `Settings.cfg[type][setting]` and calls `applySettings` when moved, and reads
  the value back when shown. Its connections are made in its `_ready`, not stored in the scene, so the copy makes its
  own, and its D-pad repeat works as on the game's sliders. The copies get the mod's text and hint, the mod's range
  and step, `type` (the mod's id) and `setting` (`KEY`), set before they enter the tree, where `Details.gd` reads the
  value; the entry is made whole first, since `Details.gd` reads it without a check. They sit in a two-column grid as
  on the *Settings* tab, in a `MarginContainer` above the DLC's box, at the box's top margin, which sets it off from
  the switches above as the box is set off (a slider sits at the top of its row, as all the game's do). A screen
  without that game row, or that already has the mod's, is left alone. The D-pad reaches it by layout, as the game's
  controls there, which have no focus neighbours set. Other mods may add to this screen: this one adds only its own
  row.
- **The demo.** `PingDemo.gd`, an `AudioStreamPlayer` the row adds to its slider, plays the game's ping: the sound
  and the bus of the `Bleep` in `hud/components/LIDAR.tscn` (the bus most ships' ping uses), read from the scene's
  state without instancing it. It runs while the slider has the focus (`focus_entered`, `focus_exited`; the focus
  goes when the screen closes or switches tabs), from the first ping at once. Each ping has the pitch and volume
  `LIDAR.gd` `_physics_process` gives a contact at that distance, through the mod's bus at the boost the slider holds
  at that moment, and waits for the previous one to end (the stream's length: a demo ping plays at pitch 1 or higher)
  plus the gap. It counts real time (`OS.get_ticks_msec`), so bullet time doesn't slow it, and its pitch isn't scaled
  by the game's speed as `PitchAdjustedAudio.gd` scales the LIDAR's.
- **The texts.** `i18n/en.po` (the game keeps its own in `i18n/` too) holds the slider's label and hint.
  `ModMain.gd` loads it with `load()` and `TranslationServer.add_translation`, as the game loads its own `.po` files.
  English is Godot's fallback language, so every language shows it until it gets its own file. The mod loader's
  `addTranslationsFromCSV` is not used: it reads nothing from a mod's zip, because a file in a zip reports its end
  before the first read, and `get_csv_line` checks for the end first.
- **`Shared.gd`**, static, never instanced, holds what the scripts share: `DEFAULT`, `MIN`, `MAX`, `STEP`, `KEY`,
  `FORMAT_VERSION`, `MANIFEST` and `BUS_SUFFIX`; `boostDb()` (the boost in the autoload's `cfg`), `boostDbIn(cfg)` (in
  any `cfg`; reading never writes), `ensureEntry(cfg)`, `route(player, gain)`, `modId()` and `modVersion()` (read once
  from `Mod.manifest`, kept as metadata of the script).
- Overrides: `_ready` in `Code.gd` and `SettingsScreen.gd` (neither calls the parent's: Godot runs both), and
  `loadFromFile` in `GameSettings.gd` (calls the parent's). Members: `LidarLouderPing` (the preload of `Shared.gd`) in
  each extension and in `PingDemo.gd`; `_routeLouderPing()` in `Code.gd`; `_LOUDER_PING_DEMO`, `_LOUDER_PING_TAB`,
  `_LOUDER_PING_DLC_BOX`, `_LOUDER_PING_TOP_MARGIN_FALLBACK`, `_LOUDER_PING_GAME_GRID`, `_LOUDER_PING_GAME_LABEL`,
  `_LOUDER_PING_GAME_SLIDER`, `_LOUDER_PING_ROW_NAME`, `_LOUDER_PING_TEXT` and `_LOUDER_PING_HINT` in
  `SettingsScreen.gd`.
- Tested only outside the game, in a headless Godot 3.6 with the game's `LIDAR.gd`, `PitchAdjustedAudio.gd`,
  `Settings.gd`, `SettingsLayer.gd`, `SteamingMode.gd`, `Details.gd`, the LIDAR's ping sound and audio buses, and stubs
  of the HUD, the ship and the game's autoloads (the `lidar` suite of the repository's test harness). The real check is
  playing the game.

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
