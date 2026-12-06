extends "res://harness/suite.gd"

# AstrogationConditionalAutopilot: the OMS Astrogator tab's Use autopilot switch follows the destination the tab picks,
# on for Enceladus and off for any other, whatever picked it, but the speed slider. The tab: the game's
# hud/AstrogatorPanel.gd (with the mod, its extension) on stand-ins of the nodes its scene gives it
# (hud/AstrogatorPanel.tscn: the destination list, Plot a course, the speed slider with its value and line, Use
# autopilot and Show lost destinations), in the tree, for a stub ship (Ship, below) that is the CurrentGame stub's
# player ship. The destinations are the stub's (courseDestinations): the station first, as the game lists it, then two
# points of interest far enough away that Plot a course isn't disabled. The game's own handlers run: the list's
# item_selected (a click or a key), the tab shown (visibility_changed), the list refreshed (poiDiscovered,
# employmentChanged), the slider's value_changed and the switch's toggled, which writes the ship. Before each event the
# switch is flipped by hand against what the rule gives after it, so a change shows. The control checks run on the
# game's own script, the extension's base with the mod loaded: there nothing but the player changes the switch.

const MOD = "AstrogationConditionalAutopilot"
const PANEL = "res://hud/AstrogatorPanel.gd"

# The points of interest added after the station, far from the ship and from each other.
const POI_A = "POI_A"
const POI_B = "POI_B"

# What the tab reads of the player's ship (ship-ctrl.gd): the astrogation members at the game's defaults, and a top
# speed for the slider's range.
class Ship extends Node2D:
	var setup = true
	var astrogationVelocity = 500.0
	var astrogationVelocityMatch = true
	var astrogationStartVelocity = 500.0

	func getMaxVelocity():
		return 3000.0

var station = CurrentGame.DESTINATION_ENCELADUS
var ship
var panel
var list
var slider
var autopilot
var previews = 0

func run():
	var script = load(PANEL)
	var mod = hasMod(MOD)
	drive(bottom(script), false)
	if not mod:
		return cleanup()
	check("the game's AstrogatorPanel.gd got the mod's extension", script.get_base_script() != null)
	check("the mod's key for the station is the game's", script.get_script_constant_map().get("_ACA_ENCELADUS") == station)
	drive(script, true)
	cleanup()

func bottom(script):
	while script.get_base_script() != null:
		script = script.get_base_script()
	return script

func cleanup():
	if is_instance_valid(panel):
		panel.free()
	if is_instance_valid(ship):
		ship.free()
	CurrentGame.playerShip = null
	CurrentGame.courseDestinations.erase(POI_A)
	CurrentGame.courseDestinations.erase(POI_B)

# The tab built on `script` and every event that runs its pick, each checked against the rule (`withMod`) or against
# the switch left as it was (the game's own script).
func drive(script, withMod):
	var prefix = "" if withMod else "control: "
	cleanup()
	CurrentGame.courseDestinations[POI_A] = {"vector": Vector2(5000000, 0), "time": 1000.0, "trackable": true, "empheral": false}
	CurrentGame.courseDestinations[POI_B] = {"vector": Vector2(0, 5000000), "time": 1000.0, "trackable": true, "empheral": false}
	makeTab(script)
	check(prefix + "the game sets Use autopilot from the ship in _ready", autopilot.pressed == ship.astrogationVelocityMatch)

	# The tab shown: the game picks the current destination, the station at first.
	flip(prefix, false)
	showTab()
	expectPick(prefix + "the tab shown", false, station, withMod)

	# A point of interest clicked in the list.
	flip(prefix, true)
	pick(1)
	expectPick(prefix + "a point of interest picked", true, POI_A, withMod)

	# The speed slider with a point of interest: the game runs its pick again, which isn't one.
	flip(prefix, true)
	var p = previews
	slider.value = 120
	check(prefix + "the slider with a point of interest: the game runs its pick again", previews == p + 1, [previews, p + 1])
	expectKept(prefix + "the slider with a point of interest", true)
	if withMod:
		check("the slider's flag cleared after it", panel._acaSliding == false)

	# The list refreshed (a point of interest found) with a point of interest.
	flip(prefix, true)
	CurrentGame.emit_signal("poiDiscovered", "POI_C", "poi", "")
	expectPick(prefix + "the list refreshed", true, POI_A, withMod)

	# The tab shown again with a point of interest.
	flip(prefix, true)
	showTab()
	expectPick(prefix + "the tab shown again", true, POI_A, withMod)

	# The station clicked in the list.
	flip(prefix, false)
	pick(0)
	expectPick(prefix + "the station picked", false, station, withMod)

	# The speed slider with the station: the game doesn't run its pick.
	flip(prefix, false)
	p = previews
	slider.value = 80
	check(prefix + "the slider with the station: no pick", previews == p, [previews, p])
	expectKept(prefix + "the slider with the station", false)

	# The other point of interest, then gone at a refresh: the game falls back to the station.
	flip(prefix, true)
	pick(2)
	expectPick(prefix + "the other point of interest picked", true, POI_B, withMod)
	flip(prefix, false)
	CurrentGame.courseDestinations.erase(POI_B)
	CurrentGame.emit_signal("employmentChanged")
	expectPick(prefix + "the point of interest picked gone at a refresh", false, station, withMod)

