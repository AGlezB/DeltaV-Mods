extends Tabs

# GeologyByMass's OMS tab: the switch at the top, then one row per mineral of the Geologist tab's columns but Water: its
# switch, its name, its least mass slider, what that mass is worth at the day's price and a tag (MANUAL_OFF); under them,
# a line on the geologist aboard, whose estimates the masses are judged on; at the bottom, the switch that puts every
# mineral's switch back to its default when a dive starts, the switch that switches a mineral off when its storage is
# full with, on its right, the one that counts the hold's chunks with it, the free storage that switches it back on, the
# Iron rule with, on its right, the iron it keeps, the switch that skips the full cargo alarm for the minerals switched
# off, Refueling mode, its target remass with, on its right, the switch that raises it to the Transit reserve, Bypass
# mode, and the error line for what stops Refueling mode, shown only while it applies, last, so nothing above it
# moves. While the switch that switches a mineral off when its storage is full is on, a mineral switched off by hand,
# which it never switches back on, says so in its tag. What each part does is explained by the mod's page in the users'
# wiki, not here. Built from the Geologist tab's own parts (hud/SystemMineralList.gd): its on/off switches, its mineral
# names, coloured the same way, and its Minimum value slider, which keeps the game's focus and controller handling
# (press the value to edit it, left and right to change it, accept or cancel to leave). A `Tabs` node, as every page of
# the OMS is (hud/OMS.tscn), whose parts scroll when the OMS is shorter than they are, in a small window. While it
# shows, it follows the switches the mod changes by itself.
#
# With a gamepad: the D-pad goes down from the switch at the top into the rows, up and down a column (the switches, or
# the sliders' values), left and right between a row's switch and its slider's value, then down from either column
# through the switches and sliders at the bottom to Bypass mode, right and left within the rows at the bottom that have
# two controls, and stays in the tab (_linkFocus); the tab scrolls to the control it lands on, and with the right
# stick. Each slider has the game's tooltip node (menu/sfx/PlaySoundsOnTheseButtons.tscn), which shows a control's
# tooltip when it gets the focus, as on hover, for its bar and its value: a mineral's description goes on both. Each
# mineral switch gets one of its own.

const GeologyByMass = preload("res://GeologyByMass/Settings.gd")

const GAME_TOGGLE = "res://hud/components/MineralSystemToggle.tscn"
const GAME_MINERAL_LABEL = "res://hud/components/MineralLabel.tscn"
const GAME_SLIDER = "res://hud/components/PriceLabel.tscn"

# The game's tooltip node (as hud/components/PriceLabel.tscn holds one): a child of a button shows the button's
# tooltip on hover and when it gets the focus.
const GAME_TOOLTIP = "res://menu/sfx/PlaySoundsOnTheseButtons.tscn"

# The game's scroll container that also scrolls with the right stick (ui_scroll_up2 / ui_scroll_down2), as the OMS's
# Pilot tab has it (hud/OMS.tscn).
const GAME_SCROLL = "res://enceladus/ScrollWithAnalog.gd"

# The slider's value, the button the D-pad lands on, which A turns into the bar (hud/components/PriceLabel.tscn, as
# hud/SystemMineralList.gd getChildOrLabel picks it).
const GAME_SLIDER_VALUE = "Box/MarginContainer/Label"

# The slider's bar, which A turns the value into (hud/components/PriceLabel.tscn).
const GAME_SLIDER_BAR = "Box/HSlider"

# The occupation whose crew estimate the masses (CurrentGame.occupations, as getCrewNumberWithRole counts it).
const GAME_GEOLOGIST = "CREW_OCCUPATION_GEOLOGIST"

# The geologist's Price prediction accuracy: its key in getCrewStats, and the game's text for its name, as Your Crew
# shows it (enceladus/Crew.tscn GeologistPredictionLabel).
const GAME_PREDICTION = "CREW_STATS_GEOLOGIST_PREDICTION"
const NO_GEOLOGIST = "GEOLOGYBYMASS_NO_GEOLOGIST"

# The tag after the worth of a mineral switched off by hand, while the switch that switches a mineral off when its
# storage fills is on (Settings.gd AUTO_DISABLE): that switch never switches it back on, unlike those it switched off.
const MANUAL_OFF = "GEOLOGYBYMASS_MANUAL_OFF"

