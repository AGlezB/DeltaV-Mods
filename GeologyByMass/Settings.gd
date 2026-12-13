extends Reference

# GeologyByMass's settings for one ship, shared by Code.gd (the ship's rule, Refueling mode, the minerals switched off
# when their storage is full, and the Iron rule), CargoManifest.gd (the full cargo alarm), OmsScreen.gd and
# SettingsUI.gd (the mod's OMS tab) and GeologistTab.gd: the switch at the top of the tab, each mineral's switch and
# least mass, and at the bottom the switch that puts every mineral's switch back to its default when a dive starts, the
# switch that switches a mineral off when its storage is full, the one that counts the hold's chunks with it, the free
# storage that switches it back on, the Iron rule and the iron it keeps, the switch that skips the full cargo alarm for
# the minerals switched off, Refueling mode, its target remass and the switch that raises the target to the Transit
# reserve, and Bypass mode. They live where the game keeps the HUD's Geologist tab settings, the ship's config
# "hud.config" (hud/Hud.gd _ready: its mineralConfig), under the mod's id from Mod.manifest, and are changed in place,
# as Hud.gd setMinValue changes the Minimum value. So they are saved, loaded and carried with the ship exactly as the
# game's own are, and the rule reads the same entry the tab writes. Reading never writes: a ship that never had the
# mod's entry gets the defaults. Bypass mode alone is never saved: it lives on the ship itself, for one dive (BYPASS).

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

# The switch that switches a mineral off here whenever its ore comes into its processed storage while the storage is
# full, its stored ore at least its capacity (the full cargo alarm's own test, hud/trtl/ProcessedCargoManifest.gd), and
# back on once the storage has REENABLE_FREE free again (Code.gd), while the mod applies. A mineral switched off by hand
# is never switched back on: changing a mineral's switch forgets that this switch turned it off (autoOff). Only on a
# ship whose minerals each have a storage of their own (hasSharedStorage). The default is declared here only.
const AUTO_DISABLE = {
	"label": "GEOLOGYBYMASS_AUTO_DISABLE",
	"default": false,
}

# The switch beside AUTO_DISABLE that counts the ore the hold's chunks will still give as stored, by the chunks' mineral
# content at the MPU's tuned efficiency (Code.gd): a mineral goes off as a chunk of it comes into the hold, and back on
# only with REENABLE_FREE free beyond that ore. Only while AUTO_DISABLE applies (countsHold). The default is declared
# here only.
const COUNT_HOLD = {
	"label": "GEOLOGYBYMASS_COUNT_HOLD",
	"default": false,
}

# The free storage, in kg, that switches back on a mineral AUTO_DISABLE switched off, as a power of 10: the slider's
# value is the exponent, and the kg are 10 to that power (reenableFreeKg). Each value is declared here only.
const REENABLE_FREE = {
	"label": "GEOLOGYBYMASS_REENABLE_FREE",
	"default": 2,
	"min": 0,
	"max": 3,
	"step": 1,
	"unit": "kg",
}

# The Iron rule: iron's switch here (IRON) set by the mod, on while the ship holds less iron than IRON_TARGET and off
# from it on, counting the iron the hold's chunks will still give while COUNT_HOLD counts them (Code.gd). Iron weighs
# the ship down for little value, but the Fabrication Plant prints nanodrone parts and mass driver slugs from it
# (ships/modules/MineralProcessingUnit.gd tryToDraw), so the ship may keep a little. A change to iron's switch by hand
# is set back at the next check. Only while AUTO_DISABLE applies (ironRuling). The default is declared here only.
const IRON_RULE = {
	"label": "GEOLOGYBYMASS_IRON_RULE",
	"default": false,
}

# The iron the Iron rule keeps, in kg, on the slider beside its switch, whose label names it (no label of its own); at
# most the ship's iron storage (ironTargetMax). At 0 it keeps none: iron's switch stays off. Each value is declared here
# only.
const IRON_TARGET = {
	"label": "",
	"default": 2000,
	"min": 0,
	"max": 5000,
	"step": 1000,
	"unit": "kg",
}

# Iron's key among the minerals (CurrentGame.mineralPrices).
const IRON = "Fe"

# The switch that skips the ship's alarm for a full processed storage (hud/trtl/ProcessedCargoManifest.gd, through
# CargoManifest.gd) for the minerals switched off here, while the mod applies (alarmSkipped); the full
# mineral's row still blinks. The default is declared here only.
const SKIP_FULL_ALARM = {
	"label": "GEOLOGYBYMASS_SKIP_FULL_ALARM",
	"default": false,
}