# The tab on `script`, with stand-ins of its scene's nodes at the paths it reads, for a new ship.
func makeTab(script):
	ship = Ship.new()
	add_child(ship)
	CurrentGame.playerShip = ship
	previews = 0
	panel = VBoxContainer.new()
	panel.set_script(script)
	list = ItemList.new()
	list.name = "Destinations"
	var plot = Button.new()
	plot.name = "PlotCourse"
	slider = HSlider.new()
	slider.name = "TravelVelocity"
	var value = Label.new()
	value.name = "Velocity"
	value.text = "%.0f"
	var line = HBoxContainer.new()
	line.name = "VelocityLine"
	autopilot = CheckButton.new()
	autopilot.name = "MatchVelocity"
	var expired = CheckButton.new()
	expired.name = "ShowExpired"
	for node in [list, plot, slider, value, line, autopilot, expired]:
		panel.add_child(node)
	panel.destinationPath = NodePath("Destinations")
	panel.plotCoursePath = NodePath("PlotCourse")
	panel.velocitySliderPath = NodePath("TravelVelocity")
	panel.velocityValuePath = NodePath("Velocity")
	panel.velocityLinePath = NodePath("VelocityLine")
	panel.matchVelocityPath = NodePath("MatchVelocity")
	panel.showExpiredyPath = NodePath("ShowExpired")
	add_child(panel)
	panel.connect("previewDestination", self, "_previewed")

func _previewed(_destination):
	previews += 1

# Use autopilot flipped by hand, as the player flips it; the game's handler writes it to the ship.
func flip(prefix, to):
	autopilot.pressed = to
	check(prefix + "flipped by hand to %s, the ship follows" % to, ship.astrogationVelocityMatch == to)

# A destination clicked in the list (ItemList.select emits nothing; a click emits item_selected).
func pick(idx):
	list.select(idx)
	list.emit_signal("item_selected", idx)

func showTab():
	panel.hide()
	panel.show()

# After an event that picks `destination`: with the mod, Use autopilot on for the station and off for any other;
# without, as it was (`before`). The ship's setting follows the switch either way.
func expectPick(what, before, destination, withMod):
	check(what + ": the destination", panel.currentDestination == destination, [panel.currentDestination, destination])
	var want = (destination == station) if withMod else before
	check(what + ": Use autopilot %s, the ship's too" % ("on" if want else "off"), autopilot.pressed == want and ship.astrogationVelocityMatch == want, [autopilot.pressed, ship.astrogationVelocityMatch])

# After an event that isn't a pick: Use autopilot as it was, with the mod or without.
func expectKept(what, before):
	check(what + ": Use autopilot kept %s, the ship's too" % ("on" if before else "off"), autopilot.pressed == before and ship.astrogationVelocityMatch == before, [autopilot.pressed, ship.astrogationVelocityMatch])