# The game's name for the remass the trip back burns on the main drives, as the HUD shows it (hud/trtl/ShipParams.tscn,
# sensor return.fuel): the label of the switch for it (Settings.gd REFUEL_TRANSIT) holds it.
const GAME_TRANSIT_RESERVE = "HUD_RETURN_FUEL"

# What doesn't apply now: dimmed, still adjustable, unless disabled too. As the Geologist tab dims a switch the HUD
# can't use (hud/SystemMineralList.gd modulateDisabled).
const DIMMED = Color(1, 1, 1, 0.25)
const MARGIN = 16

# The gap between the tab's parts (the switch at the top, the rows, the line on the geologist and each part at the
# bottom), in px: less than the OMS theme gives (hud/TNTRL-theme-inventory.tres VBoxContainer separation), so that they
# fit the OMS's height in more windows. The game draws its UI in screen pixels (project.godot sets no stretch mode), so
# the OMS is shorter in a smaller window, where the tab scrolls.
const SECTION_SPACING = 12

# The width of each slider's bar, in px: wider than the game's Minimum value bar (hud/components/PriceLabel.tscn), so
# each step is easier to hit.
const SLIDER_WIDTH = 200

# The gap between a switch and its label, and between the target's name and its slider, in px.
const TOGGLE_SPACING = 12

# The gap before the tag after a mineral's worth (MANUAL_OFF), in px, so that the tag doesn't read as part of the price.
const TAG_SPACING = 24

# The gap before the second switch of a row (the one that counts the hold's chunks, and the one for the Transit
# reserve), in px, so that it doesn't read as part of what comes before it.
const SWITCH_PAIR_SPACING = 24

# What each slider shows (its value, with the unit after it), what a mineral's least mass is worth (as the info box shows
# a value, hud/MineralMark.gd priceFormat), the geologist's Price prediction accuracy (as Your Crew shows it,
# enceladus/Crew.tscn GeologistPredictionValue), and the line with its name, then its value (the game has no text for
# it: Your Crew puts them in two Labels).
const SLIDER_FORMAT = "%s "
const VALUE_FORMAT = "%s E$"
const PREDICTION_FORMAT = "%.0f%%"
const STAT_FORMAT = "%s: %s"

var _settings
var _toggle
var _grid
var _switches = {} # by mineral
var _sliders = {} # by mineral
var _values = {} # by mineral
var _tags = {} # by mineral
var _geologist
var _resetAtDive
var _resetAtDiveRow
var _autoDisable
var _autoDisableRow
var _countHold
var _countHoldRow
var _reenableFreeRow
var _reenableFree
var _ironRule
var _ironRuleRow
var _ironTarget
var _skipAlarm
var _skipAlarmRow
var _refueling
var _refuelingRow
var _refuelTargetRow
var _refuelTarget
var _refuelTransit
var _refuelTransitRow
var _bypass
var _bypassRow
var _refuelingError

