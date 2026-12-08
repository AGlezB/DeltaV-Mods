extends "res://hud/MineralMark.gd"

# GeologyByMass: the info box of a chunk that Refueling mode counts as fuel takes, on its border and its text, the
# colour of its shade (the ship's extension, Code.gd _geologyByMassShade, which places each chunk on the scale by its
# waste share and, while the Iron rule acts, by the iron it switched off): from green at 0, through yellow, to red at 1.
# Every other box keeps the game's look.
# A fuel box is dimmer than the game's, so the boxes of the chunks that pass on mass stand out among them: its colours
# have no channel above the game's white text (1), and its text and border show only part of them.
#
# The game's box (hud/MineralMark.tscn) draws its border with a StyleBoxFlat that every box shares, dimmed by the
# panel's self_modulate, and its text with the HUD theme's white Labels (hud/TNTRL-theme.tres): the mineral, kg and unit
# Labels that scanParent adds to the GridContainer, deferred, and the Price Label. Its animations (PopIn, diminish,
# undiminish) set the panel's margins and the modulate of the box and its parts, never the style or a Label's own
# colour, so a box paints its own copy of the style and its Labels' font_color, and gives the game's style back.
#
# A box made while the mod applies (Settings.gd applies) shows its chunk's value as it shows its minerals: the mod judges
# by the masses, so the value has nothing to wait for. The game's PopIn shows the GridContainer, then stores the masses in
# the ship's identifiedObjects with a value of 0 (identifyMinerals), and only seconds later shows the Price Label and
# stores the value (identifyValue). The box plays its own copy of PopIn instead (_geologyByMassQuickened), the name of
# the animation the parent plays being its `play`: the Price Label shows with the GridContainer, the ship gets the masses
# and the value in one record, so the Geologist tab's mineral map (ship-ctrl.gd addMineralHistory) gets one find of the
# chunk instead of two, and the animation ends sooner, so a diminish or undiminish the parent queues behind it comes
# sooner too. A box made while the mod doesn't apply keeps the game's PopIn.
#
# Stacking: the parent's _ready and _physics_process are never called (Godot runs every level by itself, _ready the
# parent's first); new members start with `_`.

# The colours of the shade, from 0 to 1, evenly spaced: green, yellow and red, the HUD's own among those with no channel
# above 1 (hud/*.tscn), the yellow made to match. Code.gd's _GEOLOGY_BY_MASS_IRON_SHADE is the yellow.
const _GEOLOGY_BY_MASS_SHADES = [Color(0.2, 1, 0.2), Color(1, 1, 0.2), Color(1, 0.184314, 0.160784)]

# The share of its colour a fuel box's text shows.
const _GEOLOGY_BY_MASS_SHADE_BRIGHTNESS = 0.7

# The border's colour, as a multiple of the text's: the game's box draws its border at (0, 2, 0) beside its white
# text, both at the panel's self_modulate as before.
const _GEOLOGY_BY_MASS_BORDER = 2.0

# How often, in seconds, a box asks the ship for its chunk's shade: Refueling mode works out its candidates anew
# every half second (Code.gd _GEOLOGY_BY_MASS_REFUEL_INTERVAL).
const _GEOLOGY_BY_MASS_SHADE_INTERVAL = 0.5

# The name of the box's own copy of PopIn among its AnimationPlayer's animations.
const _GEOLOGY_BY_MASS_POP_IN = "GeologyByMassPopIn"

# The seconds until the box next asks.
var _geologyByMassShadeIn = 0.0

# The shade the box shows (-1: the game's look), and on how many Labels of the GridContainer.
var _geologyByMassShown = -1.0
var _geologyByMassLabels = 0

# The game's style of the panel, and the box's own copy of it, made when it is first painted.
var _geologyByMassGameStyle = null
var _geologyByMassStyle = null

# While the mod applies, the box's own copy of PopIn in place of the game's (see the header).
func _ready():
	var applies = false
	if is_instance_valid(ship) and Tool.claim(ship):
		if ship.has_method("_geologyByMass"):
			applies = ship._geologyByMass().applies()
		Tool.release(ship)
	if not applies or not animation.has_animation(play):
		return
	var quick = _geologyByMassQuickened(animation.get_animation(play))
	if quick != null:
		animation.add_animation(_GEOLOGY_BY_MASS_POP_IN, quick)
		play = _GEOLOGY_BY_MASS_POP_IN

