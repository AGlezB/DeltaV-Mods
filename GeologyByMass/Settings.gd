extends Reference

# GeologyByMass's settings for one ship, shared by Code.gd (the ship's rule and Refueling mode), CargoManifest.gd (the
# full cargo alarm), OmsScreen.gd and SettingsUI.gd (the mod's OMS tab) and GeologistTab.gd: the switch at the top of
# the tab, each mineral's switch and least mass, and at the bottom the switch that puts every mineral's switch back to
# its default when a dive starts, the switch that skips the full cargo alarm for the minerals switched off, Refueling
# mode and its target remass. They live where the game keeps the HUD's Geologist tab settings, the ship's config
# "hud.config" (hud/Hud.gd _ready: its mineralConfig), under the mod's id from Mod.manifest, and are changed in place, as
# Hud.gd setMinValue changes the Minimum value. So they are saved, loaded and carried with the ship exactly as the game's
# own are, and the rule reads the same entry the tab writes. Reading never writes: a ship that never had the mod's entry
# gets the defaults.

# The switch: on, the mod's mineral switches and masses decide which identified chunks pass every row of the Geologist
# tab (the info boxes, the arm, the drones), in place of each row's mineral switches and Minimum value. The default is
# declared here only.
const ENABLED = {
	"label": "GEOLOGYBYMASS_ENABLED",
	"default": false,
}

# The switch at the bottom: on, every mineral's switch goes back to its default (mineralDefault) when a dive starts
# (diveStarted, from Code.gd), so the switches changed during a dive don't carry over to the next. The default is
# declared here only.
const RESET_AT_DIVE = {
	"label": "GEOLOGYBYMASS_RESET_AT_DIVE",
	"default": false,
}

# The switch that skips the ship's alarm for a full processed storage (hud/trtl/ProcessedCargoManifest.gd, through
# CargoManifest.gd) for the minerals switched off here, while the switch at the top is on (alarmSkipped); the full
# mineral's row still blinks. The default is declared here only.
const SKIP_FULL_ALARM = {
	"label": "GEOLOGYBYMASS_SKIP_FULL_ALARM",
	"default": false,
}

# Refueling mode: while the switch at the top is on (isRefueling), every row also lets through the identified chunks the
# masses refuse that would best refill the remass tank through the ship's MPU, up to REFUEL_TARGET (Code.gd), so they
# keep a full info box and the arm and the drones go for them. It needs an MPU that makes remass, switched on
# (refuelingProblem). The default is declared here only.
const REFUELING = {
	"label": "GEOLOGYBYMASS_REFUELING",
	"default": false,
}

# Refueling mode's target, in % of the remass tank, as its slider shows it: chunks are let through only while the tank,
# with the remass the hold's chunks will still give, is below it (Code.gd). Each value is declared here only.
const REFUEL_TARGET = {
	"label": "GEOLOGYBYMASS_REFUEL_TARGET",
	"default": 100,
	"min": 0,
	"max": 100,
	"step": 5,
	"unit": "%",
}

# The tab's error lines for what stops Refueling mode (refuelingProblem): no MPU fitted, an MPU that makes no remass (a
# remass efficiency of 0: the Mitsudaya-Starbus MSU, ships/modules/MineralProcessingUnit_SMELT.tscn), and an MPU switched
# off (its `enabled`, which the OMS Mechanic tab's switch sets, hud/SystemList.gd).
const REFUELING_NO_MPU = "GEOLOGYBYMASS_REFUELING_NO_MPU"
const REFUELING_NO_REMASS = "GEOLOGYBYMASS_REFUELING_NO_REMASS"
const REFUELING_MPU_OFF = "GEOLOGYBYMASS_REFUELING_MPU_OFF"

# One switch per mineral, in front of its name: on, the mineral counts for every row, in place of the rows' own
# switches. `label` is its tooltip. Its default is the game's own for a new row of the Geologist tab (mineralDefault).
const MINERAL_SWITCH = {
	"label": "GEOLOGYBYMASS_MINERAL_SWITCH",
}

# One slider per mineral: the least mass of it, in kg as the geologist estimates it, for an identified chunk to pass
# while the mineral's switch is on. `label` is its tooltip. One description for every mineral's slider; each value is
# declared here only.
const MIN_MASS = {
	"label": "GEOLOGYBYMASS_MIN_MASS",
	"default": 0,
	"min": 0,
	"max": 5000,
	"step": 50,
	"unit": "kg",
}

# The chunks' filler, water (asteroids/mineral.gd filler), which an MPU turns into remass (ship-ctrl.gd
# addProcessedCargo): not one of the minerals here, though the market lists it (CurrentGame.mineralPrices).
const WATER = "H2O"

# The layout of the saved entry. Renaming a saved key without a migration is a major version. Format 1 (the first
# release's) kept each mineral's least mass in "minMass", as formats 3 to 5 do; format 2 kept a base for every mineral
# in "baseMass" and each mineral's extra mass on top of it in "extraMass", whose sum reads as the least mass; neither
# had mineral switches, which read as their defaults. Format 3 kept the switch for the start of a dive as "allAtDive",
# which reads as "resetAtDive" (missing, as its default). Format 4 had Water among the minerals in "minMass" and
# "mineralOn", which is ignored and dropped at the next change; before format 5 there were no "skipFullAlarm",
# "refueling" and "refuelTarget", which read as their defaults.
const FORMAT_VERSION = 5