# Builds the tab for `settings` (Settings.gd, one ship's); the values are filled in once it is in the tree.
func setup(settings):
	_settings = settings

	# Scrolling where the tab is taller than the OMS, as the OMS's Mechanic tab does (hud/OMS.tscn): to the control that
	# gets the focus, and never sideways.
	var scroll = load(GAME_SCROLL).new()
	scroll.anchor_right = 1.0
	scroll.anchor_bottom = 1.0
	scroll.follow_focus = true
	scroll.scroll_horizontal_enabled = false
	add_child(scroll)
	var margin = MarginContainer.new()
	margin.size_flags_horizontal = SIZE_EXPAND_FILL
	for side in ["left", "top", "right", "bottom"]:
		margin.add_constant_override("margin_" + side, MARGIN)
	scroll.add_child(margin)
	var box = VBoxContainer.new()
	box.add_constant_override("separation", SECTION_SPACING)
	margin.add_child(box)

	var header = _switch(box, GeologyByMass.ENABLED.label, settings.isEnabled(), "_onEnabledToggled")
	_toggle = header[1]

	_grid = GridContainer.new()
	_grid.columns = 5
	box.add_child(_grid)
	var mass = GeologyByMass.MIN_MASS
	for mineral in settings.minerals():
		var mineralSwitch = load(GAME_TOGGLE).instance()
		mineralSwitch.pressed = settings.isMineralOn(mineral)
		mineralSwitch.hint_tooltip = GeologyByMass.MINERAL_SWITCH.label
		mineralSwitch.add_child(load(GAME_TOOLTIP).instance())
		mineralSwitch.connect("toggled", self, "_onMineralToggled", [mineral])
		_grid.add_child(mineralSwitch)
		_switches[mineral] = mineralSwitch
		var label = load(GAME_MINERAL_LABEL).instance()
		label.mineral = mineral
		label.focus_mode = FOCUS_NONE
		if mineral in CurrentGame.specificMineralColors:
			label.modulate = CurrentGame.specificMineralColors[mineral]
		_grid.add_child(label)
		var slider = _slider(mass, mass.label)
		slider.connect("valueChanged", self, "_onMinMassChanged", [mineral])
		_grid.add_child(slider)
		_sliders[mineral] = slider
		var value = Label.new()
		value.valign = Label.VALIGN_CENTER
		_grid.add_child(value)
		_values[mineral] = value
		var gap = MarginContainer.new()
		gap.add_constant_override("margin_left", TAG_SPACING)
		_grid.add_child(gap)
		var tag = Label.new()
		tag.valign = Label.VALIGN_CENTER
		gap.add_child(tag)
		_tags[mineral] = tag

	_geologist = Label.new()
	_geologist.autowrap = true
	box.add_child(_geologist)

	var resetAtDive = _switch(box, GeologyByMass.RESET_AT_DIVE.label, settings.isResetAtDive(), "_onResetAtDiveToggled")
	_resetAtDiveRow = resetAtDive[0]
	_resetAtDive = resetAtDive[1]
	var autoDisable = _switch(box, GeologyByMass.AUTO_DISABLE.label, settings.isAutoDisable(), "_onAutoDisableToggled")
	_autoDisableRow = autoDisable[0]
	_autoDisable = autoDisable[1]
	var pairGap = MarginContainer.new()
	pairGap.add_constant_override("margin_left", SWITCH_PAIR_SPACING)
	_autoDisableRow.add_child(pairGap)
	var countHold = _switch(pairGap, GeologyByMass.COUNT_HOLD.label, settings.isCountHold(), "_onCountHoldToggled")
	_countHoldRow = countHold[0]
	_countHold = countHold[1]
	var reenableFree = _sliderRow(box, GeologyByMass.REENABLE_FREE, "_onReenableFreeChanged")
	_reenableFreeRow = reenableFree[0]
	_reenableFree = reenableFree[1]
	var ironRule = _switch(box, GeologyByMass.IRON_RULE.label, settings.isIronRule(), "_onIronRuleToggled")
	_ironRuleRow = ironRule[0]
	_ironRule = ironRule[1]
	_ironTarget = _slider(GeologyByMass.IRON_TARGET, "")
	_ironTarget.connect("valueChanged", self, "_onIronTargetChanged")
	_ironRuleRow.add_child(_ironTarget)
	var skipAlarm = _switch(box, GeologyByMass.SKIP_FULL_ALARM.label, settings.isSkipFullAlarm(), "_onSkipAlarmToggled")
	_skipAlarmRow = skipAlarm[0]
	_skipAlarm = skipAlarm[1]

	var refueling = _switch(box, GeologyByMass.REFUELING.label, settings.isRefuelingMode(), "_onRefuelingToggled")
	_refuelingRow = refueling[0]
	_refueling = refueling[1]

	var target = _sliderRow(box, GeologyByMass.REFUEL_TARGET, "_onRefuelTargetChanged")
	_refuelTargetRow = target[0]
	_refuelTarget = target[1]
	var transitGap = MarginContainer.new()
	transitGap.add_constant_override("margin_left", SWITCH_PAIR_SPACING)
	_refuelTargetRow.add_child(transitGap)
	var transitLabel = tr(GeologyByMass.REFUEL_TRANSIT.label) % tr(GAME_TRANSIT_RESERVE)
	var transit = _switch(transitGap, transitLabel, settings.isRefuelTransit(), "_onRefuelTransitToggled")
	_refuelTransitRow = transit[0]
	_refuelTransit = transit[1]

	var bypass = _switch(box, GeologyByMass.BYPASS.label, settings.isBypassMode(), "_onBypassToggled")
	_bypassRow = bypass[0]
	_bypass = bypass[1]

	_refuelingError = Label.new()
	_refuelingError.autowrap = true
	_refuelingError.visible = false
	box.add_child(_refuelingError)

	_showValues()
	_linkFocus()
	_dim()
	connect("visibility_changed", self, "_refresh")

