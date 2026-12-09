extends "res://weapons/drone-plant.gd"

# Every drone plant (weapons/drone-plant.gd).
#
# WORKAROUND for a bug in the game, reported to its developers: remove this file, and its line in ModMain.gd, once the
# game fixes it.
#
# The repair drones (the OME Maintenance drones) hold every ship they repair in the ship's target list (_physics_process:
# addSystemTarget, while sanbus is on), and the game gives each target to one system of the ship only (ships/ship-ctrl.gd
# isValidSystemTarget). So the arm ignored a ship they were repairing, such as a derelict set to Friendly, even well
# inside its reach, until the repair was done (ships/modules/DockingArm.gd isValidTarget). The drones never need that
# hold: their search (scanForTarget's repair branch, unlike the haul and tug ones) never asks whether a ship is held,
# and they repair a ship whether they hold it or not. Here repair plants hold nothing (sanbus off), so the arm takes the
# ship and the drones go on repairing it while the arm holds it. Plants of any other kind are left as they are.

# The droneFunction of a repair plant (weapons/drone-fix-plant.tscn).
const REPAIR_FUNCTION = "repair"

# Runs after the game's _ready (Godot runs every level of the script chain, the base first, so never call the parent's),
# before the plant's first hold (_physics_process).
func _ready():
	if droneFunction == REPAIR_FUNCTION:
		sanbus = false
