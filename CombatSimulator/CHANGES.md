# CombatSimulator - Changes

## 1.3.2
- The ship list names the ship of Shipyard model `HYBRID`, which has no name in the game, *HYBRID*
  (`COMBATSIMULATOR_MODEL_HYBRID`), in capitals, the same as *ATLAS*, instead of *Hybrid*.
- README: the ship is HYBRID there too.

## 1.3.1
- README: its links to the repository's docs point to `_docs\`, where the docs moved.

## 1.3.0
- Esc during a fight, or Start on a gamepad, opens the station's pause menu over the fight, paused, as the dive's pause
  menu opens over a dive, instead of asking whether to end it: *Resume simulation*; the game's *Settings*, so its
  settings can be changed without ending the fight; and *End simulation*, which ends the fight at once. While a fight
  lasts, the menu has no background, so the fight shows behind it, and no save or exit buttons, since a save would keep
  what the fight changed. The window losing the focus, a gamepad's disconnection and the Steam overlay open it too.
- `PauseMenu.gd` dresses the station's pause menu for a fight: new `_CS_BACKGROUND`, `_CS_LIST`, `_CS_RESUME`,
  `_CS_SETTINGS`, `_CS_SOUNDS`, `_CS_END`, `_CS_RESUME_TEXT`, `_CS_END_TEXT`, `_csDressed`, `_csHidden`,
  `_csResumeText`, `_csArena()`, `_csDress()`, `_csHide()`, `_csEndButton()` and `_csOnEndPressed()`.
- `CombatLayer.gd`: the end confirmation is gone (`_confirm`, `_buildConfirmation()`, `_onConfirmed()`,
  `_onConfirmHidden()`, `_pause()`, `MUSIC_BUS`); `confirmEnd()` is now `pause()` and `_endAsked` is now `_pauseAsked`;
  new `STATION_PAUSE_MENU`, `canPause()` and `_pauseMenu()`; `setup(station, simulation)` no longer takes a theme, and
  `SettingsUI.gd`'s `pageTheme` is no longer a member.
- `i18n/en.po`: `COMBATSIMULATOR_END_QUESTION`, `COMBATSIMULATOR_END_YES` and `COMBATSIMULATOR_END_NO` replaced by
  `COMBATSIMULATOR_PAUSE_RESUME` and `COMBATSIMULATOR_PAUSE_END`.
- README: pausing and ending a fight, the pause menu, the arena's input.

## 1.2.4
- README: the sections of the repository's docs it points to are links instead of italics, which in those docs now mark
  only text the game shows.

## 1.2.3
- The code has a blank line above every comment on a declaration, so that none reads as part of the line before it;
  no behaviour changed.

## 1.2.2
- The README and the code's comments no longer name other mods: where the mod meets another one, they say what it
  does there in general terms.
- The README explains itself why the autoloads are read with `get()` and `set()`.

## 1.2.1
- Licensed under the MIT License instead of the GNU GPLv3: the LICENSE in the zip and the README's *About* and
  *Disclaimer* say so.

## 1.2.0
- The dialog's first row under *Enemies*, how many enemies come, shows the name of the ship picked on the *Ship* tab
  instead of "Number", as the ship list names it, and follows another ship picked at once. `Settings.gd`: new field
  `namedBy` in `SETTINGS`, the `"choice"` setting whose model names a row (`number`'s is `"ship"`); `SettingsUI.gd`: new
  `GAME_ROW_NAME`, `_namedRows` and `_nameRows()`, run when the dialog is filled and on `settingsChanged`. The row's key
  is still its label, `COMBATSIMULATOR_NUMBER`, which also keys its description.
- README: the dialog's first row, and `namedBy`.

## 1.1.1
- Fix: Start no longer stalls the game for a moment. The field fills over several frames, from the one after Start,
  with the arena hidden until it is full; Esc meanwhile asks to end the run once the arena shows. `CombatLayer.gd`: new
  `PREFILL_FRAME_MS`, `_filling` and `_endAsked`.
- With a gamepad, the Shift badge's tooltip shows while the simulator's button is highlighted: a gamepad shows no hover
  (`attachTooltip()` with the button as its `focusOwner`).
- Comments in `Code.gd` name `Badge.gd`'s `PAD_*` constants instead of the buttons they hold.
- This file: 1.1.0's entry on `DESCRIPTION_SUFFIX` corrected (`Settings.gd` already had it; only the copies in
  `SettingsUI.gd` and `ShipList.gd` went), and `SettingsUI.gd`'s new members added to it.