# A switch with its label beside it, added to `parent`, its `toggled` reaching `method`: [the row, the switch].
func _switch(parent, label, pressed, method) -> Array:
	var row = HBoxContainer.new()
	row.add_constant_override("separation", TOGGLE_SPACING)
	parent.add_child(row)
	var toggle = load(GAME_TOGGLE).instance()
	toggle.pressed = pressed
	toggle.connect("toggled", self, method)
	row.add_child(toggle)
	var text = Label.new()
	text.text = label
	text.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(text)
	return [row, toggle]

# A slider for the setting described by `desc` (Settings.gd), after its label, added to `parent`, its `valueChanged`
# reaching `method`: [the row, the slider].
func _sliderRow(parent, desc, method) -> Array:
	var row = HBoxContainer.new()
	row.add_constant_override("separation", TOGGLE_SPACING)
	parent.add_child(row)
	var text = Label.new()
	text.text = desc.label
	text.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(text)
	var slider = _slider(desc, "")
	slider.connect("valueChanged", self, method)
	row.add_child(slider)
	return [row, slider]

# The D-pad's way through the tab, set as the Geologist tab sets its own (hud/SystemMineralList.gd adjustFocus): down
# from the switch at the top to the first mineral's switch; up and down a column, the switches or the sliders' values,
# in the rows' order, the first row's leading back up to the switch at the top; left and right between a row's switch
# and its slider's value; down from the last row, either column, through the switch for the start of a dive, the one
# that switches a mineral off when its storage is full, its free storage's value, the Iron rule, the alarm's switch,
# Refueling mode and the target's value to Bypass mode; right from the switch for a full storage to the one for the
# hold, from the Iron rule to the iron's value, and from the target's value to the switch for the Transit reserve, each
# going up and down as the control on its left does, and back left to it. At the ends and the outer sides it stays
# where it is, so it never leaves the tab for the rest of the OMS; left and right are the value's once A has turned it
# into the bar.
func _linkFocus():
	var switches = []
	var values = []
	for mineral in _settings.minerals():
		switches.append(_switches[mineral])
		values.append(_sliders[mineral].get_node(GAME_SLIDER_VALUE))
	var reenableFree = _reenableFree.get_node(GAME_SLIDER_VALUE)
	var ironTarget = _ironTarget.get_node(GAME_SLIDER_VALUE)
	var target = _refuelTarget.get_node(GAME_SLIDER_VALUE)
	_link(_toggle, _toggle, switches[0], _toggle, _toggle)
	for i in switches.size():
		var last = i == switches.size() - 1
		_link(switches[i], _toggle if i == 0 else switches[i - 1], _resetAtDive if last else switches[i + 1],
				switches[i], values[i])
		_link(values[i], _toggle if i == 0 else values[i - 1], _resetAtDive if last else values[i + 1],
				switches[i], values[i])
	_link(_resetAtDive, switches[switches.size() - 1], _autoDisable, _resetAtDive, _resetAtDive)
	_link(_autoDisable, _resetAtDive, reenableFree, _autoDisable, _countHold)
	_link(_countHold, _resetAtDive, reenableFree, _autoDisable, _countHold)
	_link(reenableFree, _autoDisable, _ironRule, reenableFree, reenableFree)
	_link(_ironRule, reenableFree, _skipAlarm, _ironRule, ironTarget)
	_link(ironTarget, reenableFree, _skipAlarm, _ironRule, ironTarget)
	_link(_skipAlarm, _ironRule, _refueling, _skipAlarm, _skipAlarm)
	_link(_refueling, _skipAlarm, target, _refueling, _refueling)
	_link(target, _refueling, _bypass, target, _refuelTransit)
	_link(_refuelTransit, _refueling, _bypass, target, _refuelTransit)
	_link(_bypass, target, _bypass, _bypass, _bypass)

func _link(node, top, bottom, left, right):
	node.focus_neighbour_top = node.get_path_to(top)
	node.focus_neighbour_bottom = node.get_path_to(bottom)
	node.focus_neighbour_left = node.get_path_to(left)
	node.focus_neighbour_right = node.get_path_to(right)

func _ready():
	_refresh()

# A Minimum value control for a setting described by `desc` (Settings.gd), showing its value with the unit after it.
# The control formats its value with `%` (PriceLabel.gd), so a `%` in the unit is written twice.
func _slider(desc, tooltip):
	var slider = load(GAME_SLIDER).instance()
	slider.format = SLIDER_FORMAT + desc.unit.replace("%", "%%")
	var bar = slider.get_node(GAME_SLIDER_BAR)
	bar.min_value = desc.min
	bar.max_value = desc.max
	bar.step = desc.step
	bar.rect_min_size.x = SLIDER_WIDTH
	bar.hint_tooltip = tooltip
	slider.get_node(GAME_SLIDER_VALUE).hint_tooltip = tooltip
	return slider

