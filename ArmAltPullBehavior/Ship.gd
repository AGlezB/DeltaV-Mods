extends "res://ships/ship-ctrl.gd"

# Every ship (ships/ship-ctrl.gd). While an arm of the player's ship holds a target, the ship's flight computer turns it
# no faster than that arm can hold the target through (Code.gd _turnLimit), so a turn doesn't fling the target out of
# the arm's reach. The game's flight computer (autopilotControl) caps a turn to a heading at getMaxRotationVelocity (the
# Tuning's TUNE_MAX_ROTATION), and adds to it, uncapped, the turn the fly-by-wire turn keys ask for
# (fbwRotationVelocity, set by manualControl) and, when aiControl sets one, the turn rate it asks for
# (autopilotDesiredAngularVelocity, which replaces the turn to a heading): all three are capped. The turn keys without
# fly-by-wire fire the thrusters directly (manualControl), and knocks spin the ship by themselves: neither is capped.
# Other ships, and cutscenes, where the game flies the ship, are left to the game.

var _apbArms = [] # the ship's arms that may cap its turn (each adds itself, Code.gd _ready)

# The fastest the flight computer may turn the ship (rad/s): the lowest _turnLimit of its arms, on the player's ship
# outside cutscenes; INF otherwise.
func _apbTurnCap() -> float:
	var cap = INF
	if isPlayerControlled() and not cutscene:
		for arm in _apbArms:
			if is_instance_valid(arm):
				cap = min(cap, arm._turnLimit)
	return cap

func getMaxRotationVelocity():
	return min(.getMaxRotationVelocity(), _apbTurnCap())

func autopilotControl(delta, fbw = false):
	var cap = _apbTurnCap()
	fbwRotationVelocity = clamp(fbwRotationVelocity, - cap, cap)
	.autopilotControl(delta, fbw)

func aiControl(delta):
	.aiControl(delta)
	if autopilotDesiredAngularVelocity != null:
		var cap = _apbTurnCap()
		autopilotDesiredAngularVelocity = clamp(autopilotDesiredAngularVelocity, - cap, cap)