const HUD_CONFIG = "hud.config" # the HUD's mineralConfig in the ship's config (Hud.gd getSlotName("config"))

# The ship's config slot that names its MPU (ships/modules/MineralProcessingUnit.gd slot), shared with the cargo baffles
# (ships/modules/CargoBaffle.gd).
const MPU_SLOT = "cargo.equipment"

var _ship # the ship whose settings these are
var _manifest = null

func _init(ship):
	_ship = ship

# Whether the ship keeps settings: once its HUD has made its mineralConfig (Hud.gd _ready, a HUD with mineral
# targeting), which the mod's entry goes into.
func available() -> bool:
	return _config() != null

# The minerals with a switch and a slider, in the order of the Geologist tab's columns: every mineral of the market
# (CurrentGame.mineralPrices, hud/SystemMineralList.gd) but Water.
func minerals() -> Array:
	var all = CurrentGame.mineralPrices.keys()
	all.erase(WATER)
	return all

func isEnabled() -> bool:
	return _enabledIn(_saved())

func setEnabled(how):
	_setSwitch("enabled", how, isEnabled())

func isResetAtDive() -> bool:
	return _resetAtDiveIn(_saved())

func setResetAtDive(how):
	_setSwitch("resetAtDive", how, isResetAtDive())

func isSkipFullAlarm() -> bool:
	return _switchOf(_saved(), "skipFullAlarm", SKIP_FULL_ALARM)

func setSkipFullAlarm(how):
	_setSwitch("skipFullAlarm", how, isSkipFullAlarm())

func isRefuelingMode() -> bool:
	return _switchOf(_saved(), "refueling", REFUELING)

func setRefuelingMode(how):
	_setSwitch("refueling", how, isRefuelingMode())

# Refueling mode's target, in % as its slider shows it.
func getRefuelTarget() -> float:
	return _clamped(_saved().get("refuelTarget"), REFUEL_TARGET)

func setRefuelTarget(percent):
	_setValue("refuelTarget", _clamped(percent, REFUEL_TARGET), getRefuelTarget())

# At the start of a dive (Code.gd): with RESET_AT_DIVE on, every mineral's switch back to its default. The switch at
# the top and the least masses stay as they are.
func diveStarted():
	if not available() or not isResetAtDive():
		return
	for mineral in minerals():
		setMineralOn(mineral, mineralDefault(mineral))

# A mineral's switch before anything is stored: the game's own default for a new row, on for the trace minerals
# (CurrentGame.traceMinerals; Hud.gd, DockingArm.gd and drone-plant.gd _ready).
func mineralDefault(mineral) -> bool:
	return mineral in CurrentGame.traceMinerals

func isMineralOn(mineral) -> bool:
	return _switchIn(_saved(), mineral)

func setMineralOn(mineral, how):
	how = bool(how)
	if not available() or how == isMineralOn(mineral):
		return
	_entry().mineralOn[mineral] = how

# The least mass of `mineral` for a chunk to pass while its switch is on.
func getMinMass(mineral) -> float:
	return _massIn(_saved(), mineral)

func setMinMass(mineral, kg):
	kg = _clamped(kg, MIN_MASS)
	if not available() or kg == getMinMass(mineral):
		return
	_entry().minMass[mineral] = kg

# The rule Code.gd judges by, with the saved entry read once: null with the switch off, else the least mass of each
# mineral switched on, by mineral. The rule runs for every target the arm and the drones look at, and every read of the
# ship's config takes its lock.
func massRule():
	var saved = _saved()
	if not _enabledIn(saved):
		return null
	var rule = {}
	for mineral in minerals():
		if _switchIn(saved, mineral):
			rule[mineral] = _massIn(saved, mineral)
	return rule

# The minerals whose full cargo alarm is skipped, with the saved entry read once (CargoManifest.gd asks every frame): the
# minerals switched off, while the switch at the top and SKIP_FULL_ALARM are on; else none.
func alarmSkipped() -> Array:
	var saved = _saved()
	var skipped = []
	if not _enabledIn(saved) or not _switchOf(saved, "skipFullAlarm", SKIP_FULL_ALARM):
		return skipped
	for mineral in minerals():
		if not _switchIn(saved, mineral):
			skipped.append(mineral)
	return skipped

# Whether Refueling mode applies, as far as the settings go: the switch at the top and REFUELING on. The MPU decides the
# rest (refuelingProblem).
func isRefueling() -> bool:
	var saved = _saved()
	return _enabledIn(saved) and _switchOf(saved, "refueling", REFUELING)