# Refueling mode: while the mod applies (isRefueling), every row also lets through the identified chunks the
# masses refuse that would best refill the remass tank through the ship's MPU, up to REFUEL_TARGET (Code.gd), so they
# keep a full info box and the arm and the drones go for them. It needs an MPU that makes remass, switched on
# (refuelingProblem). The default is declared here only.
const REFUELING = {
	"label": "GEOLOGYBYMASS_REFUELING",
	"default": false,
}

# Refueling mode's target, in % of the remass tank, as its slider shows it: chunks are let through only while the tank,
# with the remass the hold's chunks and those the arm holds will still give, is below it, or below the Transit reserve
# with REFUEL_TRANSIT, and once it is reached, again only from one `step` below it (Code.gd). Each value is declared
# here only.
const REFUEL_TARGET = {
	"label": "GEOLOGYBYMASS_REFUEL_TARGET",
	"default": 100,
	"min": 0,
	"max": 100,
	"step": 5,
	"unit": "%",
}

# The switch on the right of REFUEL_TARGET's slider: on, Refueling mode's target is the Transit reserve where that is
# more than REFUEL_TARGET, never more than the tank (Code.gd). The Transit reserve is the HUD's figure (sensor
# return.fuel, ship-ctrl.gd getRemassRequiredForDv): the remass the trip back burns on the main drives at the ship's
# mass, cargo included; without it, the xenon drive flies the rest, slower. The label holds the game's own name for it
# (SettingsUI.gd GAME_TRANSIT_RESERVE). The default is declared here only.
const REFUEL_TRANSIT = {
	"label": "GEOLOGYBYMASS_REFUEL_TRANSIT",
	"default": false,
}