# The stored values, set only where they differ, so neither a signal nor a write follows. PriceLabel.gd writes its
# value's text from its _ready on, so this waits for the tree. The values, the line on the geologist and what the MPU
# allows follow the day's price, the crew aboard and the ship each time the tab shows.
func _refresh():
	if _settings == null or not is_inside_tree():
		return
	_press(_toggle, _settings.isEnabled())
	_press(_resetAtDive, _settings.isResetAtDive())
	_press(_autoDisable, _settings.isAutoDisable())
	_press(_countHold, _settings.isCountHold())
	_press(_ironRule, _settings.isIronRule())
	_press(_skipAlarm, _settings.isSkipFullAlarm())
	_press(_refueling, _settings.isRefuelingMode())
	_press(_refuelTransit, _settings.isRefuelTransit())
	_press(_bypass, _settings.isBypassMode())
	_followSwitches()
	for mineral in _sliders:
		_move(_sliders[mineral], _settings.getMinMass(mineral))
	_move(_reenableFree, _settings.getReenableFree())
	_showReenableFree()
	# The iron's bar reaches no further than the ship's iron storage allows, set before the value, which the bar clamps.
	# The iron it shows, the stored value capped there, can be less than the stored value: the slider's own signal is
	# blocked meanwhile, so that showing it doesn't store it (PriceLabel.gd still writes its text).
	_ironTarget.set_block_signals(true)
	_ironTarget.get_node(GAME_SLIDER_BAR).max_value = _settings.ironTargetMax()
	_move(_ironTarget, _settings.ironTargetKg())
	_ironTarget.set_block_signals(false)
	_move(_refuelTarget, _settings.getRefuelTarget())
	_showValues()
	_geologist.text = _geologistLine()
	_dim()
	set_process(is_visible_in_tree())

func _process(_delta):
	_followSwitches()

# Each mineral's switch as stored, and the tag after the worth of those switched off by hand while the mod switches
# minerals off when their storage fills (MANUAL_OFF): each time the tab shows, and every frame while it shows, since the
# mod switches minerals off and back on by itself (Code.gd).
func _followSwitches():
	var states = _settings.switchStates()
	for mineral in _switches:
		var on = mineral in states.on
		_press(_switches[mineral], on)
		var manual = states.autoDisable and not on and not mineral in states.autoOff
		_tags[mineral].text = MANUAL_OFF if manual else ""

# The free storage's value, in kg: 10 to the power its slider holds (Settings.gd REENABLE_FREE). The slider's control
# writes the exponent itself (hud/components/PriceLabel.gd), after it reports a change, so a change writes the kg once
# it has (_onReenableFreeChanged).
func _showReenableFree():
	var kg = CurrentGame.formatThousands(_settings.reenableFreeKg())
	_reenableFree.get_node(GAME_SLIDER_VALUE).text = _reenableFree.format % kg

func _press(toggle, how):
	if toggle.pressed != how:
		toggle.pressed = how

func _move(slider, value):
	if slider.value != value:
		slider.value = value

func _showValues():
	for mineral in _values:
		_showValue(mineral)

# What the mineral's least mass is worth at the day's price (CurrentGame.getMineralMarketPricePerKg, as the info box
# prices a chunk, getMarketPrice).
func _showValue(mineral):
	var worth = _settings.getMinMass(mineral) * CurrentGame.getMineralMarketPricePerKg(mineral)
	_values[mineral].text = VALUE_FORMAT % CurrentGame.formatThousands(worth)

# The line on the geologist aboard: a warning with none in the dive crew (CurrentGame.getCrewNumberWithRole), whose
# chunks then get no info box and so no masses; else the crew's Price prediction accuracy, as Your Crew shows it
# (enceladus/CurrentCrewManagement.gd fillStats), from which the info box's mass error comes (hud/MineralMark.gd _ready,
# CurrentGame.getGeologistAccurancy).
func _geologistLine() -> String:
	if CurrentGame.getCrewNumberWithRole(GAME_GEOLOGIST) == 0:
		return tr(NO_GEOLOGIST)
	var accuracy = CurrentGame.getCrewStats()[GAME_PREDICTION]
	return STAT_FORMAT % [tr(GAME_PREDICTION), PREDICTION_FORMAT % (100 * accuracy)]

