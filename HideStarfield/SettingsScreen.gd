extends "res://menu/SettingsLayer.gd"

# SettingsLayer.gd is the game's Settings screen (menu/SettingsLayer.tscn), on the title screen and in the pause menus.
# Its Accessibility tab lists, one under the other, Colorblind, Music Visual Cues and Reduce Flickering, then the
# Asteroid Opera DLC's settings (hidden without the DLC). The mod adds its switch under Reduce Flickering, as a copy
# of it: same look, and the same script, menu/SteamingMode.gd, the game's generic switch, which writes
# Settings.cfg[section][setting] and emits settingsChanged when toggled, and reads the value back when shown. Its
# connections are made in its _ready, not saved in the scene, so the copy makes its own. The screen applies every change
# at once, Save keeps it and Cancel puts it back, for the mod's switch as for the game's. The D-pad reaches it by
# layout, as it does the game's switches, which have no focus neighbours set. Other mods may add to this screen too:
# this one adds only its own row.

const HideStarfield = preload("res://HideStarfield/Shared.gd")

# The game's switch the mod's row copies, and goes under.
const _HS_GAME_ROW = "CenterContainer/TabHintContainer/TabsWithGamepadControl/SETTINGS_ACCESSIBILITY/MarginContainer/VBoxContainer/ReduceFlickering"

# The mod's row: its node name and its text, a key of the mod's i18n/en.po.
const _HS_ROW_NAME = "HideStarfield"
const _HS_ROW_TEXT = "HIDESTARFIELD_HIDE_STARFIELD"

func _ready():
	var game = get_node_or_null(_HS_GAME_ROW)
	if game == null or game.get_parent().has_node(_HS_ROW_NAME):
		return
	var row = game.duplicate()
	row.name = _HS_ROW_NAME
	row.text = _HS_ROW_TEXT
	row.section = HideStarfield.modId()
	row.setting = HideStarfield.KEY
	game.get_parent().add_child_below_node(game, row)
