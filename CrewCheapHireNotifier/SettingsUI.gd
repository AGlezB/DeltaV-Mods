extends PanelContainer

# CrewCheapHireNotifier's settings screen: one more of the station's right-hand screens, opened from the menu's Crew
# entry (Code.gd). It copies the Tuning screen's frame and place and is built from the game's own Tuning parts, the
# way enceladus/Tuning.tscn nests them: the header, the window with the selected row's description, then the groups of
# rows. It behaves like the game's screens
# (enceladus/Tuning.gd, enceladus/Crew.gd): the Shower fades it in and out, Esc or the controller's back button closes
# it, and so does focusing another entry of the menu (the screens container's `hidefoka`).

const CrewCheapHireNotifier = preload("res://CrewCheapHireNotifier/Settings.gd")

const GAME_SHOWER = "res://enceladus/Shower.tscn"
const GAME_HEADER = "res://enceladus/HeaderWithMoney.tscn"
const GAME_TUNING_ITEMS = "res://enceladus/Tuning/TuningItems.tscn"

# A Tuning row's value label, its slider and its reset button (enceladus/Tuning/TuningFloatValue.tscn).
const GAME_ROW_VALUE = "HBoxContainer/Value"
const GAME_ROW_SLIDER = "HSlider"
const GAME_ROW_RESET = "HBoxContainer/Reset"

# The opacity of a row while its setting doesn't apply (its `enabledWhen` switch off).
const DIMMED = 0.4

# The live Tuning screen's description window (enceladus/Tuning.tscn), whose frame the description's copies: the
# margins around it (and their theme), its panel, and the margins inside it.
const GAME_WINDOW_MARGIN = "VB/WindowMargin"
const GAME_WINDOW = "VB/WindowMargin/Window"
const GAME_WINDOW_INSIDE = "VB/WindowMargin/Window/VBoxContainer/MarginContainer"

# The script of a crew entry, whose colours for a better, a worse and an equal stat the crew limit rows' value takes
# (_colorCrewLimit).
const GAME_CREW_ENTRY = "res://enceladus/CrewBio.gd"

# Ends a setting's label to make the translation key of its description, as the game's Tuning screen makes them
# (Tuning.gd tuningChanged).
const DESCRIPTION_SUFFIX = "_DESC"

# The lines of text the description's window keeps room for, so the groups below don't move as the description
# changes; a longer one makes it grow.
const DESCRIPTION_LINES = 5

# The title of the group of the settings that are not per job: a translation key of i18n/en.po.
const GROUP_LABEL = "CREWCHEAPHIRENOTIFIER_GROUP"

# A crew limit row's value, a translation key of i18n/en.po: the first %s is how many crew members with the row's job
# you have hired, the second the limit the row sets (_hiredFormat).
const CREW_LIMIT_VALUE = "CREWCHEAPHIRENOTIFIER_CREW_LIMIT_VALUE"

# That limit while the row's job has a mentor slot (the settings model's hasMentorSlot): the %s is the crew limit, and
# the text adds the mentor.
const MENTOR_LIMIT = "CREWCHEAPHIRENOTIFIER_MENTOR_LIMIT"

var lastFocus
var _settings = CrewCheapHireNotifier.shared()
var _scroll = null
var _items = null
var _description = null # the description window's text
var _keys = {} # the setting key of each row of the first group, by the row's label
var _generalRows = {} # each row of the first group, by its setting's key
var _limitRows = {} # each crew limit row, by job
var _colorAtLimit = Color(1, 1, 1) # the crew screens' colour for a better stat, read in setup
var _colorOverLimit = Color(1, 1, 1) # their colour for a worse stat, read in setup
var _colorBelowLimit = Color(1, 1, 1) # their colour for an equal stat, read in setup

