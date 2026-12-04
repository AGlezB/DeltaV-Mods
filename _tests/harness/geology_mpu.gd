extends Node

# Stub of a ship's MPU (ships/modules/MineralProcessingUnit.gd) for the geology suite: what GeologyByMass reads of it,
# with the game script's defaults. The ship's config names it by `systemName` in its "cargo.equipment" slot; `tuned` is
# its Tuning's Processing speed (getKgps, kg/s), which the game reads from the ship (getTunedValue).

var systemName = "SYSTEM_CARGO_MPU"
var remassEfficiency = 0.5
var mineralEfficiency = 0.8
var kgps = 100
var tuned = 100.0
var enabled = true
var removeChunks = true
var internalStorage = 0.0

func getKgps():
	return tuned
