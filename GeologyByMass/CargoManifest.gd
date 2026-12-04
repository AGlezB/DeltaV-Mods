extends "res://hud/trtl/ProcessedCargoManifest.gd"

# GeologyByMass: the HUD's processed cargo list plays no full cargo alarm for the minerals switched off on the mod's OMS
# tab, while the mod's switch and its switch for the alarm are on (Settings.gd alarmSkipped).
#
# The list (hud/trtl/ProcessedCargoManifest.gd: on the HUD's displays, in the OMS and on the cargo hold's screen)
# rebuilds its rows every readEvery seconds while it shows. A mineral whose stored mass reaches its capacity blinks, and
# the first time it does, the list sounds the ship's alarm (ship-ctrl.gd soundAlert) and records the mineral in
# `alerted`, which it clears once the mineral is below its capacity again. This script's _process runs before the
# game's (Godot runs every level, the child's first) and records each skipped mineral in `alerted` beforehand, so the
# game skips the alarm and still blinks the row. It clears what it recorded once the mineral is no longer skipped, so
# the game sounds the alarm then if the mineral is still full, as when it fills.
#
# Stacking: the parent's _ready and _process are never called (Godot runs every level by itself); new members start
# with `_`.

const GeologyByMass = preload("res://GeologyByMass/Settings.gd")

var _geologyByMassSettings = null

# The minerals this script recorded in `alerted`, to clear them once they are no longer skipped.
var _geologyByMassMarked = {}

func _process(_delta):
	if ship == null or not ship.has_method("isPlayerControlled") or not ship.isPlayerControlled():
		return
	var skipped = _geologyByMass().alarmSkipped()
	for mineral in _geologyByMassMarked.keys():
		if not mineral in skipped:
			_geologyByMassMarked.erase(mineral)
			alerted.erase(mineral)
	for mineral in skipped:
		if not mineral in alerted:
			alerted[mineral] = true
			_geologyByMassMarked[mineral] = true

func _geologyByMass():
	if _geologyByMassSettings == null:
		_geologyByMassSettings = GeologyByMass.new(ship)
	return _geologyByMassSettings