# `tuning` is the station's Tuning screen, `title` the translation key of the header. The crew screens' colours come
# from a throwaway instance of their entries' script: it has no _init, and CrewBio.tscn sets neither colour.
func setup(tuning: Control, title: String):
	name = "CrewCheapHireNotifierSettings"
	var crewEntry = load(GAME_CREW_ENTRY).new()
	_colorAtLimit = crewEntry.colorBetter
	_colorOverLimit = crewEntry.colorWorse
	_colorBelowLimit = crewEntry.colorSame
	crewEntry.free()
	theme = tuning.theme
	add_stylebox_override("panel", tuning.get_stylebox("panel"))
	rect_min_size = tuning.rect_min_size
	size_flags_horizontal = tuning.size_flags_horizontal
	size_flags_vertical = tuning.size_flags_vertical
	var shower = load(GAME_SHOWER).instance()
	shower.name = "Shower"
	add_child(shower)
	var vb = VBoxContainer.new()
	vb.name = "VB"
	vb.size_flags_horizontal = SIZE_EXPAND_FILL
	vb.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(vb)
	var header = load(GAME_HEADER).instance()
	header.name = "HeaderWithMoney"
	header.get_node("MarketLabel").text = title
	vb.add_child(header)
	vb.add_child(_descriptionWindow(tuning))
	_scroll = ScrollContainer.new()
	_scroll.name = "ScrollContainer"
	_scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	vb.add_child(_scroll)

# The description's window, nested as Tuning.tscn nests its own (WindowMargin > Window > … > Description, without the
# simulator's parts), with the live Tuning screen's theme, margins and panel; where the game lacks them, it is plain.
func _descriptionWindow(tuning: Control) -> Control:
	var margin = MarginContainer.new()
	margin.name = "WindowMargin"
	margin.size_flags_horizontal = SIZE_EXPAND_FILL
	var window = PanelContainer.new()
	window.name = "Window"
	window.size_flags_horizontal = SIZE_EXPAND_FILL
	margin.add_child(window)
	var inside = MarginContainer.new()
	inside.name = "MarginContainer"
	window.add_child(inside)
	_description = Label.new()
	_description.name = "Description"
	_description.autowrap = true
	_description.size_flags_horizontal = SIZE_EXPAND_FILL
	inside.add_child(_description)
	var gameMargin = tuning.get_node_or_null(GAME_WINDOW_MARGIN)
	if gameMargin is Control:
		margin.theme = gameMargin.theme
	_copyMargins(gameMargin, margin)
	var gameWindow = tuning.get_node_or_null(GAME_WINDOW)
	if gameWindow is Control:
		window.add_stylebox_override("panel", gameWindow.get_stylebox("panel"))
	_copyMargins(tuning.get_node_or_null(GAME_WINDOW_INSIDE), inside)
	return margin

func _copyMargins(from, to: MarginContainer):
	if from is MarginContainer:
		for side in ["left", "top", "right", "bottom"]:
			to.add_constant_override("margin_" + side, from.get_constant("margin_" + side))

func _ready():
	visible = false
	get_parent().connect("hidefoka", self, "hide")

func show():
	if visible or $Shower.is_playing():
		return
	lastFocus = get_focus_owner()
	$Shower.play("show")
	_fill()

func hide():
	if not visible or $Shower.current_animation == "hide":
		return
	$Shower.play("hide")

func _input(event):
	if visible and (Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("pause")):
		get_tree().set_input_as_handled()
		hide()
		if lastFocus:
			lastFocus.grab_focus()

func unfocus():
	if lastFocus and get_focus_owner() == null:
		lastFocus.grab_focus()
		lastFocus = null

