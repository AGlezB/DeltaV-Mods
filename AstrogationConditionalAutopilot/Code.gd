extends "res://hud/AstrogatorPanel.gd"

# AstrogationConditionalAutopilot - the OMS Astrogator tab's Use autopilot switch
# (HUD_ASTROGATION_AUTOPILOT_MATCH, matchVelocityNode) follows the selected destination: on for
# Enceladus, off for any other. With the switch on (ship.astrogationVelocityMatch), Plot a course turns
# the autopilot on, to fly the trip's start velocity with the nose towards the destination (Game.gd
# initiateFastTravel). The trip to Enceladus goes ahead only at a standstill with the nose pointed out of
# the ring (ships/ship-ctrl.gd handleTrajectoryProgress), which the autopilot flies by itself; to any
# other destination it goes ahead while the ship holds the travel velocity towards it, whatever the
# heading, so the player may fly it their own way, tail first.
#
# The rule applies every time the game picks a destination in the list (_destinationPicked): a click or
# a key in the list (item_selected), and fillDestinations, which picks the current destination again
# whenever the tab is shown or the list refreshes, and Enceladus when the one picked is gone. Nothing is
# remembered: a manual change of the switch lasts until the next pick. The game also calls
# _destinationPicked from the speed slider (_travelVelocityChanged), only to check again whether the
# destination is too close; that isn't a pick, so the switch is left alone then. Setting the switch's
# pressed emits its toggled, which the game's _matchVelocityChanged writes to the ship.
#
# Other mods may extend AstrogatorPanel.gd too: this one overrides only _destinationPicked and
# _travelVelocityChanged, each calling the game's.

# The key of the destination the game always lists first, the station (CurrentGame.gd getCourseDestinations).
const _ACA_ENCELADUS = "DESTINATION_ENCELADUS"

# True while the speed slider calls _destinationPicked, which isn't a pick.
var _acaSliding = false


func _destinationPicked(idx):
	._destinationPicked(idx)
	if not _acaSliding:
		matchVelocityNode.pressed = currentDestination == _ACA_ENCELADUS


func _travelVelocityChanged(to):
	_acaSliding = true
	._travelVelocityChanged(to)
	_acaSliding = false