# Bypass mode, the last switch at the bottom: on, the mod does nothing, as with the switch at the top off (applies),
# and every setting stays as it is. It is never saved: it lives on the ship (BYPASS_META), so every dive starts with
# the default. The game builds the ship anew for every dive (Game.gd _respawn_ship -> CurrentGame.recreatePlayerShip)
# and every simulator run, and astrogation moves the world around it (ship-ctrl.gd teleportTo). The default is
# declared here only.
const BYPASS = {
	"label": "GEOLOGYBYMASS_BYPASS",
	"default": false,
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
	"max": 2000,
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
# "refueling" and "refuelTarget", before format 6 no "autoDisable", "reenableFree" and "autoOff", which read as their
# defaults (no mineral switched off by AUTO_DISABLE), and before format 7 no "countHold", "ironRule", "ironTarget" and
# "refuelTransit", which read as their defaults.
const FORMAT_VERSION = 7

const HUD_CONFIG = "hud.config" # the HUD's mineralConfig in the ship's config (Hud.gd getSlotName("config"))

# The ship's config slot that names its MPU (ships/modules/MineralProcessingUnit.gd slot), shared with the cargo baffles
# (ships/modules/CargoBaffle.gd).
const MPU_SLOT = "cargo.equipment"

# The ship's meta that holds Bypass mode (BYPASS) for the dive, as a bool: never in its config, so never saved.
const BYPASS_META = "_geologyByMassBypass"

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

func isAutoDisable() -> bool:
	return _switchOf(_saved(), "autoDisable", AUTO_DISABLE)

func setAutoDisable(how):
	_setSwitch("autoDisable", how, isAutoDisable())

func isCountHold() -> bool:
	return _switchOf(_saved(), "countHold", COUNT_HOLD)

func setCountHold(how):
	_setSwitch("countHold", how, isCountHold())

# Whether the hold's chunks count (COUNT_HOLD): it on while AUTO_DISABLE applies, on a ship whose minerals each have a
# storage of their own.
func countsHold() -> bool:
	if not available() or hasSharedStorage():
		return false
	var saved = _saved()
	return _autoDisablingIn(saved) and _switchOf(saved, "countHold", COUNT_HOLD)

# The free storage that switches back on a mineral AUTO_DISABLE switched off, as its slider shows it: the exponent.
func getReenableFree() -> float:
	return _clamped(_saved().get("reenableFree"), REENABLE_FREE)

func setReenableFree(exponent):
	_setValue("reenableFree", _clamped(exponent, REENABLE_FREE), getReenableFree())

# The same in kg.
func reenableFreeKg() -> float:
	return pow(10, getReenableFree())

func isIronRule() -> bool:
	return _switchOf(_saved(), "ironRule", IRON_RULE)

# Switched off, the Iron rule leaves iron's switch as it is, the player's again: the mark the rule left on it
# (setIronByRule) is forgotten, so that AUTO_DISABLE doesn't switch it back on as one of its own.
func setIronRule(how):
	how = bool(how)
	if not available() or how == isIronRule():
		return
	var entry = _entry()
	entry["ironRule"] = how
	if not how:
		entry.autoOff.erase(IRON)

# The iron the Iron rule keeps, in kg, as its slider stores it.
func getIronTarget() -> float:
	return _clamped(_saved().get("ironTarget"), IRON_TARGET)

func setIronTarget(kg):
	_setValue("ironTarget", _clamped(kg, IRON_TARGET), getIronTarget())

# The most iron the Iron rule can keep on this ship, in kg: IRON_TARGET's max, or the ship's iron storage
# (ship-ctrl.gd getProcessedCargoCapacity) down to a step of the slider where that is less, never below its min.
func ironTargetMax() -> float:
	var most = float(IRON_TARGET.max)
	if is_instance_valid(_ship) and _ship.has_method("getProcessedCargoCapacity"):
		var storage = _ship.getProcessedCargoCapacity(IRON)
		most = min(most, floor(storage / IRON_TARGET.step) * IRON_TARGET.step)
	return max(float(IRON_TARGET.min), most)

# The iron the Iron rule keeps on this ship, in kg: the slider's, at most ironTargetMax.
func ironTargetKg() -> float:
	return min(getIronTarget(), ironTargetMax())

# Whether the Iron rule acts (IRON_RULE): it on while AUTO_DISABLE applies, on a ship whose minerals each have a storage
# of their own.
func ironRuling() -> bool:
	if not available() or hasSharedStorage():
		return false
	var saved = _saved()
	return _autoDisablingIn(saved) and _switchOf(saved, "ironRule", IRON_RULE)

# Whether the ship's minerals share their storage (ship-ctrl.gd processedCargoStorageType: "amorphic" or "mono", not
# "divided"), where AUTO_DISABLE does nothing.
func hasSharedStorage() -> bool:
	if not is_instance_valid(_ship) or not "processedCargoStorageType" in _ship:
		return false
	return _ship.processedCargoStorageType != "divided"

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

func isRefuelTransit() -> bool:
	return _switchOf(_saved(), "refuelTransit", REFUEL_TRANSIT)

func setRefuelTransit(how):
	_setSwitch("refuelTransit", how, isRefuelTransit())

# Bypass mode, from the ship's meta (BYPASS_META): the default while the ship holds none.
func isBypassMode() -> bool:
	if not is_instance_valid(_ship) or not _ship.has_meta(BYPASS_META):
		return BYPASS.default
	var on = _ship.get_meta(BYPASS_META)
	return on if on is bool else BYPASS.default

func setBypassMode(how):
	how = bool(how)
	if not available() or how == isBypassMode():
		return
	_ship.set_meta(BYPASS_META, how)

# Whether the mod acts: the switch at the top on and Bypass mode off. isEnabled is the switch at the top alone, as
# stored and shown.
func applies() -> bool:
	return _appliesIn(_saved())

# At the start of a dive (Code.gd): with RESET_AT_DIVE on, every mineral's switch back to its default, and none left
# as switched off by AUTO_DISABLE. The switch at the top and the least masses stay as they are.
func diveStarted():
	if not available() or not isResetAtDive():
		return
	for mineral in minerals():
		setMineralOn(mineral, mineralDefault(mineral))
	if not switchStates().autoOff.empty():
		_entry().autoOff.clear()

# A mineral's switch before anything is stored: the game's own default for a new row, on for the trace minerals
# (CurrentGame.traceMinerals; Hud.gd, DockingArm.gd and drone-plant.gd _ready).
func mineralDefault(mineral) -> bool:
	return mineral in CurrentGame.traceMinerals

func isMineralOn(mineral) -> bool:
	return _switchIn(_saved(), mineral)

# A change by hand also forgets that AUTO_DISABLE switched the mineral off, so a mineral switched off by hand stays off.
func setMineralOn(mineral, how):
	how = bool(how)
	if not available() or how == isMineralOn(mineral):
		return
	var entry = _entry()
	entry.mineralOn[mineral] = how
	entry.autoOff.erase(mineral)

# Each mineral's switch, with the saved entry read once (the tab follows them while it shows): "on", the minerals
# switched on, "autoOff", those AUTO_DISABLE switched off, and "autoDisable", whether AUTO_DISABLE is on and applies to
# the ship (hasSharedStorage).
func switchStates() -> Dictionary:
	var saved = _saved()
	var on = []
	var autoOff = []
	for mineral in minerals():
		if _switchIn(saved, mineral):
			on.append(mineral)
		elif _autoOffIn(saved, mineral):
			autoOff.append(mineral)
	var autoDisable = _switchOf(saved, "autoDisable", AUTO_DISABLE) and not hasSharedStorage()
	return {"on": on, "autoOff": autoOff, "autoDisable": autoDisable}

# When `mineral`'s ore comes in while its storage is full, or with COUNT_HOLD, while its storage and the hold's chunks
# fill it (Code.gd): while the mod applies and AUTO_DISABLE is on, on a ship whose minerals each have a storage of their
# own, the mineral's switch goes off, marked as switched off by AUTO_DISABLE, if it was on.
func cargoFilled(mineral):
	if not available() or hasSharedStorage() or not mineral in minerals():
		return
	var saved = _saved()
	if not _autoDisablingIn(saved) or not _switchIn(saved, mineral):
		return
	var entry = _entry()
	entry.mineralOn[mineral] = false
	entry.autoOff[mineral] = true

# The minerals AUTO_DISABLE switched off, which go back on once their storage has REENABLE_FREE free (Code.gd), with
# the saved entry read once: none unless the mod applies and AUTO_DISABLE is on, on a ship whose minerals each have a
# storage of their own; never iron while the Iron rule sets its switch (ironRuling).
func autoReenabling() -> Array:
	var saved = _saved()
	var marked = []
	if hasSharedStorage() or not _autoDisablingIn(saved):
		return marked
	var ironRuled = _switchOf(saved, "ironRule", IRON_RULE)
	for mineral in minerals():
		if _autoOffIn(saved, mineral) and not (ironRuled and mineral == IRON):
			marked.append(mineral)
	return marked

# Switches back on a mineral AUTO_DISABLE switched off (Code.gd), forgetting the mark.
func autoReenable(mineral):
	if not available() or not _autoOffIn(_saved(), mineral):
		return
	var entry = _entry()
	entry.mineralOn[mineral] = true
	entry.autoOff.erase(mineral)

# Iron's switch as the Iron rule sets it (Code.gd), written only on a change: on, forgetting the mark, or off, marked as
# the mod's (autoOff), so the tab shows no MANUAL_OFF tag on it. Nothing unless the rule acts (ironRuling).
func setIronByRule(on):
	if not ironRuling():
		return
	var saved = _saved()
	if bool(on) == _switchIn(saved, IRON) and (on or _autoOffIn(saved, IRON)):
		return
	var entry = _entry()
	entry.mineralOn[IRON] = bool(on)
	if on:
		entry.autoOff.erase(IRON)
	else:
		entry.autoOff[IRON] = true

# The least mass of `mineral` for a chunk to pass while its switch is on.
func getMinMass(mineral) -> float:
	return _massIn(_saved(), mineral)

func setMinMass(mineral, kg):
	kg = _clamped(kg, MIN_MASS)
	if not available() or kg == getMinMass(mineral):
		return
	_entry().minMass[mineral] = kg

# The rule Code.gd judges by, with the saved entry read once: null while the mod doesn't apply, else the least mass of
# each mineral switched on, by mineral. The rule runs for every target the arm and the drones look at, and every read
# of the ship's config takes its lock.
func massRule():
	var saved = _saved()
	if not _appliesIn(saved):
		return null
	var rule = {}
	for mineral in minerals():
		if _switchIn(saved, mineral):
			rule[mineral] = _massIn(saved, mineral)
	return rule

# The minerals whose full cargo alarm is skipped, with the saved entry read once (CargoManifest.gd asks every frame): the
# minerals switched off, while the mod applies and SKIP_FULL_ALARM is on; else none.
func alarmSkipped() -> Array:
	var saved = _saved()
	var skipped = []
	if not _appliesIn(saved) or not _switchOf(saved, "skipFullAlarm", SKIP_FULL_ALARM):
		return skipped
	for mineral in minerals():
		if not _switchIn(saved, mineral):
			skipped.append(mineral)
	return skipped

# Whether Refueling mode applies, as far as the settings go: the mod applying and REFUELING on. The MPU decides the
# rest (refuelingProblem).
func isRefueling() -> bool:
	var saved = _saved()
	return _appliesIn(saved) and _switchOf(saved, "refueling", REFUELING)

# The ship's pieces, where the game looks for its systems (ship-ctrl.gd getSystemsFiredBy): its children, and those on
# a part that moves, which the ship keeps in externalSystems instead (registerExternal: the EIME's MPUs on its claws,
# ships/EIME.tscn; the ND-LIS Kitsune's hardpoint on its front, ships/kitsune.tscn). Those queued for deletion are left
# out.
func pieces() -> Array:
	var out = []
	if not is_instance_valid(_ship):
		return out
	var all = _ship.get_children()
	if "externalSystems" in _ship:
		all += _ship.externalSystems
	for piece in all:
		if is_instance_valid(piece) and not piece.is_queued_for_deletion():
			out.append(piece)
	return out

# The ship's MPU: the piece its config names in MPU_SLOT, when that piece is an MPU (it has a remass efficiency,
# ships/modules/MineralProcessingUnit.gd); null with nothing there or cargo baffles. Every MPU a ship can take is one of
# its pieces, and the ones its config doesn't name remove themselves (MineralProcessingUnit.gd _ready).
func mpu():
	if not is_instance_valid(_ship) or not _ship.has_method("getConfig"):
		return null
	var fitted = _ship.getConfig(MPU_SLOT)
	if fitted == null:
		return null
	for piece in pieces():
		if "remassEfficiency" in piece and "systemName" in piece and piece.systemName == fitted:
			return piece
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

# Whether the mod acts, as far as the switches go (applies): the switch at the top on and Bypass mode off.
func _appliesIn(saved: Dictionary) -> bool:
	return _enabledIn(saved) and not isBypassMode()

# Whether AUTO_DISABLE acts, as far as the switches go: it on and the mod applying.
func _autoDisablingIn(saved: Dictionary) -> bool:
	return _appliesIn(saved) and _switchOf(saved, "autoDisable", AUTO_DISABLE)

func _switchOf(saved: Dictionary, key, desc) -> bool:
	var on = saved.get(key, desc.default)
	return on if on is bool else desc.default

func _switchIn(saved: Dictionary, mineral) -> bool:
	var switches = saved.get("mineralOn")
	var on = switches.get(mineral) if switches is Dictionary else null
	return on if on is bool else mineralDefault(mineral)

# Whether AUTO_DISABLE switched `mineral` off, and it is still off.
func _autoOffIn(saved: Dictionary, mineral) -> bool:
	var marks = saved.get("autoOff")
	var marked = marks.get(mineral) if marks is Dictionary else null
	return marked is bool and marked and not _switchIn(saved, mineral)

func _massIn(saved: Dictionary, mineral) -> float:
	var extra = saved.get("extraMass")
	if extra is Dictionary:
		return _clamped(_clamped(saved.get("baseMass"), MIN_MASS) + _clamped(extra.get(mineral), MIN_MASS), MIN_MASS)
	var masses = saved.get("minMass")
	return _clamped(masses.get(mineral) if masses is Dictionary else null, MIN_MASS)

# The entry to write to: every value as it reads now, every mineral's included (and the minerals AUTO_DISABLE switched
# off that are still off), stamped with this format and the mod's version, stored in hud.config in place of the old one.
func _entry() -> Dictionary:
	var saved = _saved()
	var masses = {}
	var switches = {}
	var marks = {}
	for mineral in minerals():
		masses[mineral] = _massIn(saved, mineral)
		switches[mineral] = _switchIn(saved, mineral)
		if _autoOffIn(saved, mineral):
			marks[mineral] = true
	var entry = {
		"formatVersion": FORMAT_VERSION,
		"modVersion": modVersion(),
		"enabled": _enabledIn(saved),
		"resetAtDive": _resetAtDiveIn(saved),
		"autoDisable": _switchOf(saved, "autoDisable", AUTO_DISABLE),
		"countHold": _switchOf(saved, "countHold", COUNT_HOLD),
		"reenableFree": _clamped(saved.get("reenableFree"), REENABLE_FREE),
		"ironRule": _switchOf(saved, "ironRule", IRON_RULE),
		"ironTarget": _clamped(saved.get("ironTarget"), IRON_TARGET),
		"autoOff": marks,
		"skipFullAlarm": _switchOf(saved, "skipFullAlarm", SKIP_FULL_ALARM),
		"refueling": _switchOf(saved, "refueling", REFUELING),
		"refuelTarget": _clamped(saved.get("refuelTarget"), REFUEL_TARGET),
		"refuelTransit": _switchOf(saved, "refuelTransit", REFUEL_TRANSIT),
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