- README: Start and Cancel register with the mod's own tooltip node, on the dialog's layer, not the station's; the
  Shift badge on the simulator's button reminds of the shortcuts without naming them; the field filled over several
  frames; the badge's tooltip with a gamepad.

## 1.1.0
- With a gamepad, the dialog opens with the twin of Shift+Click, `PAD_BUTTON` pressed on the highlighted simulator's
  button while `PAD_MODIFIER` is held (`Badge.gd` `isPadShortcut`), and with the twin of Shift plus the simulator's
  key, its gamepad button (Back) while `PAD_MODIFIER` is held (`_csIsShortcut()`).
- Each simulator's button gets a Shift badge inside it, on the left, mirroring the button's key glyph on the right. It
  reads the Shift key's name, or `PAD_TEXT` while the game is played with a gamepad (the game's Controls setting, or
  with Auto the device last used). The tooltip moved from the button to the badge, shown sooner when the mouse is on
  it, with a shorter text (`COMBATSIMULATOR_TOOLTIP`) and one of its own with a gamepad (`COMBATSIMULATOR_TOOLTIP_PAD`).
  It names only the Shift key, so it no longer changes with a rebound key.
- The dialog with a gamepad: LB and RB switch only its own tabs while it is open, and no longer reach the screen behind
  it at its first or last tab; the right stick scrolls the description window of the tab shown
  (`DESCRIPTION_SCROLL_UP`, `DESCRIPTION_SCROLL_DOWN`, `DESCRIPTION_SCROLL_SPEED`, as the game's `ScrollWithAnalog.gd`
  scrolls its lists); Start and Cancel play the game's focus and hover sounds (`attachTooltips()`).
- The end confirmation opens with No focused, as the game's own confirmations do, so confirming at once goes back to
  the fight instead of ending it.
- A Start that can't run (no ship to fly, or no ring map) gives the focus back to the simulator's button, instead of
  leaving nothing focused.
- The dialog draws on the layer of the CanvasLayer holding the Tuning screen; `LAYER` is now `LAYER_FALLBACK`, used
  only without that screen.
- The autoload's overrides check `_csArena` with `is_instance_valid`, so an arena gone without clearing it no longer
  keeps dropping experience, story flags, encounters, highlights and new ships for the rest of the session.
- New file `Badge.gd`, the Shift badge, kept identical in the other mods that have one. In `Code.gd`: new
  `_CS_TOOLTIP_PAD`, `_CS_KEY_HINT`, `_CS_BADGE_SCRIPT`, `_CS_SHIFT_BADGE`, `_csMakeShiftBadge()` and
  `_csIsShortcut()`; `_notification`, `_csUpdateTooltip()` and `_csActionKey()` removed, since the badge follows the
  control scheme and the language by itself.
- `GAME_TUNING_ITEMS` (from `SettingsUI.gd` and `ShipList.gd`) moved to `Settings.gd`, and both use `Settings.gd`'s
  `DESCRIPTION_SUFFIX` instead of copies of their own. `SettingsUI.gd`'s `pageTheme` is a member, which the end
  confirmation takes; new `_startCancel`, `_descriptionScroll` and `_process`. `CombatLayer.gd`'s
  `setup(station, simulation, confirmTheme)` takes the simulator's layer and that theme; its `GAME_THEME`,
  `STATION_SIMULATION`, `STATION_SIMULATION_UPSCALE` and `STATION_TUNING` removed, `SIMULATION_UPSCALE` added,
  `_upscale` and `_picture` no longer members.
- The README describes the gamepad controls, the Shift badge and `Badge.gd`, and the dialog's scrolling.

## 1.0.2
- Fixes a crash the game could have the first time the dialog's ship list drew its pictures in a game session: each
  picture's viewport is now freed with its ship still in it (`_drawPicture()`), which avoids a Godot 3 bug.

## 1.0.1
- The README's *Disclaimer* no longer names the author.
- Adds this CHANGES.md.
