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
# Stacking: the parent's _physics_process is never called (Godot runs every level by itself); new members start with
# `_`.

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

# The seconds until the box next asks.
var _geologyByMassShadeIn = 0.0

# The shade the box shows (-1: the game's look), and on how many Labels of the GridContainer.
var _geologyByMassShown = -1.0
var _geologyByMassLabels = 0

# The game's style of the panel, and the box's own copy of it, made when it is first painted.
var _geologyByMassGameStyle = null
var _geologyByMassStyle = null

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