# The ship's MPU: the piece its config names in MPU_SLOT, when that piece is an MPU (it has a remass efficiency,
# ships/modules/MineralProcessingUnit.gd); null with nothing there or cargo baffles. Every MPU a ship can take is a child
# of the ship, and the ones its config doesn't name remove themselves (MineralProcessingUnit.gd _ready).
func mpu():
	if not is_instance_valid(_ship) or not _ship.has_method("getConfig"):
		return null
	var fitted = _ship.getConfig(MPU_SLOT)
	if fitted == null:
		return null
	for child in _ship.get_children():
		if not "remassEfficiency" in child or not "systemName" in child or child.is_queued_for_deletion():
			continue
		if child.systemName == fitted:
			return child
	return null

# What stops Refueling mode, as the key of the tab's error line (REFUELING_NO_MPU, REFUELING_NO_REMASS,
# REFUELING_MPU_OFF), or "" when the ship's MPU can refuel it.
func refuelingProblem() -> String:
	var unit = mpu()
	if unit == null:
		return REFUELING_NO_MPU
	if unit.remassEfficiency <= 0:
		return REFUELING_NO_REMASS
	if "enabled" in unit and not unit.enabled:
		return REFUELING_MPU_OFF
	return ""

func modId() -> String:
	return str(_manifestValue("mod_information", "id", _folder().get_file()))

func modName() -> String:
	return str(_manifestValue("mod_information", "name", _folder().get_file()))

func modVersion() -> String:
	return "%d.%d.%d" % [
		_manifestValue("version", "version_major", 0),
		_manifestValue("version", "version_minor", 0),
		_manifestValue("version", "version_bugfix", 0)]

# The ship's hud.config, or null before its HUD made it (or for a ship without one).
func _config():
	if not is_instance_valid(_ship) or not _ship.has_method("getConfig"):
		return null
	var config = _ship.getConfig(HUD_CONFIG)
	return config if config is Dictionary and config.has("minerals") else null

# The saved entry, to read from; empty when there is none.
func _saved() -> Dictionary:
	var config = _config()
	if config == null:
		return {}
	var saved = config.get(modId())
	return saved if saved is Dictionary else {}

# A switch stored under `key`, written only on a change (`now` is its current value).
func _setSwitch(key, how, now):
	_setValue(key, bool(how), now)

# A value stored under `key`, written only on a change (`now` is its current value).
func _setValue(key, value, now):
	if not available() or value == now:
		return
	_entry()[key] = value

# The switch at the top, the switch for the start of a dive, the other switches at the bottom, a mineral's switch and its
# least mass in a saved entry (`saved`, from _saved), of any format.
func _enabledIn(saved: Dictionary) -> bool:
	return _switchOf(saved, "enabled", ENABLED)

func _resetAtDiveIn(saved: Dictionary) -> bool:
	var resetAtDive = saved.get("resetAtDive", saved.get("allAtDive", RESET_AT_DIVE.default))
	return resetAtDive if resetAtDive is bool else RESET_AT_DIVE.default

func _switchOf(saved: Dictionary, key, desc) -> bool:
	var on = saved.get(key, desc.default)
	return on if on is bool else desc.default

func _switchIn(saved: Dictionary, mineral) -> bool:
	var switches = saved.get("mineralOn")
	var on = switches.get(mineral) if switches is Dictionary else null
	return on if on is bool else mineralDefault(mineral)

func _massIn(saved: Dictionary, mineral) -> float:
	var extra = saved.get("extraMass")
	if extra is Dictionary:
		return _clamped(_clamped(saved.get("baseMass"), MIN_MASS) + _clamped(extra.get(mineral), MIN_MASS), MIN_MASS)
	var masses = saved.get("minMass")
	return _clamped(masses.get(mineral) if masses is Dictionary else null, MIN_MASS)

# The entry to write to: every value as it reads now, every mineral's included, stamped with this format and the mod's
# version, stored in hud.config in place of the old one.
func _entry() -> Dictionary:
	var saved = _saved()
	var masses = {}
	var switches = {}
	for mineral in minerals():
		masses[mineral] = _massIn(saved, mineral)
		switches[mineral] = _switchIn(saved, mineral)
	var entry = {
		"formatVersion": FORMAT_VERSION,
		"modVersion": modVersion(),
		"enabled": _enabledIn(saved),
		"resetAtDive": _resetAtDiveIn(saved),
		"skipFullAlarm": _switchOf(saved, "skipFullAlarm", SKIP_FULL_ALARM),
		"refueling": _switchOf(saved, "refueling", REFUELING),
		"refuelTarget": _clamped(saved.get("refuelTarget"), REFUEL_TARGET),
		"minMass": masses,
		"mineralOn": switches,
	}
	_config()[modId()] = entry
	return entry

# A saved or given number on a step of its slider (`desc`) and inside its range; anything that is not a number gives the
# default (a save edited by hand can't break the code). The save is JSON, so numbers come back as floats.
func _clamped(value, desc) -> float:
	if not (value is int or value is float):
		value = desc.default
	return float(clamp(stepify(value, desc.step), desc.min, desc.max))

func _manifestValue(section, key, default):
	if _manifest == null:
		_manifest = ConfigFile.new()
		_manifest.load(_folder().plus_file("Mod.manifest"))
	return _manifest.get_value(section, key, default)

# The mod's folder in the zip: res://<ModName>.
func _folder() -> String:
	return get_script().resource_path.get_base_dir()