# Tuning groups as Tuning.gd fillTuneableSystems builds them, in an Items box as Tuning.tscn has: first one with a row
# per setting that is not per job, titled GROUP_LABEL, then one for each per-job setting, titled by its label, with a
# row per job named by the job's key, in alphabetical order of the jobs' names. The game's Labels translate every
# title and row name. A crew limit row shows how many of its job you have hired before its value (_hiredFormat), in a
# colour by how the two compare (_colorCrewLimit): the rows' first tuningChanged, from their _ready, comes before the
# group's connection, so the value is coloured here first. A row whose setting doesn't apply is dimmed and disabled
# (_enableRows). The description is empty until the first row takes the focus.
func _fill():
	_description.text = ""
	_keepDescriptionHeight()
	if _items != null:
		_scroll.remove_child(_items)
		_items.queue_free()
	_items = VBoxContainer.new()
	_items.name = "Items"
	_items.size_flags_horizontal = SIZE_EXPAND_FILL
	_scroll.add_child(_items)
	_keys = {}
	_generalRows = {}
	_limitRows = {}
	var general = {}
	for key in CrewCheapHireNotifier.SETTINGS:
		if not _settings.isPerJob(key):
			var label = CrewCheapHireNotifier.SETTINGS[key].label
			general[label] = _row(key, _settings.getValue(key))
			_keys[label] = key
	if not general.empty():
		var group = _addGroup(GROUP_LABEL, null, general)
		for row in group.get_children():
			if "tuningItem" in row and _keys.has(row.tuningItem):
				_generalRows[_keys[row.tuningItem]] = row
	for key in CrewCheapHireNotifier.SETTINGS:
		if _settings.isPerJob(key):
			var rows = {}
			for job in _jobsByName():
				rows[job] = _row(key, _settings.getValue(key, job))
				if key == "crewLimit":
					rows[job].format = _hiredFormat(job)
			var group = _addGroup(CrewCheapHireNotifier.SETTINGS[key].label, key, rows)
			if key == "crewLimit":
				for row in group.get_children():
					if "tuningItem" in row:
						_limitRows[row.tuningItem] = row
						_colorCrewLimit(row.tuningItem)
	_enableRows()
	if _items.get_child_count() > 0:
		Tool.deferCallWhenIdle(_items.get_child(0), "focus")

# A row of the first group whose setting names a switch in `enabledWhen` is dimmed and disabled while that switch is
# off: its slider doesn't move and its reset button does nothing. It still takes the focus, so the window shows its
# description, which tells what it needs.
func _enableRows():
	for key in _generalRows:
		var toggle = CrewCheapHireNotifier.SETTINGS[key].get("enabledWhen", "")
		if toggle == "":
			continue
		var enabled = bool(_settings.getValue(toggle))
		var row = _generalRows[key]
		row.modulate.a = 1.0 if enabled else DIMMED
		var slider = row.get_node_or_null(GAME_ROW_SLIDER)
		if slider is Slider:
			slider.editable = enabled
		var reset = row.get_node_or_null(GAME_ROW_RESET)
		if reset is BaseButton:
			reset.disabled = not enabled

# Room for DESCRIPTION_LINES lines in the description, as Godot sizes an autowrapping Label: its font's height per line
# and its line spacing between lines. Run in the tree, where the theme gives both.
func _keepDescriptionHeight():
	var lineHeight = _description.get_font("font").get_height()
	var spacing = _description.get_constant("line_spacing")
	_description.rect_min_size.y = DESCRIPTION_LINES * lineHeight + (DESCRIPTION_LINES - 1) * spacing

# The jobs in alphabetical order of their names in the game's language, as the player reads them, whatever the case.
# The screen is filled each time it opens, so the order follows a language change.
func _jobsByName() -> Array:
	var list = _settings.jobs()
	list.sort_custom(self, "_isJobNameBefore")
	return list

func _isJobNameBefore(a, b) -> bool:
	return tr(a).nocasecmp_to(tr(b)) < 0

# `key` comes back as the first argument of tuningChanged: a per-job setting's key, or null for the first group.
func _addGroup(title, key, rows):
	var group = load(GAME_TUNING_ITEMS).instance()
	group.system = title
	group.key = key
	group.tuning = rows
	_items.add_child(group)
	group.connect("tuningChanged", self, "_onTuningChanged")
	return group

