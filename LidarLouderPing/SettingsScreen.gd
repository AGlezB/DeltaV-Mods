extends "res://menu/SettingsLayer.gd"

# SettingsLayer.gd is the game's Settings screen (menu/SettingsLayer.tscn), on the title screen and in the pause menus.
# Its Accessibility tab lists, one under the other, Colorblind, Music Visual Cues and Reduce Flickering, then the
# Asteroid Opera DLC's settings in a box of their own (hidden without the DLC). The mod adds its slider just above that
# box, so below the game's switches and below any rows other mods add under Reduce Flickering, set off from them by the
# same gap as the box (its top margin). The row is a copy of the game's Double-press sensitivity row on the Settings
# tab, its label and its slider, in a two-column grid as on that tab. The slider's script, menu/Details.gd, is the
# game's generic slider: it writes Settings.cfg[type][setting] and applies the settings when moved, and reads the value
# back when shown. Its connections are made in its _ready, not saved in the scene, so the copy makes its own, and its
# D-pad repeat works as on the game's sliders. The screen applies every change at once, Save keeps it and Cancel puts
# it back, for the mod's slider as for the game's. The D-pad reaches it by layout, as it does the game's controls,
# which have no focus neighbours set. Other mods may add to this screen too: this one adds only its own row.

const LidarLouderPing = preload("res://LidarLouderPing/Shared.gd")
const _LOUDER_PING_DEMO = preload("res://LidarLouderPing/PingDemo.gd")

# The Accessibility tab's list, and the DLC's box in it, which the mod's row goes above, with the box's top margin
# above it. The margin's fallback, for when the box isn't there, is the box's in menu/SettingsLayer.tscn.
const _LOUDER_PING_TAB = "CenterContainer/TabHintContainer/TabsWithGamepadControl/SETTINGS_ACCESSIBILITY/MarginContainer/VBoxContainer"
const _LOUDER_PING_DLC_BOX = "MarginContainer"
const _LOUDER_PING_TOP_MARGIN_FALLBACK = 14

# The game's row the mod's copies, Double-press sensitivity: the Settings tab's grid, its label and its slider.
const _LOUDER_PING_GAME_GRID = "CenterContainer/TabHintContainer/TabsWithGamepadControl/MENU_SETTINGS/MarginContainer/VBoxContainer/GridContainer"
const _LOUDER_PING_GAME_LABEL = "DoubleTapLabel"
const _LOUDER_PING_GAME_SLIDER = "DoubleTap"

# The mod's row: its node name, and its label's text and hint (on the label and the slider, as the game's row has its
# hint), keys of the mod's i18n/en.po.
const _LOUDER_PING_ROW_NAME = "LidarLouderPing"
const _LOUDER_PING_TEXT = "LIDARLOUDERPING_BOOST"
const _LOUDER_PING_HINT = "LIDARLOUDERPING_BOOST_HINT"

# The slider's range, step and setting are set before it enters the tree, where Details.gd's _ready reads its value.
# The entry is already whole (GameSettings.gd), and made whole again here, since Details.gd reads it without a check.
func _ready():
	var tab = get_node_or_null(_LOUDER_PING_TAB)
	var grid = get_node_or_null(_LOUDER_PING_GAME_GRID)
	if tab == null or grid == null or tab.has_node(_LOUDER_PING_ROW_NAME):
		return
	var gameLabel = grid.get_node_or_null(_LOUDER_PING_GAME_LABEL)
	var gameSlider = grid.get_node_or_null(_LOUDER_PING_GAME_SLIDER)
	if not (gameLabel is Label and gameSlider is HSlider and "type" in gameSlider and "setting" in gameSlider):
		return
	LidarLouderPing.ensureEntry(Settings.cfg)
	var box = tab.get_node_or_null(_LOUDER_PING_DLC_BOX)
	var row = MarginContainer.new()
	row.name = _LOUDER_PING_ROW_NAME
	row.add_constant_override("margin_top", box.get_constant("margin_top") if box is MarginContainer else _LOUDER_PING_TOP_MARGIN_FALLBACK)
	var cells = GridContainer.new()
	cells.columns = grid.columns
	cells.size_flags_horizontal = grid.size_flags_horizontal
	var label = gameLabel.duplicate()
	label.text = _LOUDER_PING_TEXT
	label.hint_tooltip = _LOUDER_PING_HINT
	var slider = gameSlider.duplicate()
	slider.hint_tooltip = _LOUDER_PING_HINT
	slider.max_value = LidarLouderPing.MAX
	slider.min_value = LidarLouderPing.MIN
	slider.step = LidarLouderPing.STEP
	slider.type = LidarLouderPing.modId()
	slider.setting = LidarLouderPing.KEY
	slider.add_child(_LOUDER_PING_DEMO.new())
	cells.add_child(label)
	cells.add_child(slider)
	row.add_child(cells)
	tab.add_child(row)
	if box != null:
		tab.move_child(row, box.get_index())