# A copy of `popIn` (the game's PopIn) without the wait for the value: every key after the GridContainer has shown (its
# tracks' last key) comes earlier, and the animation ends earlier, by the time from identifyMinerals to identifyValue, so
# the Price Label shows as the GridContainer does, and identifyValue, in identifyMinerals' place, stores the masses and
# the value at once. null where `popIn` lacks either call or the moves would put a track's keys out of order, which
# leaves the box the game's PopIn.
func _geologyByMassQuickened(popIn: Animation):
	var calls = -1
	var minerals = -1
	var valueCalls = -1
	var value = -1
	var shown = 0.0
	var grid = str(get_path_to(gc)) + ":"
	for track in popIn.get_track_count():
		if popIn.track_get_type(track) == Animation.TYPE_METHOD:
			for key in popIn.track_get_key_count(track):
				var method = popIn.method_track_get_name(track, key)
				if method == "identifyMinerals" and calls < 0:
					calls = track
					minerals = key
				elif method == "identifyValue" and valueCalls < 0:
					valueCalls = track
					value = key
		elif str(popIn.track_get_path(track)).begins_with(grid):
			for key in popIn.track_get_key_count(track):
				shown = max(shown, popIn.track_get_key_time(track, key))
	if calls < 0 or valueCalls != calls:
		return null
	var cut = popIn.track_get_key_time(calls, value) - popIn.track_get_key_time(calls, minerals)
	if cut <= 0:
		return null
	var quick = popIn.duplicate()
	quick.track_remove_key(calls, minerals)
	for track in quick.get_track_count():
		var moved = []
		var key = quick.track_get_key_count(track) - 1
		while key >= 0 and quick.track_get_key_time(track, key) > shown:
			moved.push_front([quick.track_get_key_time(track, key) - cut, quick.track_get_key_value(track, key), quick.track_get_key_transition(track, key)])
			quick.track_remove_key(track, key)
			key -= 1
		var kept = quick.track_get_key_time(track, key) if key >= 0 else -1.0
		for move in moved:
			if move[0] < 0 or move[0] <= kept or is_equal_approx(move[0], kept):
				return null
			quick.track_insert_key(track, move[0], move[1], move[2])
	quick.length -= cut
	return quick

func _physics_process(delta):
	_geologyByMassShadeIn -= delta
	if _geologyByMassShadeIn > 0:
		return
	_geologyByMassShadeIn = _GEOLOGY_BY_MASS_SHADE_INTERVAL
	if not is_instance_valid(target) or not is_instance_valid(ship):
		return
	var shade = -1.0
	if Tool.claim(ship):
		if ship.has_method("_geologyByMassShade"):
			shade = ship._geologyByMassShade(target)
		Tool.release(ship)
	var labels = gc.get_child_count()
	if shade == _geologyByMassShown and labels == _geologyByMassLabels:
		return
	_geologyByMassShown = shade
	_geologyByMassLabels = labels
	_geologyByMassPaint(shade)

# Paints the box in the colour of the shade `shade`, or gives it the game's look back for -1.
func _geologyByMassPaint(shade: float):
	var panel = $PanelContainer
	var colour = null
	if shade >= 0:
		colour = _geologyByMassScaled(_geologyByMassColour(shade), _GEOLOGY_BY_MASS_SHADE_BRIGHTNESS)
		if _geologyByMassStyle == null:
			_geologyByMassGameStyle = panel.get("custom_styles/panel")
			_geologyByMassStyle = _geologyByMassGameStyle.duplicate()
		_geologyByMassStyle.border_color = _geologyByMassScaled(colour, _GEOLOGY_BY_MASS_BORDER)
		panel.set("custom_styles/panel", _geologyByMassStyle)
	elif _geologyByMassStyle != null:
		panel.set("custom_styles/panel", _geologyByMassGameStyle)
	for label in gc.get_children() + [priceLabel]:
		label.set("custom_colors/font_color", colour)

# The colour of the shade `shade` (0 to 1), between the two of _GEOLOGY_BY_MASS_SHADES around it.
func _geologyByMassColour(shade: float) -> Color:
	var steps = _GEOLOGY_BY_MASS_SHADES.size() - 1
	var at = clamp(shade, 0.0, 1.0) * steps
	var i = min(int(at), steps - 1)
	return _GEOLOGY_BY_MASS_SHADES[i].linear_interpolate(_GEOLOGY_BY_MASS_SHADES[i + 1], at - i)

# `colour` with its red, green and blue times `factor`, opaque.
func _geologyByMassScaled(colour: Color, factor: float) -> Color:
	return Color(colour.r * factor, colour.g * factor, colour.b * factor, 1.0)