# One row of a setting, starting from `value`, in the units shown: a slider, or the game's Tuning switch for a switch
# (TuningItems.gd addTuneables builds either by `type`).
func _row(key, value):
	var setting = CrewCheapHireNotifier.SETTINGS[key]
	var row = {
		"type": setting.type,
		"default": _settings.toShown(key, setting.default),
		"current": _settings.toShown(key, value),
		"testProtocol": "",
	}
	if setting.type == "float":
		for field in ["min", "max", "step"]:
			row[field] = _settings.toShown(key, setting[field])
		row["unit"] = setting.unit
	return row

# The format of a crew limit row's value. The game's row shows its value as `format % value` where its description has
# a format, on every move of its slider too (TuningFloatValue.gd changed), so the format holds the number hired and a
# %d for the row's value: CREW_LIMIT_VALUE with the number in its first %s and "%d" in its second, or MENTOR_LIMIT
# around the "%d" while the job has a mentor slot. The number is taken as the screen opens, and the crew changes only
# on screens that close this one (a menu entry's focus, hidefoka); the mentor slot follows the settings
# (_refreshCrewLimit).
func _hiredFormat(job) -> String:
	var limit = tr(MENTOR_LIMIT) % "%d" if _settings.hasMentorSlot(job) else "%d"
	return tr(CREW_LIMIT_VALUE) % [_settings.crewCount(job), limit]

# A crew limit row's format and value, again, and its colour: after a change of its crew limit, which at 0 takes the
# mentor slot away, and after a change of the mentor hiring switch. The row's slider wrote its value with the old
# format already, if it moved.
func _refreshCrewLimit(job):
	var row = _limitRows.get(job)
	if row == null:
		return
	row.tune["format"] = _hiredFormat(job)
	row.get_node(GAME_ROW_VALUE).text = row.tune["format"] % row.tune.current
	_colorCrewLimit(job)

# A crew limit row's value in the crew screens' colours, set through `modulate` as CrewBio.gd compareStats colours a
# stat: their worse-stat colour with more of the job hired than its limit (jobLimit: with the mentor's place, while the
# job has one), their better-stat colour with as many, and their equal-stat colour with fewer.
func _colorCrewLimit(job):
	var row = _limitRows.get(job)
	if row == null:
		return
	var label = row.get_node(GAME_ROW_VALUE)
	var hired = _settings.crewCount(job)
	var limit = _settings.jobLimit(job)
	if hired > limit:
		label.modulate = _colorOverLimit
	elif hired == limit:
		label.modulate = _colorAtLimit
	else:
		label.modulate = _colorBelowLimit

# A row emits this when it gets the focus too (TuningFloatValue.gd _focus, TuningBoolValue.gd _focus), with its value
# unchanged, and then setValue stores nothing. A switch then sends the `current` of its row's dictionary, which it
# never updates itself (a slider keeps its own, TuningFloatValue.gd changed): setting it here keeps a switch from going
# back when it gets the focus again. In a per-job setting's group, the row is the job; a crew limit row's format and
# colour follow its value, on every move of its slider and its reset too, and every crew limit row's follow the mentor
# hiring switch and the minimum mentor lead, which decide whether a job has a mentor slot. The rows that need a switch
# follow it (_enableRows). The window shows the row's setting's description, which the Label translates, as Tuning.gd
# tuningChanged does, so it follows the selection.
func _onTuningChanged(group, item, to, _protocol):
	var key = group if CrewCheapHireNotifier.SETTINGS.has(group) else _keys[item]
	if CrewCheapHireNotifier.SETTINGS.has(group):
		_settings.setValue(group, _settings.fromShown(group, to), item)
		if group == "crewLimit":
			_refreshCrewLimit(item)
	else:
		if _generalRows.has(key):
			_generalRows[key].tune.current = to
		_settings.setValue(key, _settings.fromShown(key, to))
		if key == "mentorHiring" or key == "minMentorLead":
			for job in _limitRows:
				_refreshCrewLimit(job)
		_enableRows()
	_description.text = CrewCheapHireNotifier.SETTINGS[key].label + DESCRIPTION_SUFFIX