# What applies now: the rows and the switches at the bottom dimmed while the mod doesn't apply (the switch at the top
# off, or Bypass mode on), but Bypass mode itself, dimmed only while the switch at the top is off; the switch that
# switches a mineral off when its storage is full dimmed and disabled on a ship whose minerals share their storage, and
# the switch for the hold, the free storage and the Iron rule dimmed and disabled there and while that switch is off,
# the iron's value also while the Iron rule is off; Refueling mode and its target dimmed too while the ship's MPU can't
# refuel, which the error line says; the target and the switch for the Transit reserve also dimmed and disabled while
# Refueling mode is off.
func _dim():
	var shade = Color.white if _settings.applies() else DIMMED
	_grid.modulate = shade
	_resetAtDiveRow.modulate = shade
	var shared = _settings.hasSharedStorage()
	_autoDisableRow.modulate = DIMMED if shared else shade
	_autoDisable.disabled = shared
	var reenabling = _settings.isAutoDisable() and not shared
	# The switch for the hold is inside that switch's row, whose shade it takes: dimmed on its own only where the row
	# isn't, so that it looks as the free storage does.
	_countHoldRow.modulate = DIMMED if not reenabling and _autoDisableRow.modulate != DIMMED else Color.white
	_countHold.disabled = not reenabling
	_reenableFreeRow.modulate = _autoDisableRow.modulate if reenabling else DIMMED
	_reenableFree.get_node(GAME_SLIDER_VALUE).disabled = not reenabling
	_reenableFree.get_node(GAME_SLIDER_BAR).editable = reenabling
	_ironRuleRow.modulate = _reenableFreeRow.modulate
	_ironRule.disabled = not reenabling
	var ironing = reenabling and _settings.isIronRule()
	# The iron's value is inside the Iron rule's row, whose shade it takes: dimmed on its own only where the row isn't.
	_ironTarget.modulate = DIMMED if not ironing and _ironRuleRow.modulate != DIMMED else Color.white
	_ironTarget.get_node(GAME_SLIDER_VALUE).disabled = not ironing
	_ironTarget.get_node(GAME_SLIDER_BAR).editable = ironing
	_skipAlarmRow.modulate = shade
	var problem = _settings.refuelingProblem()
	_refuelingRow.modulate = shade if problem == "" else DIMMED
	_refuelingError.text = problem
	_refuelingError.visible = problem != ""
	var refueling = _settings.isRefuelingMode()
	_refuelTargetRow.modulate = _refuelingRow.modulate if refueling else DIMMED
	_refuelTarget.get_node(GAME_SLIDER_VALUE).disabled = not refueling
	_refuelTarget.get_node(GAME_SLIDER_BAR).editable = refueling
	# The switch for the Transit reserve is inside the target's row, whose shade it takes: dimmed on its own only where
	# the row isn't.
	_refuelTransitRow.modulate = DIMMED if not refueling and _refuelTargetRow.modulate != DIMMED else Color.white
	_refuelTransit.disabled = not refueling
	_bypassRow.modulate = Color.white if _settings.isEnabled() else DIMMED

func _onEnabledToggled(how):
	_settings.setEnabled(how)
	_dim()

func _onResetAtDiveToggled(how):
	_settings.setResetAtDive(how)

func _onAutoDisableToggled(how):
	_settings.setAutoDisable(how)
	_dim()

func _onCountHoldToggled(how):
	_settings.setCountHold(how)

func _onIronRuleToggled(how):
	_settings.setIronRule(how)
	_dim()

func _onIronTargetChanged(kg):
	_settings.setIronTarget(kg)

func _onReenableFreeChanged(exponent):
	_settings.setReenableFree(exponent)
	call_deferred("_showReenableFree")

func _onSkipAlarmToggled(how):
	_settings.setSkipFullAlarm(how)

func _onRefuelingToggled(how):
	_settings.setRefuelingMode(how)
	_dim()

func _onRefuelTargetChanged(percent):
	_settings.setRefuelTarget(percent)

func _onRefuelTransitToggled(how):
	_settings.setRefuelTransit(how)

func _onBypassToggled(how):
	_settings.setBypassMode(how)
	_dim()

func _onMineralToggled(how, mineral):
	_settings.setMineralOn(mineral, how)

func _onMinMassChanged(kg, mineral):
	_settings.setMinMass(mineral, kg)
	_showValue(mineral)
